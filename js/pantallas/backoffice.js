/* =========================================================
   Backoffice
   Alta, edición y baja de productos, locales, categorías y recetas.
   Las categorías y las recetas son de la administración: las marcas eligen las categorías de cada producto.
   ========================================================= */

/**
 * Textos de cada sección del backoffice, con el género y las tildes de cada palabra.
 * @type {Object<string, { plural: string, singular: string, nuevo: string, este: string, vacio: string }>}
 */
const TEXTOS_BACKOFFICE = {
  productos: {
    plural: "productos",
    singular: "producto",
    nuevo: "Nuevo producto",
    este: "este producto",
    vacio: "No hay productos cargados todavía."
  },
  locales: {
    plural: "locales",
    singular: "local",
    nuevo: "Nuevo local",
    este: "este local",
    vacio: "No hay locales cargados todavía."
  },
  categorias: {
    plural: "categorías",
    singular: "categoría",
    nuevo: "Nueva categoría",
    este: "esta categoría",
    vacio: "No hay categorías cargadas todavía."
  },
  recetas: {
    plural: "recetas",
    singular: "receta",
    nuevo: "Nueva receta",
    este: "esta receta",
    vacio: "No hay recetas cargadas todavía."
  }
};

/**
 * Pestaña del backoffice que corresponde mostrar. Categorías y recetas son solo de la administración.
 * @param {string} rol Rol de la cuenta.
 * @returns {keyof TEXTOS_BACKOFFICE}
 */
function pestanaBackofficeActual(rol) {
  const pestana = ui.pestanaBackoffice || "productos";
  const soloAdministracion = pestana === "categorias" || pestana === "recetas";
  return soloAdministracion && rol !== ROLES.administracion ? "productos" : pestana;
}

/**
 * Backoffice para administración y marcas, con pestañas por tipo de registro.
 * @returns {string} HTML de la pantalla.
 */
function pantallaBackoffice() {
  const rol = estado.usuario.rol;
  if (rol !== ROLES.administracion && rol !== ROLES.marca) return pantallaNoEncontrada();

  const pestana = pestanaBackofficeActual(rol);

  // El backoffice se usa desde una computadora: en pantallas chicas se muestra un aviso en su lugar
  return estructuraPagina(
    "backoffice",
    `
    <div class="solo-movil">
      <h1 class="visualmente-oculto">Backoffice</h1>
      ${volver("#/perfil", "Mi perfil")}
      ${vacio("El backoffice se usa desde una computadora", "Para cargar y editar el contenido, ingresá desde una pantalla más grande.")}
    </div>

    <div class="solo-escritorio">
    <div class="cabecera-pagina">
      <h1>Backoffice</h1>
      ${
        rol === ROLES.administracion
          ? '<span class="etiqueta etiqueta-marron">Administración</span>'
          : '<button type="button" class="etiqueta etiqueta-marron" data-accion="ir-perfil-publico">Ver mi perfil público</button>'
      }
    </div>

    <div class="selector-vista selector-pestanas selector-pestanas-ancho" role="group" aria-label="Secciones del backoffice">
      <button type="button" data-accion="backoffice-pestana" data-valor="productos" aria-pressed="${pestana === "productos"}">Productos</button>
      <button type="button" data-accion="backoffice-pestana" data-valor="locales" aria-pressed="${pestana === "locales"}">Locales</button>
      ${
        rol === ROLES.administracion
          ? `<button type="button" data-accion="backoffice-pestana" data-valor="categorias" aria-pressed="${pestana === "categorias"}">Categorías</button>
      <button type="button" data-accion="backoffice-pestana" data-valor="recetas" aria-pressed="${pestana === "recetas"}">Recetas</button>`
          : ""
      }
    </div>

    ${rol === ROLES.marca ? avisoPlanBackoffice() : ""}

    <section class="caja caja-backoffice">
      <div class="cabecera-backoffice">
        <h2>Gestión de ${TEXTOS_BACKOFFICE[pestana].plural}</h2>
        <button type="button" class="boton boton-chico" data-accion="backoffice-nuevo" data-tipo="${pestana}">+ ${TEXTOS_BACKOFFICE[pestana].nuevo}</button>
      </div>
      <div id="backoffice-registros" class="lista">
        <p class="suave">Cargando datos...</p>
      </div>
    </section>
    </div>
  `
  );
}

