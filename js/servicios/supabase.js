/* =========================================================
   Cliente de Supabase
   Acceso común para todos los servicios.
   ========================================================= */

/**
 * Valores de la columna profiles.role.
 * @enum {string}
 */
const ROLES = {
  usuario: "user",
  marca: "brand",
  administracion: "administrator"
};

/**
 * Devuelve el cliente de Supabase creado en js/supabase-config.js.
 * @returns {SupabaseClient} Cliente configurado con la URL y la publishable key del proyecto.
 * @throws {Error} Si el proyecto todavía no tiene URL o publishable key.
 */
function clienteSupabase() {
  if (!window.fintaccSupabase) {
    throw new Error("Falta configurar Supabase. Completá la URL y la publishable key en js/supabase-config.js.");
  }
  return window.fintaccSupabase;
}

/**
 * Indica si el cliente de Supabase está disponible.
 * @returns {boolean}
 */
function hayConexion() {
  return Boolean(window.fintaccSupabase);
}

/**
 * Mensajes para el usuario según el error que devuelve Supabase.
 * Se buscan por un fragmento del mensaje original (Auth y Storage) o por el código de Postgres.
 * @type {Array<{ busca: string, mensaje: string }>}
 */
const MENSAJES_DE_ERROR = [
  {
    busca: "Invalid login credentials",
    mensaje: "El email o la contraseña no son correctos. Revisalos y probá de nuevo."
  },
  {
    busca: "Email not confirmed",
    mensaje: "Todavía no confirmaste tu email. Buscá el correo que te enviamos y confirmalo."
  },
  { busca: "User already registered", mensaje: "Ya existe una cuenta con ese email. Probá ingresar." },
  { busca: "Password should be", mensaje: "La contraseña es muy débil. Usá al menos 8 caracteres." },
  {
    busca: "should be different from the old password",
    mensaje: "La contraseña nueva tiene que ser distinta de la actual."
  },
  { busca: "rate limit", mensaje: "Hiciste muchos intentos seguidos. Esperá unos minutos y probá de nuevo." },
  { busca: "For security purposes", mensaje: "Por seguridad, esperá unos segundos antes de volver a intentarlo." },
  { busca: "Auth session missing", mensaje: "Tu sesión expiró. Volvé a ingresar." },
  { busca: "JWT expired", mensaje: "Tu sesión expiró. Volvé a ingresar." },
  { busca: "row-level security", mensaje: "No tenés permiso para hacer este cambio." },
  { busca: "permission denied", mensaje: "No tenés permiso para hacer este cambio." },
  { busca: "Failed to fetch", mensaje: "No pudimos conectarnos. Revisá tu conexión a internet y probá de nuevo." },
  { busca: "NetworkError", mensaje: "No pudimos conectarnos. Revisá tu conexión a internet y probá de nuevo." },
  { busca: "exceeded the maximum allowed size", mensaje: "La imagen es demasiado pesada. Elegí una más liviana." },
  { busca: "mime type", mensaje: "Ese tipo de archivo no está permitido. Elegí una imagen JPG, PNG o WebP." },
  { busca: "The resource already exists", mensaje: "Ya existe un archivo con ese nombre. Probá de nuevo." }
];

/** Mensajes según el código de error de Postgres. */
const MENSAJES_POR_CODIGO = {
  23505: "Ya existe un registro con esos datos.",
  23503: "Este dato está relacionado con otros registros y no se puede guardar ni eliminar así.",
  23502: "Falta completar un dato obligatorio.",
  23514: "Alguno de los datos no tiene un valor válido.",
  42501: "No tenés permiso para hacer este cambio."
};

/**
 * Traduce un error de Supabase a un mensaje que entienda cualquier persona.
 * Los errores que lanzan nuestras funciones de la base (código P0001) ya están escritos para el usuario.
 * @param {{ message?: string, code?: string }} error Error devuelto por Supabase.
 * @returns {string} Mensaje para mostrar en pantalla.
 */
function mensajeDeError(error) {
  const texto = error?.message || "";
  if (error?.code === "P0001" && texto) return texto;

  const conocido = MENSAJES_DE_ERROR.find((m) => texto.toLowerCase().includes(m.busca.toLowerCase()));
  if (conocido) return conocido.mensaje;
  if (MENSAJES_POR_CODIGO[error?.code]) return MENSAJES_POR_CODIGO[error.code];

  return "Algo salió mal. Probá de nuevo en unos minutos.";
}

/**
 * Devuelve el id del usuario autenticado.
 * @returns {Promise<string>} UUID del usuario en Supabase Auth.
 * @throws {Error} Si no hay una sesión activa.
 */
async function idUsuarioActual() {
  const { data, error } = await clienteSupabase().auth.getUser();

  if (error) {
    console.error("Error al obtener el usuario autenticado: ", error);
    throw new Error(mensajeDeError(error));
  }
  if (!data.user) throw new Error("Tu sesión expiró. Volvé a ingresar.");

  return data.user.id;
}
