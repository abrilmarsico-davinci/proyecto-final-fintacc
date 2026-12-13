/* =========================================================
   Servicio de imágenes
   Subida de archivos al bucket brand_assets de Supabase Storage.
   ========================================================= */

const BUCKET_IMAGENES = "brand_assets";

/**
 * Sube una imagen y devuelve su URL pública.
 * El nombre del archivo lleva el id de la cuenta para evitar choques entre marcas.
 * @param {File} archivo Imagen elegida en el formulario.
 * @returns {Promise<string>} URL pública de la imagen.
 */
async function subirImagen(archivo) {
  const sb = clienteSupabase();
  const idUsuario = await idUsuarioActual();
  const extension = archivo.name.split(".").pop();
  // Cada cuenta tiene su carpeta y cada imagen un nombre único, para que no se pisen
  const nombre = `${idUsuario}/${crypto.randomUUID()}.${extension}`;

  const { error } = await sb.storage.from(BUCKET_IMAGENES).upload(nombre, archivo);

  if (error) {
    console.error("Error al subir la imagen: ", error);
    throw new Error(mensajeDeError(error));
  }

  const { data } = sb.storage.from(BUCKET_IMAGENES).getPublicUrl(nombre);
  return data.publicUrl;
}