/**
 * Recuerda a la marca qué le permite cargar su plan, o que necesita uno.
 * @returns {string} HTML del aviso.
 */
function avisoPlanBackoffice() {
  const plan = planActual();
  if (!plan) {
    return `<div class="caja aviso-plan"><h2>Necesitás un plan para cargar productos y locales</h2>
      <p class="suave mb-20">Podés editar lo que ya está cargado. Para sumar productos y locales nuevos, elegí un plan.</p>
      <a class="boton boton-chico" href="#/plan">Ver planes</a></div>`;
  }
  const limite = (maximo, plural) => (maximo ? `hasta ${maximo} ${plural}` : `${plural} sin límite`);
  return `<p class="suave chico mb-16">Plan ${escapar(plan.name)}: ${limite(plan.max_products, "productos")} y ${limite(plan.max_stores, "locales")}. <a href="#/plan">Cambiar de plan</a></p>`;
}

/**
 * Carga los registros de la pestaña activa en #backoffice-registros.
 * @param {keyof TABLAS_DB} pestana Pestaña activa.
 * @param {string} rol Rol de la cuenta.
 * @returns {Promise<void>}
 */
async function cargarTablaBackoffice(pestana, rol) {
  const contenedor = document.getElementById("backoffice-registros");
  if (!contenedor) return;

  try {
    const registros = await listarRegistros(pestana, rol);

    if (!registros.length) {
      contenedor.innerHTML = `<p class="suave">${TEXTOS_BACKOFFICE[pestana].vacio}</p>`;
      return;
    }

    contenedor.innerHTML = registros
      .map((registro) => {
        const titulo = registro.name;
        let subtitulo = "";

        if (pestana === "productos")
          subtitulo = `${pesos(Number(registro.price) || 0)} · ${registro.category || "Sin categoría"}`;
        if (pestana === "locales")
          subtitulo = `${registro.address || ""} · ${registro.status === "inactive" ? "Inactivo" : "Activo"}`;
        if (pestana === "recetas") {
          const r = normalizarReceta(registro);
          subtitulo = `${r.momento} · ${r.minutos} min · ${r.idsProductos.length} producto(s)`;
        }

        return `
        <div class="movimiento fila-backoffice">
          <span class="crecer">
            <strong>${escapar(titulo)}</strong><br>
            <span class="suave chico">${escapar(subtitulo)}</span>
          </span>
          <div class="acciones-fila">
            <button type="button" class="boton boton-chico boton-editar" data-accion="backoffice-editar" data-tipo="${pestana}" data-id="${escapar(registro.id)}" aria-label="Editar ${escapar(titulo)}">${icono("lapiz")}</button>
            <button type="button" class="boton boton-chico boton-eliminar" data-accion="backoffice-borrar" data-tipo="${pestana}" data-id="${escapar(registro.id)}" aria-label="Eliminar ${escapar(titulo)}">${icono("basura")}</button>
          </div>
        </div>
      `;
      })
      .join("");
  } catch (e) {
    contenedor.innerHTML = `<p class="error">Error al cargar: ${escapar(e.message)}</p>`;
  }
}

/**
 * Fotos guardadas de un registro. Los registros viejos solo tienen image_url.
 * @param {Object} registro Producto, local o receta.
 * @returns {string[]} URLs de las fotos.
 */
function fotosDelRegistro(registro) {
  const fotos = comoArray(registro.images);
  if (fotos.length) return fotos;
  return registro.image_url ? [registro.image_url] : [];
}

