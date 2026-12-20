/* =========================================================
   Planes y suscripciones
   La marca elige, cambia o cancela su plan mensual (Mercado Pago).
   La administración ve el plan de cada marca y puede asignar uno sin cobro.
   ========================================================= */

/** Texto visible de cada estado de una suscripción. */
const ESTADOS_SUSCRIPCION = {
  pending: "Esperando el pago",
  authorized: "Activa",
  paused: "Pausada",
  cancelled: "Cancelada"
};

/**
 * Beneficios de un plan, en el orden en que se comparan.
 * @param {Plan} plan Plan a describir.
 * @returns {Array<{ texto: string, incluido: boolean }>}
 */
function beneficiosDelPlan(plan) {
  const cantidad = (maximo, singular, plural) => {
    if (!maximo) return `${plural[0].toUpperCase()}${plural.slice(1)} sin límite`;
    return `Hasta ${maximo} ${maximo === 1 ? singular : plural}`;
  };

  return [
    { texto: "Perfil público de marca y lugar en el mapa", incluido: true },
    { texto: cantidad(plan.max_stores, "local", "locales"), incluido: true },
    { texto: cantidad(plan.max_products, "producto", "productos"), incluido: true },
    { texto: "Reviews de la comunidad celíaca", incluido: true },
    { texto: "Puntos en caja por QR y validación de cupones", incluido: plan.points },
    { texto: "Marca destacada en el inicio de los usuarios", incluido: plan.featured },
    { texto: "Estadísticas mensuales de compras, puntos y canjes", incluido: plan.stats }
  ];
}

/**
 * Tarjeta de un plan con su precio y beneficios.
 * @param {Plan} plan Plan a mostrar.
 * @param {string} accion Botón: HTML del botón o del texto que va al pie.
 * @param {boolean} esActual Marca la tarjeta como el plan vigente.
 * @returns {string} HTML de la tarjeta.
 */
function tarjetaPlan(plan, accion, esActual) {
  return `
    <article class="plan ${esActual ? "plan-actual" : ""} ${plan.featured ? "plan-full" : ""}">
      <h2>${escapar(plan.name)}</h2>
      <p class="suave chico">${escapar(plan.description || "")}</p>
      <p class="plan-precio">${pesos(plan.price)}<small> / mes</small></p>
      <ul class="beneficios">
        ${beneficiosDelPlan(plan)
          .map(
            (b) =>
              `<li class="${b.incluido ? "" : "no-incluido"}"><span aria-hidden="true">${b.incluido ? "✓" : "—"}</span>${escapar(b.texto)}<span class="visualmente-oculto">${b.incluido ? "" : " (no incluido)"}</span></li>`
          )
          .join("")}
      </ul>
      ${accion}
    </article>`;
}

/**
 * Estado de la suscripción de la marca, con lo que puede hacer en cada caso.
 * @returns {string} HTML del recuadro.
 */
function estadoDeMiPlan() {
  const suscripcion = estado.suscripcion;
  const plan = estado.planes.find((p) => p.id === suscripcion?.plan_id);

  if (!suscripcion || !plan) {
    return `<div class="caja aviso-plan"><h2>Todavía no tenés un plan</h2>
      <p class="suave">Elegí uno para cargar tus productos y locales y empezar a aparecer para la comunidad celíaca.</p></div>`;
  }
  if (suscripcion.status === "pending") {
    return `<div class="caja aviso-plan"><h2>Estamos confirmando tu pago</h2>
      <p class="suave">Elegiste el plan ${escapar(plan.name)}. Cuando Mercado Pago confirme el pago, se activa solo y esta pantalla se actualiza. Puede tardar unos minutos. Si no llegaste a pagar, elegí el plan de nuevo.</p>
      <div class="fila-botones mt-12"><button type="button" class="boton boton-chico" data-accion="actualizar-plan">Actualizar</button></div></div>`;
  }
  const proximoCobro = suscripcion.next_payment_date
    ? ` · Próximo cobro: ${new Date(suscripcion.next_payment_date).toLocaleDateString("es-AR")}`
    : "";
  return `<div class="caja aviso-plan"><span class="etiqueta etiqueta-petroleo">${ESTADOS_SUSCRIPCION[suscripcion.status]}</span>
    <h2 class="mt-12">Plan ${escapar(plan.name)} · ${pesos(plan.price)} por mes</h2>
    <p class="suave chico">${suscripcion.status === "paused" ? "Tu suscripción está pausada en Mercado Pago. Reactivala desde tu cuenta de Mercado Pago para recuperar los beneficios." : `Los beneficios están activos${proximoCobro}.`}</p>
    <div class="fila-botones mt-12"><button type="button" class="boton boton-chico boton-secundario" data-accion="cancelar-plan">Cancelar suscripción</button></div></div>`;
}

