/* =========================================================
   Edge Function: suscripcion
   Crea o cancela la suscripción mensual de una marca en Mercado Pago.
   El access token de Mercado Pago vive solo acá (secreto de Supabase), nunca en la web.

   Pedido (POST, con la sesión de la marca):
     { "accion": "crear", "plan": "intermedio" }  → { "url": "<checkout de Mercado Pago>" }
     { "accion": "cancelar" }                     → { "ok": true }
     { "accion": "consultar" }                    → { "status": "<estado en Mercado Pago>" }
   ========================================================= */

import { createClient } from "npm:@supabase/supabase-js@2";

const MP_API = "https://api.mercadopago.com";

/** Encabezados para que la web pueda llamar a la función desde el navegador. */
const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type"
};

/**
 * Arma una respuesta JSON.
 * @param {Object} datos Cuerpo de la respuesta.
 * @param {number} estado Código HTTP.
 */
function responder(datos: Record<string, unknown>, estado = 200) {
  return new Response(JSON.stringify(datos), {
    status: estado,
    headers: { ...CORS, "Content-Type": "application/json" }
  });
}

/**
 * Llama a la API de Mercado Pago con el access token del vendedor.
 * @param {string} ruta Ruta de la API, por ejemplo /preapproval.
 * @param {string} metodo Método HTTP.
 * @param {Object} [cuerpo] Datos a enviar.
 */
