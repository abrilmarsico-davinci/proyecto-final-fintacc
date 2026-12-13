/* =========================================================
   Servicio de cuentas
   Registro, ingreso, sesión y datos personales (Supabase Auth).
   ========================================================= */

/**
 * Datos de la cuenta del usuario autenticado.
 * @typedef {Object} Cuenta
 * @property {string} id UUID del usuario.
 * @property {string} name Nombre visible.
 * @property {string} email Email de la cuenta.
 * @property {"user"|"brand"|"administrator"} role Rol de la cuenta.
 * @property {number} points Puntos disponibles.
 * @property {number} earned Puntos ganados en total (definen el nivel).
 * @property {?string} brand_name Nombre público de la marca, si la cuenta es de una marca.
 * @property {Array<{ detail: string, points: number, date: string }>} movimientos Historial de puntos.
 * @property {Array<{ code: string, points: number, discount: number, status: string }>} cupones Cupones canjeados.
 */

/**
 * Crea una cuenta nueva. El perfil y los puntos de bienvenida los genera un trigger en la base.
 * @param {{ nombre: string, email: string, clave: string }} datos Datos del formulario de registro.
 * @returns {Promise<{ necesitaConfirmacion: boolean }>} Indica si hay que confirmar el email antes de ingresar.
 */
async function registrarUsuario({ nombre, email, clave }) {
  const { data, error } = await clienteSupabase().auth.signUp({
    email,
    password: clave,
    options: { data: { full_name: nombre } }
  });

  if (error) {
    console.error("Error al crear la cuenta: ", error);
    throw new Error(mensajeDeError(error));
  }

  return { necesitaConfirmacion: !data.session };
}

/**
 * Inicia sesión con email y contraseña.
 * @param {{ email: string, clave: string }} datos Credenciales del formulario de ingreso.
 * @returns {Promise<void>}
 */
async function iniciarSesion({ email, clave }) {
  const { error } = await clienteSupabase().auth.signInWithPassword({ email, password: clave });

  if (error) {
    console.error("Error al iniciar sesión: ", error);
    throw new Error(mensajeDeError(error));
  }
}

/**
 * Cierra la sesión actual.
 * @returns {Promise<void>}
 */
async function cerrarSesion() {
  const { error } = await clienteSupabase().auth.signOut();

  if (error) {
    console.error("Error al cerrar sesión: ", error);
    throw new Error(mensajeDeError(error));
  }
}

/**
 * Obtiene el perfil, el historial de puntos y los cupones del usuario autenticado.
 * @returns {Promise<Cuenta>}
 */
async function obtenerCuenta() {
  const sb = clienteSupabase();
  const { data, error } = await sb.auth.getUser();

  if (error) {
    console.error("Error al obtener el usuario autenticado: ", error);
    throw new Error(mensajeDeError(error));
  }
  const usuario = data.user;
  if (!usuario) throw new Error("Tu sesión expiró. Volvé a ingresar.");

  const [perfil, movimientos, cupones] = await Promise.all([
    sb.from("profiles").select("id,name,role,points,earned,brand_name").eq("id", usuario.id),
    sb
      .from("movements")
      .select("detail,points,date:created_at")
      .eq("user_id", usuario.id)
      .order("id", { ascending: false }),
    sb.from("coupons").select("code,points,discount,status").eq("user_id", usuario.id).order("id", { ascending: false })
  ]);

  // Promise.all devuelve las tres respuestas; si alguna trae error se corta acá
  for (const respuesta of [perfil, movimientos, cupones]) {
    if (respuesta.error) {
      console.error("Error al traer los datos de la cuenta: ", respuesta.error);
      throw new Error(mensajeDeError(respuesta.error));
    }
  }

  // Como el id es único, llega un solo perfil o ninguno
  if (!perfil.data[0]) throw new Error("No encontramos el perfil de tu cuenta. Volvé a ingresar.");

  return {
    ...perfil.data[0],
    email: usuario.email,
    movimientos: movimientos.data,
    cupones: cupones.data
  };
}

/**
 * Actualiza el nombre del perfil del usuario autenticado.
 * @param {string} nombre Nombre nuevo.
 * @returns {Promise<void>}
 * @throws {Error} Si la política de la tabla no permite el cambio.
 */
async function actualizarNombre(nombre) {
  const id = await idUsuarioActual();
  const { data, error } = await clienteSupabase().from("profiles").update({ name: nombre }).eq("id", id).select("id");

  if (error) {
    console.error("Error al editar el nombre del perfil: ", error);
    throw new Error(mensajeDeError(error));
  }
  if (!data.length) {
    throw new Error("No pudimos guardar el nombre. Cerrá sesión, volvé a ingresar y probá de nuevo.");
  }
}

/**
 * Cambia la contraseña del usuario autenticado.
 * @param {string} clave Contraseña nueva (mínimo 8 caracteres).
 * @returns {Promise<void>}
 */
async function cambiarClave(clave) {
  const { error } = await clienteSupabase().auth.updateUser({ password: clave });

  if (error) {
    console.error("Error al cambiar la contraseña: ", error);
    throw new Error(mensajeDeError(error));
  }
}

/*
 * Sesión con el patrón Observer
 * El "subject" es el usuario de la sesión actual. Las partes de la aplicación que quieren
 * enterarse de los cambios (observers) se suscriben con suscribirseASesion() y reciben
 * los datos cada vez que alguien ingresa, cierra sesión o la sesión vence, incluso desde otra pestaña.
 */

/** @type {?{ id: string, email: string }} Usuario de la sesión actual, o null sin sesión. */
let usuarioDeSesion = null;

/** @type {Array<(usuario: ?{ id: string, email: string }) => void>} Observers suscriptos. */
let observadoresSesion = [];

if (hayConexion()) {
  // onAuthStateChange se ejecuta al cargar la página con la sesión guardada y en cada cambio de sesión
  clienteSupabase().auth.onAuthStateChange((evento, sesion) => {
    if (sesion !== null) {
      usuarioDeSesion = { id: sesion.user.id, email: sesion.user.email };
    } else {
      usuarioDeSesion = null;
    }
    notificarATodos();
  });
}

/**
 * Suscribe un observer a los cambios de sesión. Recibe enseguida los datos actuales.
 * @param {(usuario: ?{ id: string, email: string }) => void} callback Observer a suscribir.
 * @returns {() => void} Función para cancelar la suscripción.
 */
function suscribirseASesion(callback) {
  observadoresSesion.push(callback);
  notificar(callback);

  return () => {
    observadoresSesion = observadoresSesion.filter((observador) => observador !== callback);
  };
}

/**
 * Le pasa a un observer una copia de los datos de la sesión.
 * @param {(usuario: ?{ id: string, email: string }) => void} callback Observer a notificar.
 */
function notificar(callback) {
  callback(usuarioDeSesion ? { ...usuarioDeSesion } : null);
}

/** Notifica a todos los observers. */
function notificarATodos() {
  observadoresSesion.forEach(notificar);
}
