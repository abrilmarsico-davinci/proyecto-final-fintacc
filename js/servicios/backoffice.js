/* =========================================================
   Servicio del backoffice
   Alta, edición y baja de productos, locales, categorías y recetas,
   y perfil público de la marca.
   ========================================================= */

/** Tabla de Supabase de cada sección del backoffice. */
const TABLAS_DB = { productos: "products", locales: "stores", categorias: "categories", recetas: "recipes" };

/**
 * Lista los registros de una sección del backoffice. Las marcas solo ven lo que cargaron.
 * @param {keyof TABLAS_DB} tipo Sección del backoffice.
 * @param {string} rol Rol de la cuenta.
 * @returns {Promise<Object[]>}
 */
async function listarRegistros(tipo, rol) {
  let consulta = clienteSupabase().from(TABLAS_DB[tipo]).select("*").order("id", { ascending: false });
  if (rol === ROLES.marca) consulta = consulta.eq("merchant_user_id", await idUsuarioActual());

  const { data, error } = await consulta;

  if (error) {
    console.error("Error al traer los registros del backoffice: ", error);
    throw new Error(mensajeDeError(error));
  }

  return data;
}

/**
 * Obtiene un registro por id.
 * @param {keyof TABLAS_DB} tipo Sección del backoffice.
 * @param {string|number} id Id del registro.
 * @returns {Promise<?Object>} El registro o null si no existe.
 */
async function obtenerRegistro(tipo, id) {
  const { data, error } = await clienteSupabase().from(TABLAS_DB[tipo]).select("*").eq("id", id);

  if (error) {
    console.error("Error al traer el registro: ", error);
    throw new Error(mensajeDeError(error));
  }

  // El id es único, así que llega un registro o ninguno
  return data[0] ?? null;
}

/**
 * Crea o actualiza un registro. Los registros nuevos quedan asignados a la cuenta que los crea.
 * @param {keyof TABLAS_DB} tipo Sección del backoffice.
 * @param {Object} datos Columnas a guardar.
 * @param {?(string|number)} id Id del registro a editar, o null para crear uno nuevo.
 * @returns {Promise<void>}
 */
async function guardarRegistro(tipo, datos, id = null) {
  const tabla = clienteSupabase().from(TABLAS_DB[tipo]);
  let respuesta;
  if (id) {
    respuesta = await tabla.update(datos).eq("id", id);
  } else {
    respuesta = await tabla.insert({ ...datos, merchant_user_id: await idUsuarioActual() });
  }

  if (respuesta.error) {
    console.error("Error al guardar el registro: ", respuesta.error);
    throw new Error(mensajeDeError(respuesta.error));
  }

  invalidarCatalogo();
}

/**
 * Elimina un registro.
 * @param {keyof TABLAS_DB} tipo Sección del backoffice.
 * @param {string|number} id Id del registro.
 * @returns {Promise<void>}
 */
async function eliminarRegistro(tipo, id) {
  const { error } = await clienteSupabase().from(TABLAS_DB[tipo]).delete().eq("id", id);

  if (error) {
    console.error("Error al eliminar el registro: ", error);
    throw new Error(mensajeDeError(error));
  }

  invalidarCatalogo();
}

/**
 * Nombres de todas las categorías, para elegir las de un producto.
 * @returns {Promise<string[]>}
 */
async function obtenerNombresCategorias() {
  const { data, error } = await clienteSupabase().from("categories").select("name").order("name");

  if (error) {
    console.error("Error al traer las categorías: ", error);
    throw new Error(mensajeDeError(error));
  }

  return data.map((c) => c.name);
}

/**
 * Productos disponibles para asociar a una receta.
 * @returns {Promise<Array<{ id: string, name: string, brand: ?string, store_ids: string[] }>>}
 */
async function obtenerProductosParaReceta() {
  const { data, error } = await clienteSupabase().from("products").select("id, name, brand, store_ids").order("name");

  if (error) {
    console.error("Error al traer los productos para la receta: ", error);
    throw new Error(mensajeDeError(error));
  }

  return data;
}

/**
 * Datos que necesita el editor del perfil público: lo cargado por la marca y su perfil actual.
 * @param {string} idUsuario Id de la cuenta de la marca.
 * @returns {Promise<{ categorias: Object[], productos: Object[], locales: Object[], perfil: Object }>}
 */
async function obtenerDatosEditor(idUsuario) {
  const sb = clienteSupabase();
  const [categorias, productos, locales, perfil] = await Promise.all([
    sb.from("categories").select("id, name").order("name"),
    sb.from("products").select("*").eq("merchant_user_id", idUsuario).order("name"),
    sb.from("stores").select("*").eq("merchant_user_id", idUsuario).order("name"),
    sb
      .from("profiles")
      .select("featured_categories, featured_products, featured_stores, logo_url, brand_name, brand_description")
      .eq("id", idUsuario)
  ]);
  // Promise.all devuelve las cuatro respuestas; si alguna trae error se corta acá
  for (const respuesta of [categorias, productos, locales, perfil]) {
    if (respuesta.error) {
      console.error("Error al traer los datos del editor de la marca: ", respuesta.error);
      throw new Error(mensajeDeError(respuesta.error));
    }
  }

  // Como el id es único, llega un solo perfil o ninguno
  if (!perfil.data[0]) throw new Error("No encontramos el perfil de la marca. Volvé a ingresar.");

  // Las categorías son de todo el catálogo: la marca destaca las que usan sus productos
  const usadas = new Set((productos.data || []).flatMap(categoriasDe));

  return {
    categorias: (categorias.data || []).filter((c) => usadas.has(c.name)),
    productos: productos.data || [],
    locales: locales.data || [],
    perfil: perfil.data[0]
  };
}

/**
 * Guarda el perfil público de la marca.
 * @param {string} idUsuario Id de la cuenta de la marca.
 * @param {Object} datos Nombre, descripción, logo y destacados.
 * @returns {Promise<void>}
 * @throws {Error} Si la política de la tabla no permite el cambio.
 */
async function guardarPerfilPublico(idUsuario, datos) {
  const { data, error } = await clienteSupabase().from("profiles").update(datos).eq("id", idUsuario).select("id");

  if (error) {
    console.error("Error al editar el perfil público de la marca: ", error);
    throw new Error(mensajeDeError(error));
  }
  if (!data.length) {
    throw new Error("No pudimos guardar el perfil. Cerrá sesión, volvé a ingresar y probá de nuevo.");
  }
  invalidarCatalogo();
}