/**
 * Miniaturas de las fotos cargadas en el formulario.
 * @param {string[]} fotos URLs de las fotos.
 * @returns {string} HTML de las miniaturas.
 */
function miniaturas(fotos) {
  return fotos.map((foto) => `<img class="miniatura" src="${urlSegura(foto)}" alt="">`).join("");
}

/**
 * Campo para subir varias fotos, con las miniaturas de las que ya tiene el registro.
 * @param {string} titulo Título del campo.
 * @param {string[]} fotos URLs de las fotos actuales.
 * @returns {string} HTML del campo.
 */
function campoFotos(titulo, fotos) {
  return `
      <div class="campo">
        <span class="etiqueta-campo">${titulo} (podés elegir varias)</span>
        <label class="zona-archivo" for="campo-imagenes">
          <span class="texto-acento chico">Hacé clic para subir fotos</span>
          <span class="ayuda-archivo">Formatos JPG, PNG o WebP. La primera es la principal.</span>
        </label>
        <input type="file" id="campo-imagenes" class="visualmente-oculto" accept="image/jpeg,image/png,image/webp" multiple>
        <div class="fila-chips" id="vista-previa-imagenes">${miniaturas(fotos)}</div>
      </div>`;
}

/**
 * Formulario de alta o edición de un producto, local, categoría o receta, con subida de fotos.
 * @param {keyof TABLAS_DB} tipo Tipo de registro.
 * @param {?string} [id=null] Id del registro a editar; sin id crea uno nuevo.
 * @returns {Promise<void>}
 */
