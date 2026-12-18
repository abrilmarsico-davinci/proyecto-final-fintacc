/* =========================================================
   Servicio de suscripciones
   Planes de las marcas, alta y baja en Mercado Pago (por la Edge Function "suscripcion")
   y asignación de planes desde la administración.
   ========================================================= */

/**
 * Plan de suscripción de las marcas.
 * @typedef {Object} Plan
 * @property {string} id Id del plan (basico, intermedio, full).
 * @property {string} name Nombre visible.
 * @property {string} description Para quién es el plan.
 * @property {number} price Precio mensual en pesos.
 * @property {?number} max_products Productos permitidos (null = sin límite).
 * @property {?number} max_stores Locales permitidos (null = sin límite).
 * @property {boolean} points Incluye carga de puntos y validación de cupones.
 * @property {boolean} featured Muestra la marca como destacada en el inicio.
 * @property {boolean} stats Incluye estadísticas de ventas.
 */

/**
 * Lista los planes activos, del más barato al más completo.
 * @returns {Promise<Plan[]>}
 */
async function listarPlanes() {
  const { data, error } = await clienteSupabase().from("plans").select("*").order("position");

  if (error) {
    console.error("Error al traer los planes: ", error);
    throw new Error(mensajeDeError(error));
  }

  return data;
}

/**
 * Trae la suscripción más reciente de la marca que inició sesión.
 * @returns {Promise<?{ id: number, plan_id: string, status: string, next_payment_date: ?string }>} null si nunca se suscribió.
 */
async function obtenerMiSuscripcion() {
  const { data, error } = await clienteSupabase()
    .from("subscriptions")
    .select("id, plan_id, status, next_payment_date, updated_at")
    .eq("brand_user_id", await idUsuarioActual())
    .neq("status", "cancelled")
    .order("created_at", { ascending: false })
    .limit(1);

  if (error) {
    console.error("Error al traer la suscripción: ", error);
    throw new Error(mensajeDeError(error));
  }

  return data[0] ?? null;
}

/**
 * Llama a la Edge Function "suscripcion" con la sesión actual.
 * Los errores de la función llegan con un mensaje propio, ya pensado para la marca.
 * @param {Object} pedido Acción y datos.
 * @returns {Promise<Object>} Respuesta de la función.
 */
async function pedirASuscripcion(pedido) {
  const { data, error } = await clienteSupabase().functions.invoke("suscripcion", { body: pedido });

  if (error) {
    console.error("Error en la suscripción: ", error);
    let mensaje = mensajeDeError(error);
    try {
      mensaje = (await error.context.json()).error || mensaje;
    } catch (_) {
      /* la respuesta no trae un mensaje propio */
    }
    throw new Error(mensaje);
  }

  return data;
}

/**
 * Crea la suscripción mensual al plan elegido y devuelve la página de pago de Mercado Pago.
 * @param {string} idPlan Plan elegido.
 * @returns {Promise<string>} URL del checkout de Mercado Pago.
 */
async function suscribirseAPlan(idPlan) {
  const respuesta = await pedirASuscripcion({ accion: "crear", plan: idPlan });
  return respuesta.url;
}

/**
 * Pregunta a Mercado Pago (a través de la Edge Function) cómo quedó el alta pendiente de la marca
 * y actualiza la base. Sirve al volver de pagar, sin esperar al aviso del webhook.
 * @returns {Promise<?string>} Estado de la suscripción en Mercado Pago, o null si no había alta pendiente.
 */
async function consultarPagoPendiente() {
  const respuesta = await pedirASuscripcion({ accion: "consultar" });
  return respuesta.status;
}

/**
 * Cancela la suscripción de la marca en Mercado Pago y en la base.
 * @returns {Promise<void>}
 */
async function cancelarSuscripcion() {
  await pedirASuscripcion({ accion: "cancelar" });
}

/**
 * Lista las suscripciones vigentes de todas las marcas (solo administración).
 * @returns {Promise<Array<{ brand_user_id: string, plan_id: string, status: string, next_payment_date: ?string, mp_preapproval_id: ?string }>>}
 */
async function listarSuscripciones() {
  const { data, error } = await clienteSupabase()
    .from("subscriptions")
    .select("brand_user_id, plan_id, status, next_payment_date, mp_preapproval_id, created_at")
    .neq("status", "cancelled")
    .order("created_at", { ascending: false });

  if (error) {
    console.error("Error al traer las suscripciones: ", error);
    throw new Error(mensajeDeError(error));
  }

  return data;
}

/**
 * Asigna un plan sin cobro a una marca, o se lo quita (solo administración).
 * @param {string} idMarca Id de la cuenta de la marca.
 * @param {?string} idPlan Plan a asignar, o null para quitarlo.
 * @returns {Promise<void>}
 */
async function asignarPlan(idMarca, idPlan) {
  const { error } = await clienteSupabase().rpc("assign_plan", { p_brand: idMarca, p_plan: idPlan });

  if (error) {
    console.error("Error al asignar el plan: ", error);
    throw new Error(mensajeDeError(error));
  }
}