/**
 * Pantalla de suscripciones de la administración. La marca ve su plan dentro de Mi perfil.
 * @returns {string} HTML de la pantalla.
 */
function pantallaPlanes() {
  if (estado.usuario.rol === ROLES.administracion) return pantallaSuscripcionesAdministracion();
  return pantallaNoEncontrada();
}

/**
 * Indica si la marca está viendo Mi plan, en su perfil.
 * @returns {boolean}
 */
function estaEnMiPlan() {
  return rutaActual().seccion === "perfil" && ui.pestanaPerfil === "plan";
}

/**
 * Plan de la marca y planes disponibles, para la pestaña Mi plan del perfil.
 * @returns {string} HTML de la sección.
 */
function contenidoMiPlan() {
  const actual = planActual();

  return `
    ${estadoDeMiPlan()}
    <section class="seccion">
      <h2 class="mb-16">${actual ? "Cambiar de plan" : "Elegí tu plan"}</h2>
      <p class="suave chico mb-20">Se cobra todos los meses con Mercado Pago. Podés cambiar o cancelar cuando quieras.</p>
      <div class="planes">
        ${estado.planes
          .map((plan) => {
            const esActual = actual?.id === plan.id;
            const boton = esActual
              ? '<p class="etiqueta etiqueta-petroleo">Tu plan actual</p>'
              : `<button type="button" class="boton ${plan.featured ? "boton-naranja" : ""}" data-accion="elegir-plan" data-id="${plan.id}">${actual ? "Cambiar a este plan" : "Elegir plan"}</button>`;
            return tarjetaPlan(plan, boton, esActual);
          })
          .join("")}
      </div>
    </section>`;
}

/** Espera en curso de la confirmación del pago, para no programar dos a la vez. */
let esperaDelPago = null;

/**
 * Al volver de Mercado Pago, el plan queda "esperando el pago" hasta que se confirma.
 * Mientras la marca está en Mi plan, se consulta a Mercado Pago cada 10 segundos y la pantalla se actualiza sola.
 */
function esperarConfirmacionDelPago() {
  if (esperaDelPago) return;
  esperaDelPago = setTimeout(async () => {
    esperaDelPago = null;
    if (!estaEnMiPlan()) return;
    await revisarPagoPendiente();
  }, 10000);
}

/**
 * Consulta el alta pendiente en Mercado Pago, recarga el plan de la marca y avisa si ya quedó activo.
 * Si la consulta falla, se muestra lo que haya en la base y el webhook lo actualiza después.
 * @returns {Promise<void>}
 */
async function revisarPagoPendiente() {
  try {
    await consultarPagoPendiente();
  } catch (_) {
    /* el aviso del webhook igual actualiza el plan */
  }
  await cargarSuscripcion();
  render();
  if (estado.suscripcion?.status === "authorized") avisar("¡Listo! Tu plan ya está activo.", "exito");
}

/**
 * Pide confirmación antes de cancelar la suscripción de la marca.
 */
function modalConfirmarCancelarPlan() {
  const fondo = abrirModal(`
    <h2>Cancelar suscripción</h2>
    <p class="suave texto-confirmacion">
      Si cancelás, Mercado Pago deja de cobrarte y perdés los beneficios del plan: no vas a poder cargar productos ni locales nuevos, ni puntos. Lo que ya cargaste sigue publicado.
    </p>
    <div class="fila-botones">
      <button type="button" class="boton boton-secundario crecer" data-cerrar>Volver</button>
      <button type="button" class="boton boton-peligro crecer" id="boton-confirmar-cancelar-plan">Cancelar suscripción</button>
    </div>
  `);

  const boton = fondo.querySelector("#boton-confirmar-cancelar-plan");
  boton.addEventListener("click", async () => {
    boton.disabled = true;
    try {
      await cancelarSuscripcion();
      cerrarModal();
      await cargarSuscripcion();
      render();
      avisar("Cancelaste tu suscripción. No se te va a volver a cobrar.", "exito");
    } catch (error) {
      boton.disabled = false;
      avisar(error.message, "error");
    }
  });
}

