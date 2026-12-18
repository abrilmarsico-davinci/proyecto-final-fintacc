/* =========================================================
   Edge Function: webhook-mercadopago
   Recibe los avisos de Mercado Pago sobre las suscripciones y actualiza la base.
   - subscription_preapproval: la suscripción se autorizó, se pausó o se canceló.
   - subscription_authorized_payment: se hizo (o se intentó) el cobro de un mes.
   El aviso no trae los datos: se valida la firma y después se consultan a la API.
   Se publica sin verificación de sesión (--no-verify-jwt), porque quien llama es Mercado Pago.
   ========================================================= */

import { createClient } from "npm:@supabase/supabase-js@2";

const MP_API = "https://api.mercadopago.com";

/**
 * Consulta un recurso en la API de Mercado Pago.
 * @param {string} ruta Ruta de la API.
 */
async function consultarMercadoPago(ruta: string) {
  const respuesta = await fetch(`${MP_API}${ruta}`, {
    headers: { Authorization: `Bearer ${Deno.env.get("MP_ACCESS_TOKEN")}` }
  });
  const datos = await respuesta.json();
  if (!respuesta.ok) {
    console.error("Error de Mercado Pago: ", datos);
    throw new Error("No se pudo consultar Mercado Pago");
  }
  return datos;
}

/**
 * Pasa un texto a HMAC SHA-256 en hexadecimal.
 * @param {string} secreto Clave secreta de las notificaciones.
 * @param {string} texto Texto a firmar.
 */
async function hmacSha256(secreto: string, texto: string) {
  const codificador = new TextEncoder();
  const clave = await crypto.subtle.importKey(
    "raw",
    codificador.encode(secreto),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"]
  );
  const firma = await crypto.subtle.sign("HMAC", clave, codificador.encode(texto));
  return Array.from(new Uint8Array(firma))
    .map((byte) => byte.toString(16).padStart(2, "0"))
    .join("");
}

/**
 * Valida que el aviso venga de Mercado Pago (mismo método que en clase: manifest + HMAC SHA-256).
 * @param {Request} req Pedido recibido.
 * @param {string} idRecurso Id del recurso avisado (data.id).
 */
async function firmaValida(req: Request, idRecurso: string) {
  const firma = req.headers.get("x-signature") || "";
  const idPedido = req.headers.get("x-request-id") || "";
  const partes = Object.fromEntries(firma.split(",").map((parte) => parte.trim().split("=")));
  if (!partes.ts || !partes.v1) return false;

  const manifest = `id:${String(idRecurso).toLowerCase()};request-id:${idPedido};ts:${partes.ts};`;
  const calculada = await hmacSha256(Deno.env.get("MP_WEBHOOK_SECRET")!, manifest);
  return calculada === partes.v1;
}

Deno.serve(async (req) => {
  const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  const url = new URL(req.url);
  const cuerpo = await req.json().catch(() => ({}));
  const tipo = cuerpo.type || url.searchParams.get("type") || url.searchParams.get("topic");
  const idRecurso = url.searchParams.get("data.id") || cuerpo.data?.id;

  if (!idRecurso || !(await firmaValida(req, idRecurso))) {
    console.error("Aviso rechazado: firma inválida");
    return new Response("Firma inválida", { status: 401 });
  }

  try {
    if (tipo === "subscription_preapproval") {
      const preapproval = await consultarMercadoPago(`/preapproval/${idRecurso}`);

      const { data: locales, error } = await admin
        .from("subscriptions")
        .select("id, brand_user_id")
        .eq("mp_preapproval_id", preapproval.id);
      if (error) throw error;
      const suscripcion = locales[0];
      if (!suscripcion) return new Response("ok", { status: 200 });

      const { error: errorActualizar } = await admin
        .from("subscriptions")
        .update({
          status: preapproval.status,
          next_payment_date: preapproval.next_payment_date || null,
          updated_at: new Date().toISOString()
        })
        .eq("id", suscripcion.id);
      if (errorActualizar) throw errorActualizar;

      // Cambio de plan: al autorizarse la nueva suscripción, se cancela la anterior
      if (preapproval.status === "authorized") {
        const { data: anteriores, error: errorAnteriores } = await admin
          .from("subscriptions")
          .select("id, mp_preapproval_id")
          .eq("brand_user_id", suscripcion.brand_user_id)
          .in("status", ["authorized", "paused"])
          .neq("id", suscripcion.id);
        if (errorAnteriores) throw errorAnteriores;

        for (const anterior of anteriores) {
          if (anterior.mp_preapproval_id) {
            await fetch(`${MP_API}/preapproval/${anterior.mp_preapproval_id}`, {
              method: "PUT",
              headers: {
                Authorization: `Bearer ${Deno.env.get("MP_ACCESS_TOKEN")}`,
                "Content-Type": "application/json"
              },
              body: JSON.stringify({ status: "cancelled" })
            });
          }
          await admin
            .from("subscriptions")
            .update({ status: "cancelled", updated_at: new Date().toISOString() })
            .eq("id", anterior.id);
        }
      }
    }

    if (tipo === "subscription_authorized_payment") {
      const cobro = await consultarMercadoPago(`/authorized_payments/${idRecurso}`);

      const { data: locales, error } = await admin
        .from("subscriptions")
        .select("id")
        .eq("mp_preapproval_id", cobro.preapproval_id);
      if (error) throw error;
      const suscripcion = locales[0];
      if (!suscripcion) return new Response("ok", { status: 200 });

      // Mercado Pago puede repetir el aviso: si el cobro ya estaba, solo se actualiza su estado
      const { error: errorCobro } = await admin.from("subscription_payments").upsert(
        {
          subscription_id: suscripcion.id,
          mp_payment_id: String(cobro.id),
          amount: Math.round(Number(cobro.transaction_amount)),
          status: cobro.payment?.status || cobro.status,
          paid_at: cobro.debit_date || new Date().toISOString()
        },
        { onConflict: "mp_payment_id" }
      );
      if (errorCobro) throw errorCobro;
    }

    return new Response("ok", { status: 200 });
  } catch (error) {
    // Con un error, Mercado Pago vuelve a mandar el aviso más tarde
    console.error("Error al procesar el aviso: ", error);
    return new Response("Error", { status: 500 });
  }
});