async function modalFormularioBackoffice(tipo, id = null) {
  const esEdicion = !!id;
  let registro = {};
  let categoriasExistentes = [];
  let productosDisponibles = [];
  try {
    if (esEdicion) registro = (await obtenerRegistro(tipo, id)) || {};
    if (tipo === "productos") categoriasExistentes = await obtenerNombresCategorias();
    if (tipo === "recetas") productosDisponibles = await obtenerProductosParaReceta();
  } catch (error) {
    avisar(error.message, "error");
    return;
  }

  // Fotos del producto, local o receta (la primera es la principal)
  let fotos = fotosDelRegistro(registro);
  let camposHTML = "";
  let productosReceta = [];

  if (tipo === "productos") {
    const categoriasSeleccionadas = categoriasDe(registro);

    camposHTML = `
      <div class="campo"><label for="backoffice-nombre">Nombre del producto</label><input type="text" id="backoffice-nombre" name="nombre" value="${escapar(registro.name || "")}" required></div>
      <div class="campo"><label for="backoffice-marca">Marca del producto</label><input type="text" id="backoffice-marca" name="marca" value="${escapar(registro.brand || (estado.usuario.rol === ROLES.marca ? estado.usuario.nombreMarca || "" : ""))}" placeholder="Ej: Sintaxis, Doña Pacha" required></div>

      <fieldset class="campo">
        <legend>Categorías</legend>
        <div class="lista-checkboxes">
          ${categoriasExistentes
            .map(
              (c) => `
            <label>
              <input type="checkbox" name="categorias" value="${escapar(c)}" ${categoriasSeleccionadas.includes(c) ? "checked" : ""}>
              ${escapar(c)}
            </label>
          `
            )
            .join("")}
          ${!categoriasExistentes.length ? '<p class="suave chico p-8">No hay categorías creadas.</p>' : ""}
        </div>
      </fieldset>

      ${campoFotos("Fotos del producto", fotos)}

      <div class="campo">
        <label for="backoffice-precio">Precio</label>
        <div class="campo-precio">
          <span aria-hidden="true">$</span>
          <input id="backoffice-precio" name="precio" type="text" value="${registro.price ? Number(registro.price).toLocaleString("es-AR") : ""}" inputmode="decimal" placeholder="Ej: 1.500,50" required>
        </div>
      </div>
    `;
  } else if (tipo === "locales") {
    camposHTML = `
      <div class="campo"><label for="backoffice-nombre">Nombre del local</label><input type="text" id="backoffice-nombre" name="nombre" value="${escapar(registro.name || "")}" required></div>
      <div class="campo"><label for="backoffice-direccion">Dirección</label><input type="text" id="backoffice-direccion" name="direccion" value="${escapar(registro.address || "")}" required></div>
      
      <div class="campo">
        <label for="backoffice-tipo">Tipo de local</label>
        <select id="backoffice-tipo" name="tipo" required>
          <option value="">Elegí una opción</option>
          ${["Restaurante", "Dietética", "Panadería", "Café", "Otro"].map((t) => `<option ${registro.type === t ? "selected" : ""}>${t}</option>`).join("")}
        </select>
      </div>

      <div class="campo">
        <label for="backoffice-menu">Link del menú (opcional)</label>
        <input id="backoffice-menu" name="menu" type="url" value="${escapar(registro.menu_url || "")}" placeholder="Ej: https://misitio.com/menu.pdf">
      </div>

      ${campoFotos("Fotos del local", fotos)}
    `;
  } else if (tipo === "categorias") {
    camposHTML = `<div class="campo"><label for="backoffice-nombre">Nombre de la categoría</label><input type="text" id="backoffice-nombre" name="nombre" value="${escapar(registro.name || "")}" required></div>`;
  } else if (tipo === "recetas") {
    const r = normalizarReceta(registro);
    const momentos = ["Desayuno", "Almuerzo", "Merienda", "Cena"];
    camposHTML = `
      <div class="campo"><label for="backoffice-nombre">Título de la receta</label><input type="text" id="backoffice-nombre" name="nombre" value="${escapar(r.nombre)}" required></div>
      <div class="campo"><label for="backoffice-momento">Momento del día</label><select id="backoffice-momento" name="momento">${momentos.map((m) => `<option ${r.momento === m ? "selected" : ""}>${m}</option>`).join("")}</select></div>
      <div class="campo"><label for="backoffice-minutos">Minutos</label><input id="backoffice-minutos" name="minutos" type="number" min="1" value="${esEdicion ? r.minutos : ""}" required></div>
      <div class="campo"><label for="backoffice-porciones">Porciones</label><input id="backoffice-porciones" name="porciones" type="number" min="1" value="${esEdicion ? r.porciones : ""}" required></div>
      <div class="campo"><label for="backoffice-ingredientes">Ingredientes (uno por línea)</label><textarea id="backoffice-ingredientes" name="ingredientes" rows="5" placeholder="Ej: 250 g de premezcla para chipá">${escapar(r.ingredientes.join("\n"))}</textarea></div>
      <div class="campo"><label for="backoffice-pasos">Paso a paso (un paso por línea)</label><textarea id="backoffice-pasos" name="pasos" rows="6" placeholder="Ej: Precalentá el horno a 200 °C.">${escapar(r.pasos.join("\n"))}</textarea></div>

      <fieldset class="campo">
        <legend>Productos de la receta</legend>
        <input type="search" class="buscador-lista" id="buscador-productos-receta" placeholder="Buscar producto..." aria-label="Buscar producto">
        <div class="lista-checkboxes" id="lista-productos-receta">
          ${productosDisponibles
            .map(
              (pr) => `
            <label data-nombre="${escapar((pr.name + " " + (pr.brand || "")).toLowerCase())}">
              <input type="checkbox" name="productos" value="${escapar(pr.id)}" ${r.idsProductos.includes(String(pr.id)) ? "checked" : ""}>
              ${escapar(pr.name)}${pr.brand ? ` · ${escapar(pr.brand)}` : ""}
            </label>`
            )
            .join("")}
          ${!productosDisponibles.length ? '<p class="suave chico p-8">No hay productos cargados.</p>' : ""}
        </div>
      </fieldset>

      ${campoFotos("Fotos de la receta", fotos)}
    `;
    productosReceta = productosDisponibles;
  }

  const fondo = abrirModal(`
    <h2>${esEdicion ? `Editar ${TEXTOS_BACKOFFICE[tipo].singular}` : TEXTOS_BACKOFFICE[tipo].nuevo}</h2>
    <form class="mt-16" id="formulario-backoffice">
      ${camposHTML}
      <button class="boton boton-ancho mt-20" type="submit">Guardar</button>
    </form>
  `);

  const campoImagenes = fondo.querySelector("#campo-imagenes");

  if (campoImagenes) {
    campoImagenes.addEventListener("change", async (e) => {
      const archivos = Array.from(e.target.files);
      if (!archivos.length) return;

      // Las fotos nuevas se previsualizan con FileReader mientras se suben
      const cajaVistaPrevia = fondo.querySelector("#vista-previa-imagenes");
      const previas = await Promise.all(archivos.map((archivo) => leerImagen(archivo).catch(() => "")));
      previas.filter(Boolean).forEach((url) => {
        const miniatura = document.createElement("img");
        miniatura.className = "miniatura subiendo";
        miniatura.alt = "";
        miniatura.src = url;
        cajaVistaPrevia.appendChild(miniatura);
      });
      const botonGuardar = fondo.querySelector("#formulario-backoffice button[type='submit']");
      if (botonGuardar) {
        botonGuardar.disabled = true;
        botonGuardar.textContent = "Subiendo fotos...";
      }

      const urlsNuevas = [];
      const errores = [];

      for (const archivo of archivos) {
        try {
          urlsNuevas.push(await subirImagen(archivo));
        } catch (error) {
          errores.push(error.message);
        }
      }
      if (errores.length) avisar(`No se pudo subir ${errores.length} foto(s): ${errores[0]}`, "error");
      if (botonGuardar) {
        botonGuardar.disabled = false;
        botonGuardar.textContent = "Guardar";
      }
      e.target.value = "";

      fotos = [...fotos, ...urlsNuevas];
      cajaVistaPrevia.innerHTML = miniaturas(fotos);
    });
  }

  // Buscador de productos de la receta
  const buscadorProductos = fondo.querySelector("#buscador-productos-receta");
  if (buscadorProductos) {
    const etiquetasProducto = Array.from(fondo.querySelectorAll("#lista-productos-receta label"));
    buscadorProductos.addEventListener("input", (ev) => {
      const t = ev.target.value.toLowerCase();
      etiquetasProducto.forEach((l) => {
        l.hidden = !l.dataset.nombre.includes(t);
      });
    });
  }

  // Formato del precio mientras se escribe
  const campoPrecio = fondo.querySelector("input[name='precio']");
  if (campoPrecio) {
    campoPrecio.addEventListener("input", (e) => {
      let digitos = e.target.value.replace(/\D/g, "");
      if (!digitos) {
        e.target.value = "";
        return;
      }
      if (e.target.value.includes(",")) {
        const partes = e.target.value.split(",");
        const entero = partes[0].replace(/\D/g, "");
        const decimal = partes[1] ? partes[1].replace(/\D/g, "").slice(0, 2) : "";
        e.target.value = `${Number(entero || 0).toLocaleString("es-AR")},${decimal}`;
      } else {
        e.target.value = Number(digitos).toLocaleString("es-AR");
      }
    });
  }

  // Guardar
  fondo.querySelector("#formulario-backoffice").addEventListener("submit", async (e) => {
    e.preventDefault();
    const datosFormulario = new FormData(e.target);

    const valores = {};

    if (tipo === "productos") {
      const categoriasMarcadas = datosFormulario.getAll("categorias");
      let textoPrecio = datosFormulario.get("precio") || "0";
      textoPrecio = textoPrecio.replace(/\./g, "").replace(",", ".");

      valores.name = datosFormulario.get("nombre");

      valores.brand =
        String(datosFormulario.get("marca") || "").trim() ||
        registro.brand ||
        estado.usuario.nombreMarca ||
        estado.usuario.nombre;

      valores.category = categoriasMarcadas.join(", ");
      valores.price = parseFloat(textoPrecio) || 0;
    } else if (tipo === "locales") {
      valores.name = datosFormulario.get("nombre");
      valores.address = datosFormulario.get("direccion");
      valores.type = datosFormulario.get("tipo");
      valores.menu_url = datosFormulario.get("menu");
    } else if (tipo === "categorias") {
      valores.name = datosFormulario.get("nombre");
    } else if (tipo === "recetas") {
      const lineas = (campo) =>
        String(datosFormulario.get(campo) || "")
          .split("\n")
          .map((x) => x.trim())
          .filter(Boolean);
      const idsProductos = datosFormulario.getAll("productos");
      const idsLocalesReceta = [
        ...new Set(
          productosReceta.filter((pr) => idsProductos.includes(String(pr.id))).flatMap((pr) => comoArray(pr.store_ids))
        )
      ];
      valores.name = datosFormulario.get("nombre");
      valores.moment = datosFormulario.get("momento");
      valores.minutes = Number(datosFormulario.get("minutos"));
      valores.servings = Number(datosFormulario.get("porciones"));
      valores.ingredients = lineas("ingredientes");
      valores.steps = lineas("pasos");
      valores.product_ids = idsProductos;
      valores.store_ids = idsLocalesReceta;
      if (!esEdicion) valores.id = `receta-${Date.now()}`;
    }

    if (tipo !== "categorias") {
      valores.images = fotos;
      if (fotos.length) valores.image_url = fotos[0];
    }

    // Los locales nuevos necesitan id, token de QR y estado inicial
    if (!esEdicion) {
      if (tipo === "locales") {
        valores.id = `local-${Date.now()}`;
        valores.qr_token = `FINTACC-STORE-${Date.now()}`;
        valores.status = "active";
      }
    }

    // Un campo vacío se guarda como null, así se puede borrar un dato opcional como el link del menú
    const datosAGuardar = Object.fromEntries(
      Object.entries(valores).map(([campo, valor]) => [campo, valor === "" ? null : valor])
    );

    try {
      await guardarRegistro(tipo, datosAGuardar, esEdicion ? id : null);

      cerrarModal();
      avisar("Guardado correctamente", "exito");
      cargarTablaBackoffice(tipo, estado.usuario.rol);
    } catch (err) {
      avisar("Error al guardar: " + err.message, "error");
    }
  });
}

/**
 * Pide confirmación y elimina un registro del backoffice.
 * @param {keyof TABLAS_DB} tipo Tipo de registro.
 * @param {string} id Id del registro.
 */
function modalConfirmarBorrar(tipo, id) {
  const fondo = abrirModal(`
    <h2>Confirmar eliminación</h2>
    <p class="suave texto-confirmacion">
      ¿Querés eliminar ${TEXTOS_BACKOFFICE[tipo].este}? Esta acción no se puede deshacer.
    </p>
    <div class="fila-botones">
      <button type="button" class="boton boton-secundario crecer" data-cerrar>Cancelar</button>
      <button type="button" class="boton boton-peligro crecer" id="boton-confirmar-eliminar">Eliminar</button>
    </div>
  `);

  fondo.querySelector("#boton-confirmar-eliminar").addEventListener("click", async () => {
    try {
      await eliminarRegistro(tipo, id);

      cerrarModal();
      avisar("Eliminado correctamente", "exito");
      cargarTablaBackoffice(tipo, estado.usuario.rol);
    } catch (err) {
      avisar("Error al eliminar: " + err.message, "error");
    }
  });
}
