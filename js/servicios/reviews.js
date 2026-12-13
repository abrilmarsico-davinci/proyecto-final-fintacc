/* =========================================================
   Servicio de reviews
   Lectura, publicación y actualización en tiempo real.
   ========================================================= */

const CAMPOS_REVIEW = "id,target,stars,text,author,created_at";

/**
 * Obtiene todas las reviews, de la más nueva a la más vieja.
 * @returns {Promise<Array<{ id: number, target: string, stars: number, text: string, author: string }>>}
 */
async function obtenerReviews() {
  const { data, error } = await clienteSupabase()
    .from("reviews")
    .select(CAMPOS_REVIEW)
    .order("id", { ascending: false });

  if (error) {
    console.error("Error al traer las reviews: ", error);
    throw new Error(mensajeDeError(error));
  }

  return data;
}

/**
 * Publica una review del usuario autenticado, firmada con el nombre de su perfil.
 * @param {{ objetivo: string, estrellas: number, texto: string }} review Local o producto, puntuación y texto.
 * @returns {Promise<{ id: number, target: string, stars: number, text: string, author: string }>} Review guardada.
 */
async function publicarReview({ objetivo, estrellas, texto }) {
  const sb = clienteSupabase();
  const idUsuario = await idUsuarioActual();

  const { data: perfiles, error: errorPerfil } = await sb.from("profiles").select("name").eq("id", idUsuario);
  if (errorPerfil) {
    console.error("Error al traer el nombre del autor de la review: ", errorPerfil);
    throw new Error(mensajeDeError(errorPerfil));
  }
  // Como el id es único, llega un solo perfil o ninguno
  const perfil = perfiles[0];
  if (!perfil) throw new Error("No encontramos el perfil de tu cuenta. Volvé a ingresar.");

  const { data, error } = await sb
    .from("reviews")
    .insert({ user_id: idUsuario, author: perfil.name, target: objetivo, stars: estrellas, text: texto })
    // El .select() después del .insert() devuelve el registro creado
    .select(CAMPOS_REVIEW);

  if (error) {
    console.error("Error al publicar la review: ", error);
    throw new Error(mensajeDeError(error));
  }

  return data[0];
}

/**
 * Escucha las reviews nuevas con Supabase Realtime.
 * @param {(review: Object) => void} alRecibir Se ejecuta con cada fila insertada.
 * @returns {() => void} Función para cancelar la suscripción.
 */
function suscribirReviews(alRecibir) {
  const canal = clienteSupabase().channel("reviews-publicas");

  canal.on(
    "postgres_changes",
    {
      event: "INSERT",
      schema: "public",
      table: "reviews"
    },
    (payload) => {
      alRecibir(payload.new);
    }
  );

  canal.subscribe();

  return () => {
    canal.unsubscribe();
  };
}
