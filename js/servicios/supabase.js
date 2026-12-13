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
 * Devuelve el id del usuario autenticado.
 * @returns {Promise<string>} UUID del usuario en Supabase Auth.
 * @throws {Error} Si no hay una sesión activa.
 */
async function idUsuarioActual() {
  const { data, error } = await clienteSupabase().auth.getUser();

  if (error) {
    console.error("Error al obtener el usuario autenticado: ", error);
    throw new Error(error.message);
  }
  if (!data.user) throw new Error("Tu sesión expiró. Volvé a ingresar.");

  return data.user.id;
}