/**
 * Pantalla de suscripciones para la administración. La lista se carga después de dibujar.
 * @returns {string} HTML de la pantalla.
 */
function pantallaSuscripcionesAdministracion() {
  return estructuraPagina(
    "plan",
    `
    <div class="cabecera-pagina"><h1>Suscripciones</h1><span class="etiqueta etiqueta-marron">Administración</span></div>
    <p class="suave mb-20">Plan de cada marca. Los planes que pagan con Mercado Pago los cambia la propia marca; a las demás les podés asignar uno sin cobro (convenios, pruebas o demos).</p>
    <div id="suscripciones-administracion"><p class="suave">Cargando suscripciones…</p></div>`
  );
}

/**
 * Carga el resumen y la lista de marcas con su plan en #suscripciones-administracion.
 * @returns {Promise<void>}
 */
async function cargarSuscripcionesAdministracion() {
  const contenedor = document.getElementById("suscripciones-administracion");
  if (!contenedor) return;
  try {
    const suscripciones = await listarSuscripciones();
    // Suscripción vigente de cada marca: la más reciente (llegan ordenadas de la más nueva a la más vieja)
    const porMarca = {};
    suscripciones.forEach((s) => (porMarca[s.brand_user_id] ??= s));
    const planDe = (id) => estado.planes.find((p) => p.id === id);
    const activas = Object.values(porMarca).filter((s) => s.status === "authorized");
    const ingresoMensual = activas
      .filter((s) => s.mp_preapproval_id)
      .reduce((total, s) => total + (planDe(s.plan_id)?.price || 0), 0);

    contenedor.innerHTML = `
      <div class="datos mb-20">
        <div class="caja"><p class="chico suave">Marcas con plan activo</p><p class="numero-mediano">${activas.length} de ${db.perfiles.length}</p></div>
        <div class="caja"><p class="chico suave">Ingreso mensual por Mercado Pago</p><p class="numero-mediano">${pesos(ingresoMensual)}</p></div>
      </div>
      <div class="caja lista">
        ${
          db.perfiles.length
            ? db.perfiles
                .map((marca) => {
                  const suscripcion = porMarca[marca.id];
                  const plan = planDe(suscripcion?.plan_id);
                  const pagaConMercadoPago = Boolean(suscripcion?.mp_preapproval_id);
                  const opciones = [`<option value="">Sin plan</option>`]
                    .concat(
                      estado.planes.map(
                        (p) =>
                          `<option value="${p.id}" ${suscripcion?.status === "authorized" && p.id === plan?.id ? "selected" : ""}>${escapar(p.name)}</option>`
                      )
                    )
                    .join("");
                  return `
                <div class="movimiento fila-suscripcion">
                  <span><strong>${escapar(marca.brand_name || marca.name || "Marca")}</strong><br>
                    <span class="suave chico">${plan ? `${escapar(plan.name)} · ${ESTADOS_SUSCRIPCION[suscripcion.status]} · ${pagaConMercadoPago ? "Mercado Pago" : "Sin cobro"}` : "Sin plan"}</span></span>
                  ${
                    pagaConMercadoPago && suscripcion.status !== "pending"
                      ? '<span class="chico suave">La gestiona la marca</span>'
                      : `<span class="asignar-plan">
                    <label class="visualmente-oculto" for="plan-${marca.id}">Plan de ${escapar(marca.brand_name || marca.name || "la marca")}</label>
                    <select id="plan-${marca.id}">${opciones}</select>
                    <button type="button" class="boton boton-chico" data-accion="asignar-plan" data-id="${marca.id}">Guardar</button>
                  </span>`
                  }
                </div>`;
                })
                .join("")
            : '<p class="suave">Todavía no hay cuentas de marca.</p>'
        }
      </div>`;
  } catch (error) {
    contenedor.innerHTML = `<p class="error">${escapar(error.message)}</p>`;
  }
}