async function mercadoPago(ruta: string, metodo: string, cuerpo?: Record<string, unknown>) {
  const respuesta = await fetch(`${MP_API}${ruta}`, {
    method: metodo,
    headers: {
      Authorization: `Bearer ${Deno.env.get("MP_ACCESS_TOKEN")}`,
      "Content-Type": "application/json",
      "X-Idempotency-Key": crypto.randomUUID()
    },
    body: cuerpo ? JSON.stringify(cuerpo) : undefined
  });
  const datos = await respuesta.json();
  if (!respuesta.ok) {
    console.error("Error de Mercado Pago: ", datos);
    throw new Error("Mercado Pago rechazó el pedido");
  }
  return datos;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });

  // Cliente con la clave de servicio: puede escribir suscripciones, que desde la web son solo lectura
  const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

  try {
    // Quién hace el pedido: se toma del token de la sesión, no de lo que mande la web
    const token = (req.headers.get("Authorization") || "").replace("Bearer ", "");
    const {
      data: { user },
      error: errorUsuario
    } = await admin.auth.getUser(token);
    if (errorUsuario || !user) return responder({ error: "Tu sesión expiró. Volvé a ingresar." }, 401);

    const { data: perfiles, error: errorPerfil } = await admin.from("profiles").select("role").eq("id", user.id);
    if (errorPerfil) throw errorPerfil;
    if (perfiles[0]?.role !== "brand") {
      return responder({ error: "Solo las cuentas de marca pueden suscribirse a un plan." }, 403);
    }

    const { accion, plan } = await req.json();

    if (accion === "cancelar") {
      const { data: vigentes, error } = await admin
        .from("subscriptions")
        .select("id, mp_preapproval_id")
        .eq("brand_user_id", user.id)
        .in("status", ["authorized", "paused", "pending"]);
      if (error) throw error;

      for (const suscripcion of vigentes) {
        if (suscripcion.mp_preapproval_id) {
          await mercadoPago(`/preapproval/${suscripcion.mp_preapproval_id}`, "PUT", { status: "cancelled" });
        }
        await admin
          .from("subscriptions")
          .update({ status: "cancelled", updated_at: new Date().toISOString() })
          .eq("id", suscripcion.id);
      }
      return responder({ ok: true });
    }

    if (accion === "consultar") {
      // Al volver de pagar, la web pregunta por el alta pendiente sin esperar al aviso del webhook.
      // El estado se lee de Mercado Pago, no de lo que mande la web.
      const { data: pendientes, error } = await admin
        .from("subscriptions")
        .select("id, mp_preapproval_id")
        .eq("brand_user_id", user.id)
        .eq("status", "pending")
        .not("mp_preapproval_id", "is", null)
        .order("created_at", { ascending: false })
        .limit(1);
      if (error) throw error;
      const pendiente = pendientes[0];
      if (!pendiente) return responder({ status: null });

      const preapproval = await mercadoPago(`/preapproval/${pendiente.mp_preapproval_id}`, "GET");
      if (preapproval.status === "pending") return responder({ status: "pending" });

      const { error: errorActualizar } = await admin
        .from("subscriptions")
        .update({
          status: preapproval.status,
          next_payment_date: preapproval.next_payment_date || null,
          updated_at: new Date().toISOString()
        })
        .eq("id", pendiente.id);
      if (errorActualizar) throw errorActualizar;

      // Cambio de plan: con la nueva suscripción activa, se cancela la anterior
      if (preapproval.status === "authorized") {
        const { data: anteriores, error: errorAnteriores } = await admin
          .from("subscriptions")
          .select("id, mp_preapproval_id")
          .eq("brand_user_id", user.id)
          .in("status", ["authorized", "paused"])
          .neq("id", pendiente.id);
        if (errorAnteriores) throw errorAnteriores;

        for (const anterior of anteriores) {
          if (anterior.mp_preapproval_id) {
            await mercadoPago(`/preapproval/${anterior.mp_preapproval_id}`, "PUT", { status: "cancelled" });
          }
          await admin
            .from("subscriptions")
            .update({ status: "cancelled", updated_at: new Date().toISOString() })
            .eq("id", anterior.id);
        }
      }
      return responder({ status: preapproval.status });
    }

    if (accion !== "crear") return responder({ error: "Pedido no válido." }, 400);

    const { data: planes, error: errorPlan } = await admin.from("plans").select("*").eq("id", plan).eq("active", true);
    if (errorPlan) throw errorPlan;
    const elegido = planes[0];
    if (!elegido) return responder({ error: "El plan elegido no existe." }, 400);

    // Si había un alta sin terminar, se descarta: queda solo la nueva
    await admin
      .from("subscriptions")
      .update({ status: "cancelled", updated_at: new Date().toISOString() })
      .eq("brand_user_id", user.id)
      .eq("status", "pending");

    const { data: nuevas, error: errorAlta } = await admin
      .from("subscriptions")
      .insert({ brand_user_id: user.id, plan_id: elegido.id, status: "pending" })
      .select("id");
    if (errorAlta) throw errorAlta;
    const suscripcion = nuevas[0];

    // Mercado Pago no acepta una dirección de vuelta con # y le agrega ?preapproval_id=...;
    // la web, al abrirse con ese dato, pasa sola a la pantalla Mi plan
    const vuelta = new URL(Deno.env.get("SITIO_URL") || "");

    // Suscripción sin plan asociado y con pago pendiente: la marca carga su medio de pago en Mercado Pago.
    // Si Mercado Pago la rechaza, el alta local se cancela para que la marca pueda volver a elegir.
    const preapproval = await mercadoPago("/preapproval", "POST", {
      reason: `Fintacc · Plan ${elegido.name}`,
      external_reference: String(suscripcion.id),
      payer_email: Deno.env.get("MP_EMAIL_PRUEBA") || user.email,
      auto_recurring: {
        frequency: 1,
        frequency_type: "months",
        transaction_amount: elegido.price,
        currency_id: "ARS"
      },
      back_url: vuelta.toString(),
      status: "pending"
    }).catch(async (error) => {
      await admin.from("subscriptions").update({ status: "cancelled" }).eq("id", suscripcion.id);
      throw error;
    });

    const { error: errorGuardar } = await admin
      .from("subscriptions")
      .update({ mp_preapproval_id: preapproval.id, updated_at: new Date().toISOString() })
      .eq("id", suscripcion.id);
    if (errorGuardar) throw errorGuardar;

    return responder({ url: preapproval.init_point });
  } catch (error) {
    console.error("Error en la suscripción: ", error);
    return responder({ error: "No pudimos conectar con Mercado Pago. Probá de nuevo en unos minutos." }, 500);
  }
});
