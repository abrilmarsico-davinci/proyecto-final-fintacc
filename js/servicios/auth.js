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
    throw new Error(error.message);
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
    throw new Error(error.message);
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
    throw new Error(error.message);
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
    throw new Error(error.message);
  }
  const usuario = data.user;
  if (!usuario) throw new Error("No hay una sesión activa.");

  const [perfil, movimientos, cupones] = await Promise.all([
    sb.from("profiles").select("id,name,role,points,earned,brand_name").eq("id", usuario.id).single(),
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
      throw new Error(respuesta.error.message);
    }
  }

  return {
    ...perfil.data,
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
    throw new Error(error.message);
  }
  if (!data.length) throw new Error("No se pudo actualizar el nombre. Revisá los permisos de la cuenta.");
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
    throw new Error(error.message);
  }
}
