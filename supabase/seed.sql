-- Fintacc · datos iniciales (seeder)
-- Planes de suscripción para las marcas, categorías de productos, y marcas, locales, productos y recetas reales sin TACC de CABA,
-- tomados de fuentes públicas.
-- Se ejecuta después de las migraciones. Si un registro ya existe, no se modifica (on conflict do nothing).
-- Las cuentas dueñas (owner_user_id, merchant_user_id) no se incluyen: se asignan después,
-- como explica el README en "Preparar una cuenta de marca para la demo".

begin;

-- plans (3). Precios mensuales en pesos argentinos.
insert into public.plans (id, name, description, price, max_products, max_stores, points, featured, stats, position)
values ('basico', 'Básico', 'Para empezar a estar en el mapa de la comunidad celíaca.', 20000, 20, 1, false, false, false, 1)
on conflict (id) do nothing;
insert into public.plans (id, name, description, price, max_products, max_stores, points, featured, stats, position)
values ('intermedio', 'Intermedio', 'Para fidelizar clientes con puntos y cupones en tus locales.', 45000, 100, 5, true, false, false, 2)
on conflict (id) do nothing;
insert into public.plans (id, name, description, price, max_products, max_stores, points, featured, stats, position)
values ('full', 'Full', 'Para crecer con visibilidad destacada y estadísticas de tus ventas.', 70000, null, null, true, true, true, 3)
on conflict (id) do nothing;

-- categories (7). Lista fija: las marcas las eligen al cargar sus productos.
insert into public.categories (name)
select c.name
from (values
  ('Panificados'),
  ('Dulces y pastelería'),
  ('Galletitas y snacks'),
  ('Harinas y premezclas'),
  ('Almacén'),
  ('Refrigerados y congelados'),
  ('Bebidas y cafetería')
) as c(name)
where not exists (select 1 from public.categories x where x.name = c.name);

-- brands (16)
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('almacen-libre', 'Almacén Libre', 'Tienda sin gluten.', null, null, null, '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('amitie', 'Amitié', 'Café de comida casera sin TACC con premezclas propias: sándwiches de pan de chipá, tortas y budines.', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSe65nqRNqFQJr2bluAPBq6WyBR_-U-Vekl2JErLK2uWqrissat2Dt-nms&s=10', null, null, '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('botica-sefaradi', 'La Botica Sefaradí', 'Cocina sefaradí totalmente apta para celíacos, con take away: knishes, bohíos y empanadas de pastrón.', 'https://images.rappi.com.ar/restaurants_logo/567823212-1752529291166.png', null, null, '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('celinda', 'Celinda', 'Almacén sin TACC: cada producto cuenta con certificación libre de gluten. Envíos a todo el país.', 'https://acdn-us.mitiendanube.com/stores/001/326/060/themes/common/logo-1832440942-1684253429-39290320300bca08764950f6595f02fb1684253430-640-0.webp', 'https://tienda.celinda.com.ar/', null, '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('celipanes', 'Celipanes', 'Panificados y pastelería artesanal sin gluten, con opciones sin lactosa, veganas y keto. Tienda online con envíos a todo CABA (miércoles y viernes) y gran parte de GBA; envío gratis en CABA desde $70.000.', 'http://acdn-us.mitiendanube.com/stores/006/407/124/themes/common/ogimage-1524849528-1754015235-8bf953e2631fe54b98f69ab194657f8c1754015235.png?0', 'https://celipanes.com/', 'celipanes', '2026-11-15T19:57:06.16664+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('churros-el-topo', 'Churros El Topo', 'Sucursal 100% sin gluten de la churrería El Topo: churros rellenos de dulce de leche y chipá.', 'https://pedidosya.dhmedia.io/image/pedidosya/restaurants/logo-churros-el-topo-0101.png', null, null, '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('cocelia', 'Cocelia', 'Confitería con carta 100% gluten free en Caballito: medialunas, alfajores de maicena y pastafrola.', 'https://www.cocelia.com.ar/images/logo.png', 'http://www.cocelia.com.ar/', 'cocelia.bakery', '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('cucina-paradiso', 'Cucina Paradiso Senza Glutine', 'Restaurante italiano 100% sin gluten del chef Donato De Santis, con pastas frescas y productos para llevar.', 'https://static.wixstatic.com/media/ccf002_21688bebdc0a4f8a8a497cd596fd948f~mv2.png/v1/fit/w_2500,h_1330,al_c/ccf002_21688bebdc0a4f8a8a497cd596fd948f~mv2.png', 'http://www.cucinaparadiso.com/', 'cucinaparadisosenzaglutine', '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('gout', 'Goût Gluten Free', 'Pastelería 100% libre de gluten fundada por Javier López y Fernando Rivaut, con locales en CABA, provincia de Buenos Aires y Uruguay.', 'https://pedidosya.dhmedia.io/image/pedidosya/restaurants/logo-gout-opt.jpg?width=280&height=150', 'http://www.goutglutenfree.com.ar/', 'goutglutenfree', '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('il-mandorla', 'Il Mandorla', 'Smokehouse 100% sin gluten: brisket, ribs, empanadas fritas y pizzas.', 'https://pedidosya.dhmedia.io/image/pedidosya/restaurants/live-254348.jpg?width=280&height=150', null, 'ilmandorla', '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('la-union', 'La Unión', 'Panadería y pastelería 100% gluten free fundada en 2019 por Andrea Zelkowicz, con premezcla propia y centro de producción en Colegiales.', 'https://static.wixstatic.com/media/eb57fc_0ba8c0cc03ae4ecfb28fb19aeabe14f0~mv2.jpg/v1/fill/w_500,h_500,al_c/eb57fc_0ba8c0cc03ae4ecfb28fb19aeabe14f0~mv2.jpg', 'https://www.launionglutenfree.com/', 'launionglutenfree', '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('let-it-v', 'Let It V', 'Restaurante pionero 100% vegano y libre de gluten desde 2020: sushi vegano, pokes y platos de temporada.', 'https://pedidos.masdelivery.com/panel/images/chains/167/panel.jpg?v=1', null, 'letitv', '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('rica-celi', 'Rica & Celi', 'Panadería y cocina 100% sin gluten y sin lácteos, solo para retirar o con delivery.', 'https://cdn.pedix.app/aIZq0Q2GfiQUsbATNths/categories/1783481534905.png?size=500x500&quality=80', 'https://pedix.app/rica-y-celi-gluten-free', null, '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('rojas', 'Rojas Gluten Free', 'Supermercado sin TACC con sucursales 100% exclusivas para celíacos. Envíos a todo el país y productos fríos dentro de CABA.', 'https://acdn-us.mitiendanube.com/stores/093/780/themes/amazonas/2-slide-1749568645503-7950507553-d720e5b85e711b0f13662c1067b6ca7d1749568648-480-0.webp?2140511916849590572', 'https://rojasglutenfree.com/', 'rojasglutenfree', '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('sintaxis', 'Sintaxis', 'Primer restaurante 100% libre de gluten de Argentina, fundado por Nora Herz junto a sus hijos. Restaurante, almacén y producción propia, con delivery en CABA y GBA.', 'https://acdn-us.mitiendanube.com/stores/001/159/996/themes/common/logo-321610112-1699455640-63c425717480c06d971d48f0756cf08f1699455641-480-0.webp', 'https://shop.sintaxisglutenfree.com/', 'sintaxisglutenfree', '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;
insert into public.brands (id, name, description, logo_url, website, instagram, created_at)
values ('taccoff', 'TACC OFF', 'Restaurante, panadería y pastelería 100% gluten free, con café de especialidad. Locales en Palermo Hollywood y La Plata.', 'https://static.wixstatic.com/media/a2b98a_8fd5ed20425b46689d0cb0d488d138d7~mv2.png/v1/crop/x_0,y_0,w_4426,h_2835/fill/w_543,h_258,al_c,q_85,usm_0.66_1.00_0.01,enc_avif,quality_auto/a2b98a_8fd5ed20425b46689d0cb0d488d138d7~mv2.png', 'https://www.taccoff.com.ar/', 'taccoff', '2026-11-15T19:40:51.765988+00:00')
on conflict (id) do nothing;

-- stores (30)
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('almacen-libre', 'Almacén Libre', 'FINTACC-STORE-ALMACEN-LIBRE', 'active', 'Dietética', 'Jorge Luis Borges 1842', 'Palermo', 'Lun a dom · 10:30 a 20:30 h', 0, false, '[]'::jsonb, '[]'::jsonb, null, -34.587068, -58.42787, null, '[]'::jsonb, 'almacen-libre')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('amitie', 'Amitié', 'FINTACC-STORE-AMITIE', 'active', 'Café', 'Honduras 4153', 'Palermo', 'Mié a dom · 9 a 19:30 h', 0, false, '[]'::jsonb, '[{"plato":"Sándwich de pan de chipá"},{"plato":"Alfajor sin TACC"},{"plato":"Budines"}]'::jsonb, null, -34.594016, -58.421997, null, '[]'::jsonb, 'amitie')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('botica-sefaradi', 'La Botica Sefaradí', 'FINTACC-STORE-BOTICA-SEFARADI', 'active', 'Restaurante', 'Av. Nazca y Av. Álvarez Jonte', 'Villa del Parque', '', 0, false, '[]'::jsonb, '[{"plato":"Knishes de papa"},{"plato":"Empanadas de pastrón"},{"plato":"Pizza de pepperoni"}]'::jsonb, null, null, null, null, '[]'::jsonb, 'botica-sefaradi')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('celinda-independencia', 'Celinda (Independencia)', 'FINTACC-STORE-CELINDA-INDEPENDENCIA', 'active', 'Dietética', 'Av. Independencia 1983', 'Balvanera', '', 0, false, '[]'::jsonb, '[{"plato":"Harinas y premezclas"},{"plato":"Galletitas y budines"},{"plato":"Panificados"},{"plato":"Snacks"}]'::jsonb, 'https://tienda.celinda.com.ar/', -34.618126, -58.394223, null, '[]'::jsonb, 'celinda')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('celinda-olazabal', 'Celinda (Olazábal)', 'FINTACC-STORE-CELINDA-OLAZABAL', 'active', 'Dietética', 'Av. Olazábal 5669', 'Villa Urquiza', '', 0, false, '[]'::jsonb, '[{"plato":"Harinas y premezclas"},{"plato":"Galletitas y budines"},{"plato":"Panificados"},{"plato":"Snacks"}]'::jsonb, 'https://tienda.celinda.com.ar/', -34.580357, -58.492819, null, '[]'::jsonb, 'celinda')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('celipanes-mataderos', 'Celipanes (take away Mataderos)', 'FINTACC-STORE-CELIPANES-MATADEROS', 'active', 'Panadería', 'Av. Juan B. Alberdi 5519', 'Mataderos', 'Retiro mié · 16 a 18 h, con 48 h de anticipación. Envíos a CABA mié y vie · 13 a 18 h', 0, false, '[]'::jsonb, '[{"plato":"Panes saborizados"},{"plato":"Medialunas"},{"plato":"Chipá con queso"},{"plato":"Alfajores"}]'::jsonb, 'https://celipanes.com/', -34.649186, -58.50012, null, '[]'::jsonb, 'celipanes')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('churros-el-topo', 'Churros El Topo', 'FINTACC-STORE-CHURROS-EL-TOPO', 'active', 'Panadería', 'Virrey del Pino 2617', 'Belgrano', '', 0, false, '[]'::jsonb, '[{"plato":"Churros rellenos de dulce de leche"},{"plato":"Chipá"}]'::jsonb, null, -34.567623, -58.455196, null, '[]'::jsonb, 'churros-el-topo')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('cocelia', 'Cocelia', 'FINTACC-STORE-COCELIA', 'active', 'Panadería', 'Av. Acoyte 449', 'Caballito', 'Lun a sáb · 8 a 20 h; dom · 10 a 19 h', 0, false, '[]'::jsonb, '[{"plato":"Baguettes"},{"plato":"Empanadas"},{"plato":"Sándwiches de miga"},{"plato":"Chipá"},{"plato":"Tortas"}]'::jsonb, 'http://www.cocelia.com.ar/', -34.613432, -58.437882, null, '[]'::jsonb, 'cocelia')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('cucina-paradiso-belgrano', 'Cucina Paradiso Senza Glutine (Belgrano)', 'FINTACC-STORE-CUCINA-PARADISO-BELGRANO', 'active', 'Restaurante', 'Castañeda 1873', 'Belgrano', '', 0, false, '[]'::jsonb, '[{"plato":"Raviolone Nino Bergese"},{"plato":"Tiramisú"},{"plato":"Cannoli de pistacho"}]'::jsonb, 'http://www.cucinaparadiso.com/', -34.553534, -58.436861, null, '[]'::jsonb, 'cucina-paradiso')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('cucina-paradiso-palermo', 'Cucina Paradiso Senza Glutine (Palermo)', 'FINTACC-STORE-CUCINA-PARADISO-PALERMO', 'active', 'Restaurante', 'Arévalo 1538', 'Palermo', 'Lun a dom · 9 a 24 h', 0, false, '[]'::jsonb, '[{"plato":"Raviolone Nino Bergese"},{"plato":"Tiramisú"},{"plato":"Cannoli de pistacho"}]'::jsonb, 'http://www.cucinaparadiso.com/', -34.582376, -58.442224, null, '[]'::jsonb, 'cucina-paradiso')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('gout-juncal', 'Goût Gluten Free (Juncal)', 'FINTACC-STORE-GOUT-JUNCAL', 'active', 'Panadería', 'Juncal 2124', 'Recoleta', '', 0, false, '[]'::jsonb, '[{"plato":"Lemon pie"},{"plato":"Macarons"},{"plato":"Éclairs"},{"plato":"Minicakes"}]'::jsonb, 'http://www.goutglutenfree.com.ar/', -34.592983, -58.397289, null, '[]'::jsonb, 'gout')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('gout-lacroze', 'Goût Gluten Free (Lacroze)', 'FINTACC-STORE-GOUT-LACROZE', 'active', 'Panadería', 'Av. Federico Lacroze 2117', 'Palermo', 'Lun a dom · 9 a 20 h', 0, false, '[]'::jsonb, '[{"plato":"Lemon pie"},{"plato":"Macarons"},{"plato":"Éclairs"},{"plato":"Minicakes"}]'::jsonb, 'http://www.goutglutenfree.com.ar/', -34.567291, -58.44247, null, '[]'::jsonb, 'gout')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('gout-montevideo', 'Goût Gluten Free (Montevideo)', 'FINTACC-STORE-GOUT-MONTEVIDEO', 'active', 'Panadería', 'Montevideo 1480', 'Recoleta', '', 0, false, '[]'::jsonb, '[{"plato":"Lemon pie"},{"plato":"Macarons"},{"plato":"Éclairs"},{"plato":"Minicakes"}]'::jsonb, 'http://www.goutglutenfree.com.ar/', -34.59263, -58.389358, null, '[]'::jsonb, 'gout')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('il-mandorla', 'Il Mandorla', 'FINTACC-STORE-IL-MANDORLA', 'active', 'Restaurante', 'Suipacha 749', 'San Nicolás', '', 0, false, '[]'::jsonb, '[{"plato":"Brisket"},{"plato":"Ribs"},{"plato":"Empanadas fritas"},{"plato":"Pizza de pulled pork"}]'::jsonb, 'https://www.instagram.com/ilmandorla/', -34.599606, -58.379654, null, '[]'::jsonb, 'il-mandorla')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('la-union-arevalo', 'La Unión (Arévalo)', 'FINTACC-STORE-LA-UNION-AREVALO', 'active', 'Panadería', 'Arévalo 1707', 'Palermo', 'Lun a dom · 8 a 20 h', 0, false, '[]'::jsonb, '[{"plato":"Panes"},{"plato":"Medialunas"},{"plato":"Chipá"},{"plato":"Alfajores"}]'::jsonb, 'https://www.launionglutenfree.com/', -34.580856, -58.440202, null, '[]'::jsonb, 'la-union')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('la-union-caballito', 'La Unión (Caballito)', 'FINTACC-STORE-LA-UNION-CABALLITO', 'active', 'Panadería', 'José Bonifacio 497', 'Caballito', 'Lun a dom · 9 a 20 h', 0, false, '[]'::jsonb, '[{"plato":"Panes"},{"plato":"Medialunas"},{"plato":"Chipá"},{"plato":"Alfajores"}]'::jsonb, 'https://www.launionglutenfree.com/', -34.626655, -58.433958, null, '[]'::jsonb, 'la-union')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('la-union-cabello', 'La Unión (Cabello)', 'FINTACC-STORE-LA-UNION-CABELLO', 'active', 'Panadería', 'Cabello 3426', 'Palermo', 'Lun a dom · 8 a 20 h', 0, false, '[]'::jsonb, '[{"plato":"Panes"},{"plato":"Medialunas"},{"plato":"Chipá"},{"plato":"Alfajores"}]'::jsonb, 'https://www.launionglutenfree.com/', -34.581333, -58.409024, null, '[]'::jsonb, 'la-union')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('la-union-devoto', 'La Unión (Devoto)', 'FINTACC-STORE-LA-UNION-DEVOTO', 'active', 'Panadería', 'Av. Lastra 3811', 'Villa Devoto', 'Mar a dom · 9:30 a 19 h', 0, false, '[]'::jsonb, '[{"plato":"Panes"},{"plato":"Medialunas"},{"plato":"Chipá"},{"plato":"Alfajores"}]'::jsonb, 'https://www.launionglutenfree.com/', -34.607756, -58.520879, null, '[]'::jsonb, 'la-union')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('la-union-juncal', 'La Unión (Juncal)', 'FINTACC-STORE-LA-UNION-JUNCAL', 'active', 'Panadería', 'Juncal 1322', 'Retiro', 'Mar a dom · 9 a 19 h', 0, false, '[]'::jsonb, '[{"plato":"Panes"},{"plato":"Medialunas"},{"plato":"Chipá"},{"plato":"Alfajores"}]'::jsonb, 'https://www.launionglutenfree.com/', -34.592872, -58.386158, null, '[]'::jsonb, 'la-union')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('la-union-maure', 'La Unión (Maure)', 'FINTACC-STORE-LA-UNION-MAURE', 'active', 'Panadería', 'Maure 1678', 'Palermo', 'Lun a dom · 8:30 a 20 h', 0, false, '[]'::jsonb, '[{"plato":"Panes"},{"plato":"Medialunas"},{"plato":"Chipá"},{"plato":"Alfajores"}]'::jsonb, 'https://www.launionglutenfree.com/', -34.566473, -58.435669, null, '[]'::jsonb, 'la-union')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('la-union-montaneses', 'La Unión (Montañeses)', 'FINTACC-STORE-LA-UNION-MONTANESES', 'active', 'Panadería', 'Montañeses 2507', 'Belgrano', 'Lun a dom · 8 a 20 h', 0, false, '[]'::jsonb, '[{"plato":"Panes"},{"plato":"Medialunas"},{"plato":"Chipá"},{"plato":"Cookies veganas"}]'::jsonb, 'https://www.launionglutenfree.com/', -34.553478, -58.45218, null, '[]'::jsonb, 'la-union')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('la-union-pedraza', 'La Unión (Manuela Pedraza)', 'FINTACC-STORE-LA-UNION-PEDRAZA', 'active', 'Panadería', 'Manuela Pedraza 2100', 'Núñez', '', 0, false, '[]'::jsonb, '[{"plato":"Panes"},{"plato":"Medialunas"},{"plato":"Chipá"},{"plato":"Chocotorta (vie y sáb)"}]'::jsonb, 'https://www.launionglutenfree.com/', -34.549827, -58.463323, null, '[]'::jsonb, 'la-union')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('let-it-v', 'Let It V', 'FINTACC-STORE-LET-IT-V', 'active', 'Restaurante', 'Av. Corrientes 1660 (Paseo La Plaza)', 'San Nicolás', 'Lun · 10 a 16 h; mar y mié · 10 a 23:30 h; jue a dom · 10 a 0:30 h', 0, false, '[]'::jsonb, '[{"plato":"Sushi vegano"},{"plato":"Maki furai con portobellos"},{"plato":"Pokes"}]'::jsonb, 'https://www.instagram.com/letitv/', -34.605035, -58.390141, null, '[]'::jsonb, 'let-it-v')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('rica-celi', 'Rica & Celi', 'FINTACC-STORE-RICA-CELI', 'active', 'Panadería', 'Ecuador 1173', 'Recoleta', 'Lun a sáb · 12 a 23 h; dom · 19 a 22 h', 0, false, '[]'::jsonb, '[{"plato":"Comidas 100% sin gluten y sin lácteos"},{"plato":"Pizzas"}]'::jsonb, 'https://pedix.app/rica-y-celi-gluten-free', -34.596426, -58.404688, null, '[]'::jsonb, 'rica-celi')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('rojas-caballito', 'Rojas Gluten Free (Caballito)', 'FINTACC-STORE-ROJAS-CABALLITO', 'active', 'Dietética', 'Av. Rivadavia 5741', 'Caballito', 'Lun a sáb · 9 a 20 h', 0, false, '[]'::jsonb, '[{"plato":"Almacén sin TACC"},{"plato":"Congelados y frescos"},{"plato":"Panificados"},{"plato":"Snacks y galletitas"}]'::jsonb, 'https://rojasglutenfree.com/', -34.622479, -58.446396, null, '[]'::jsonb, 'rojas')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('rojas-devoto', 'Rojas Gluten Free (Devoto)', 'FINTACC-STORE-ROJAS-DEVOTO', 'active', 'Dietética', 'Av. Lope de Vega 3473', 'Villa Devoto', 'Lun a sáb · 9 a 20 h', 0, false, '[]'::jsonb, '[{"plato":"Almacén sin TACC"},{"plato":"Congelados y frescos"},{"plato":"Panificados"},{"plato":"Snacks y galletitas"}]'::jsonb, 'https://rojasglutenfree.com/', -34.611941, -58.527814, null, '[]'::jsonb, 'rojas')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('rojas-nunez', 'Rojas Gluten Free (Núñez)', 'FINTACC-STORE-ROJAS-NUNEZ', 'active', 'Dietética', 'Crisólogo Larralde 1899', 'Núñez', 'Lun a sáb · 10 a 20 h', 0, false, '[]'::jsonb, '[{"plato":"Almacén sin TACC"},{"plato":"Congelados y frescos"},{"plato":"Panificados"},{"plato":"Snacks y galletitas"}]'::jsonb, 'https://rojasglutenfree.com/', -34.546332, -58.463173, null, '[]'::jsonb, 'rojas')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('sintaxis-palermo', 'Sintaxis (Palermo)', 'FINTACC-STORE-SINTAXIS-PALERMO', 'active', 'Restaurante', 'Nicaragua 4849', 'Palermo', 'Mar a sáb · 10 a 23:30 h; dom · 10 a 20 h', 0, false, '[]'::jsonb, '[{"plato":"Pastas"},{"plato":"Tostadas de pan de campo"},{"plato":"Cuadrado de brownie"},{"plato":"Alfajores de dulce de leche"}]'::jsonb, 'https://shop.sintaxisglutenfree.com/', -34.586287, -58.42745, null, '[]'::jsonb, 'sintaxis')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('sintaxis-urquiza', 'Sintaxis (Villa Urquiza)', 'FINTACC-STORE-SINTAXIS-URQUIZA', 'active', 'Restaurante', 'Bucarelli 2181', 'Villa Urquiza', 'Mar, mié, jue y dom · 10 a 19 h; vie y sáb · 10 a 23 h', 0, false, '[]'::jsonb, '[{"plato":"Pastas"},{"plato":"Tostadas de pan de campo"},{"plato":"Cuadrado de brownie"},{"plato":"Alfajores de dulce de leche"}]'::jsonb, 'https://shop.sintaxisglutenfree.com/', -34.577323, -58.486571, null, '[]'::jsonb, 'sintaxis')
on conflict (id) do nothing;
insert into public.stores (id, name, qr_token, status, type, address, neighborhood, hours, rating, verified, verification, menu, menu_url, latitude, longitude, image_url, images, brand_id)
values ('taccoff-palermo', 'TACC OFF', 'FINTACC-STORE-TACCOFF-PALERMO', 'active', 'Café', 'Nicaragua 5977', 'Palermo', 'Lun, mar y dom · 9 a 21 h; mié a sáb · 9 a 23:30 h', 0, false, '[]'::jsonb, '[{"plato":"Panadería y pastelería sin gluten"},{"plato":"Almuerzos y cenas"},{"plato":"Café de especialidad"}]'::jsonb, 'https://www.taccoff.com.ar/', -34.578629, -58.437246, null, '[]'::jsonb, 'taccoff')
on conflict (id) do nothing;

-- products (53)
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('81b3b550-e702-4d4b-9400-117cd1328dd6', 'Cafe Frío Black Coffe', 'TACC OFF', 'Bebidas y cafetería', 6190, '["taccoff-palermo"]'::jsonb, true, 'https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/8f6fd677-79d4-42bb-ba48-de3a7b6c20f4-1794702928145.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/8f6fd677-79d4-42bb-ba48-de3a7b6c20f4-1794702928145.webp"]'::jsonb, '2026-11-15T00:35:34.825198+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celinda-galletitas-chips-praat', 'Galletitas con chips de chocolate 150 g', 'Praat', 'Galletitas y snacks', 3500, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://cdn.newgarden.com.ar/media/catalog/product/cache/14b8c7d087bc6840a9bc9c926e4c587f/c/o/cookies-con-chips-de-chocolate-keto-celula-1.jpg', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T20:01:29.638752+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celinda-harina-arroz-yamani-dicomere', 'Harina de arroz yamaní orgánica 450 g', 'Dicomere', 'Harinas y premezclas', 2250, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/761/614/products/harina-arroz-yamani-sin-tacc-dicomere-450g-fd4da9a950e489e53917739617065985-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celinda-muesli-dec', 'Mix desayuno muesli 500 g', 'DeC', 'Almacén', 6250, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://http2.mlstatic.com/D_NQ_NP_933655-MLA118453762095_092026-O.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T20:01:29.638752+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celinda-pan-pita-nutrisa', 'Pan pita x 6 (260 g)', 'Nutrisa', 'Panificados', 9350, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://www.celinda.com.ar/imagenes_catalogo/0302-pan-pita-6-unidades-no-gluten-x-260g.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T20:01:29.638752+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celinda-premezcla-pan-pizza-nutrizio', 'Premezcla pan y pizza sin lactosa 500 g', 'Nutrizio', 'Harinas y premezclas', 4650, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://d22fxaf9t8d39k.cloudfront.net/00501fe0ed622b2f63bd7a23b1ed2d095ae87d793616ccd9f58f01fc0dbb2b2f217865.jpg', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celinda-premezcla-pan-pizza-padoan', 'Premezcla horno pan y pizza 500 g', 'Padoan', 'Harinas y premezclas', 4050, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'http://acdn-us.mitiendanube.com/stores/001/326/060/products/padoan_premezclas_pan-pizzas_500g-36f7139246433e8b9d17665165912384-640-0.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celinda-premezcla-pastas-dona-pacha', 'Premezcla para pastas 500 g', 'Doña Pacha', 'Harinas y premezclas', 4150, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://www.celinda.com.ar/imagenes_catalogo/0182-premezcla-para-elaborar-pastas-dona-pacha-x-500g.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celinda-premezcla-pizza-dona-pacha', 'Premezcla para pizzas 500 g', 'Doña Pacha', 'Harinas y premezclas', 4199, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://www.celinda.com.ar/imagenes_catalogo/0163-premezcla-para-pizzas-dona-pacha-x-500g.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celinda-premezcla-sarraceno-nutrizio', 'Premezcla de trigo sarraceno sin lactosa 1 kg', 'Nutrizio', 'Harinas y premezclas', 10500, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://www.celinda.com.ar/imagenes_catalogo/0207-premezcla-de-trigo-sarraceno-sin-lactosa-nutrizio-x-1-kg.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celinda-premezcla-universal-amadda', 'Premezcla universal 500 g', 'Amadda', 'Harinas y premezclas', 4850, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://www.celinda.com.ar/imagenes_catalogo/0157-premezcla-universal-amadda-x-500g.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celinda-premezcla-universal-dona-pacha', 'Premezcla universal 500 g', 'Doña Pacha', 'Harinas y premezclas', 4400, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://www.celinda.com.ar/imagenes_catalogo/0154-premezcla-universal-dona-pacha-x-500g.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celinda-premezcla-universal-nutrizio', 'Premezcla universal sin lactosa 1 kg', 'Nutrizio', 'Harinas y premezclas', 7300, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://d22fxaf9t8d39k.cloudfront.net/d027956ecbd7e6e145b78aa6abf9b3f799e9763baaed973b14ba61cb79738228217865.jpg', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celinda-rebozador-dona-pacha', 'Rebozador 500 g', 'Doña Pacha', 'Harinas y premezclas', 4850, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'http://acdn-us.mitiendanube.com/stores/001/326/060/products/dona-pacha-rebozador_500g-ab0ba90db9f572bd8d17544900381037-640-0.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celinda-tapitas-alfajor-natuzen', 'Tapitas para alfajores sabor chocolate 200 g', 'Natuzen', 'Dulces y pastelería', 3800, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/004/462/347/products/tapita-de-alfajor-doninas-chocolate-x-200-grs-02-0a5aff6eb52da3f6d817734113941928-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T20:01:29.638752+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celipanes-alfajor-mani-vegano-x2', 'Alfajor de maní con chocolate semiamargo vegano x 2', 'Celipanes', 'Dulces y pastelería', 9452, '["celipanes-mataderos"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/006/407/124/products/alfajor-de-mani-1-c03d131938cd9f34d717849632523443-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T19:57:06.16664+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celipanes-alfajor-oreo-x2', 'Alfajor Oreo x 2', 'Celipanes', 'Dulces y pastelería', 9452, '["celipanes-mataderos"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/006/407/124/products/alfajor-oreo-1-dc4ecdeb61c142d79917849633040232-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T19:57:06.16664+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celipanes-chipa-queso-x6', 'Chipá con queso x 6', 'Celipanes', 'Panificados', 7362, '["celipanes-mataderos"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/006/407/124/products/chipa-1-fdddacf879547812f217849614943352-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T19:57:06.16664+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celipanes-cuadrado-limon-arandanos-x2', 'Cuadrado de limón y arándanos x 2', 'Celipanes', 'Dulces y pastelería', 8723, '["celipanes-mataderos"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/006/407/124/products/cuadrado-limon-1-b6ba88a2662a680b3317849625843586-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T19:57:06.16664+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celipanes-figacitas-x6', 'Figacitas x 6', 'Celipanes', 'Panificados', 6022, '["celipanes-mataderos"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/006/407/124/products/figacitas-1-af9ec7af32c988789b17920779668897-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T19:57:06.16664+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celipanes-medialunas-x4', 'Medialunas x 4', 'Celipanes', 'Panificados', 10613, '["celipanes-mataderos"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/006/407/124/products/medialunas-2-7d7f1d504414192f4a17849630119106-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T19:57:06.16664+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celipanes-pan-hamburguesa-x2', 'Pan de hamburguesa x 2', 'Celipanes', 'Panificados', 5729, '["celipanes-mataderos"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/006/407/124/products/hamburguesa-1-4b96465787ff11d3e917849620038009-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T19:57:06.16664+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celipanes-pan-molde-integral-xl', 'Pan de molde integral XL', 'Celipanes', 'Panificados', 14772, '["celipanes-mataderos"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/006/407/124/products/pan-de-molde-integral-2-8e4446e19a488e848e17849623009573-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T19:57:06.16664+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celipanes-pan-molde-xl', 'Pan de molde XL', 'Celipanes', 'Panificados', 14464, '["celipanes-mataderos"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/006/407/124/products/pan-de-molde-2-d5d258213d5e89795217849622208291-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T19:57:06.16664+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celipanes-pan-pancho-x3', 'Pan de pancho x 3', 'Celipanes', 'Panificados', 5646, '["celipanes-mataderos"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/006/407/124/products/pancitos-integrales-1-2-63e0fcc0497010c4f517849617432401-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T19:57:06.16664+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celipanes-pancitos-integrales-x6', 'Pancitos integrales x 6 (veganos)', 'Celipanes', 'Panificados', 6070, '["celipanes-mataderos"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/006/407/124/products/pancitos-integrales-1-b522d7566dd2fb07d617849617436216-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T19:57:06.16664+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('celipanes-panes-saborizados-x6', 'Panes saborizados x 6', 'Celipanes', 'Panificados', 6887, '["celipanes-mataderos"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/006/407/124/products/saborizados-1-f43e94c933b8f8b60717849621649651-640-0.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T19:57:06.16664+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('rojas-alfajor-mega-brownie-barrigon', 'Alfajor mega brownie 100 g', 'Barrigón', 'Dulces y pastelería', 2350, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://www.golomax.com.ar/uploads/centum/articles/home/13021013_1.jpg', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('rojas-bizcochuelo-chocolate-glutal', 'Bizcochuelo de chocolate 450 g', 'Glutal', 'Dulces y pastelería', 4750, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://www.glutal.com.ar/wp-content/uploads/2025/12/Maqueta-Premezcla-para-Bizcochuelo-de-chocolate_8_11zon.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('rojas-cookies-chips-celula', 'Cookies chips 150 g', 'Celula', 'Galletitas y snacks', 10250, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/093/780/products/ydbvxdf-3a2ecb5dc026ec5c5317798223699207-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('rojas-cookies-choco-celula', 'Cookies choco 150 g', 'Celula', 'Galletitas y snacks', 10950, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://http2.mlstatic.com/D_NQ_NP_957847-MLA110047971429_042026-O.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('rojas-crackers-schar', 'Crackers 210 g', 'Schär', 'Galletitas y snacks', 12850, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/004/005/780/products/crackers-fe538065fe6cb6be3d17489913230516-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('rojas-crackers-veganas-celula', 'Crackers veganas 120 g', 'Celula', 'Galletitas y snacks', 7250, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/093/780/products/fbhfhd-d1c5e5d057a47a61ac17798185157621-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('rojas-granola-felices-las-vacas', 'Granola frutos secos 300 g', 'Felices las Vacas', 'Almacén', 9650, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://feliceslasvacas.com/wp-content/uploads/2025/10/Mockup-Frutos-secos-2026.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('rojas-oreo-95', 'Galletitas Oreo 95 g', 'Oreo', 'Galletitas y snacks', 2800, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/093/780/products/sin-titulo-2-f285e7a072a302469017481148745116-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('rojas-panquequitos-muuno', 'Panquequitos sabor chocolate 240 g', 'Muuno', 'Almacén', 15100, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://dcdn-us.mitiendanube.com/stores/005/889/269/products/6-ce3612272a88dec8cf17698142310140-480-0.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('rojas-premezcla-chipa-pureza', 'Premezcla para chipá 250 g', 'Pureza', 'Harinas y premezclas', 3250, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://d34zqip92wkcpm.cloudfront.net/web/images/productos/b/0000030000/30402.jpg', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('rojas-rosquitas-smams', 'Rosquitas 150 g', 'Smams', 'Galletitas y snacks', 2650, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/093/780/products/srgsrg-604a1df7bf0da65e6717798211358742-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('rojas-snack-asado-praat', 'Snack sabor asado criollo 55 g', 'Praat', 'Galletitas y snacks', 1300, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/005/345/377/products/tienda-nube-6-15-690b3bb662f59b518717746480387664-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('rojas-snack-barbacoa-praat', 'Snack sabor barbacoa 55 g', 'Praat', 'Galletitas y snacks', 1300, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/093/780/products/fgjgjnfg-41e6523f59eeb729da17798190342908-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('rojas-tostaditas-arroz-crackines', 'Tostaditas de arroz 120 g', 'Crackines', 'Galletitas y snacks', 2300, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/093/780/products/tostaditascrakines-30155c099c53b25dc817481445641041-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('sintaxis-alfacookie', 'Alfacookie', 'Sintaxis', 'Dulces y pastelería', 9200, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/001/159/996/products/alfacookie-ccf03561be5d97ab6816994579324188-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('sintaxis-alfajores', 'Alfajores', 'Sintaxis', 'Dulces y pastelería', 7000, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/001/159/996/products/dsc_08181-5cf58ee354adef10f615872662309916-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('sintaxis-alfajores-maicena-x6', 'Alfajores de maicena x6', 'Sintaxis', 'Dulces y pastelería', 11200, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/001/159/996/products/sin-titulo-2-1ff00f5f53b471019a17555305502696-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('sintaxis-brownie', 'Brownie', 'Sintaxis', 'Dulces y pastelería', 10500, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/001/159/996/products/dsc_07361-a5e3fa105c3da0af8d15872660153259-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('sintaxis-budin', 'Budín', 'Sintaxis', 'Dulces y pastelería', 16000, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/001/159/996/products/budin-limon-y-naranja-1-81c0c08c42a569310317099080034468-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('sintaxis-coco-ddl', 'Coco con dulce de leche', 'Sintaxis', 'Dulces y pastelería', 10500, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/001/159/996/products/sintaxis-106-2a852bc9ff0d3b87ae17099086091686-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('sintaxis-key-lime-pie', 'Key lime pie', 'Sintaxis', 'Dulces y pastelería', 14000, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/001/159/996/products/sintaxis-184-8389560a399b45bfc817555310461531-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('sintaxis-pan-blanco-molde', 'Pan blanco de molde', 'Sintaxis', 'Panificados', 16000, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/001/159/996/products/malenafradkin109-4f634c35f96f0f630217555312251784-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('sintaxis-pan-sarraceno-molde', 'Pan sarraceno de molde', 'Sintaxis', 'Panificados', 16000, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/001/159/996/products/sarrace-b1d1de8762536b6eb117099081126478-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('sintaxis-raviolones', 'Raviolones', 'Sintaxis', 'Refrigerados y congelados', 12000, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/001/159/996/products/malenafradkin237-ed34e2dbba9562b95b17555302373760-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('sintaxis-tarta', 'Tarta', 'Sintaxis', 'Dulces y pastelería', 13800, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/001/159/996/products/tarta-calabaza-bd529f6a89df42d5fa17099078875303-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;
insert into public.products (id, name, brand, category, price, store_ids, active, image_url, images, created_at)
values ('sintaxis-tostadas-sarraceno', 'Tostadas de pan sarraceno x3 (freezadas)', 'Sintaxis', 'Refrigerados y congelados', 8800, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://acdn-us.mitiendanube.com/stores/001/159/996/products/dsc_09991-674ed1c9b41ff285ac15888661879853-1024-1024.webp', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794773125364.jpg","https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794774182285-tzw0bm.jpg"]'::jsonb, '2026-11-15T18:57:28.449881+00:00')
on conflict (id) do nothing;

-- recipes (13)
insert into public.recipes (id, name, moment, minutes, servings, nutrition, ingredients, steps, product_ids, store_ids, active, image_url, images, created_at)
values ('receta-chipa', 'Chipá caseros', 'Merienda', 35, 4, '{"fats":15,"calories":290,"proteins":9,"carbohydrates":30}'::jsonb, '["250 g de premezcla para chipá","1 huevo","100 g de queso rallado (con sello sin TACC)","50 g de manteca","60 ml de leche"]'::jsonb, '["Precalentá el horno a 200 °C.","Mezclá la premezcla con el queso rallado.","Agregá la manteca blanda, el huevo y la leche, y amasá hasta integrar.","Formá bolitas y ubicalas en una placa aceitada.","Horneá 15 a 20 minutos, hasta que estén doradas."]'::jsonb, '["rojas-premezcla-chipa-pureza"]'::jsonb, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://img-global.cpcdn.com/recipes/9c9c7c0579ce0792/1200x630cq80/photo.jpg', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794774751186-5o7mb.jpeg"]'::jsonb, '2026-11-15T19:15:22.820685+00:00')
on conflict (id) do nothing;
insert into public.recipes (id, name, moment, minutes, servings, nutrition, ingredients, steps, product_ids, store_ids, active, image_url, images, created_at)
values ('receta-milanesas-pollo', 'Milanesas de pollo al horno', 'Cena', 35, 3, '{"fats":15,"calories":390,"proteins":38,"carbohydrates":24}'::jsonb, '["3 pechugas de pollo fileteadas","2 huevos","1 diente de ajo y perejil","200 g de rebozador sin TACC","Sal y aceite"]'::jsonb, '["Batí los huevos con el ajo, el perejil y la sal.","Pasá cada filete por el huevo y después por el rebozador, presionando bien.","Ubicá las milanesas en una placa aceitada.","Horneá a 200 °C 10 minutos de cada lado."]'::jsonb, '["celinda-rebozador-dona-pacha"]'::jsonb, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQN8TsiDcLmXIfAZdpE7-54vY2Jqdi78aye_KEW0otBeBFgXE8YT4ZB0mA&s=10', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794774764189-9lqwm.jpeg"]'::jsonb, '2026-11-15T19:15:22.820685+00:00')
on conflict (id) do nothing;
insert into public.recipes (id, name, moment, minutes, servings, nutrition, ingredients, steps, product_ids, store_ids, active, image_url, images, created_at)
values ('receta-pan-sarraceno-casero', 'Pan casero de trigo sarraceno', 'Desayuno', 90, 10, '{"fats":4,"calories":180,"proteins":4,"carbohydrates":32}'::jsonb, '["500 g de premezcla de trigo sarraceno","1 sobre de levadura seca (con sello sin TACC)","400 ml de agua tibia","2 cdas de aceite","1 cdita de sal","Semillas para decorar"]'::jsonb, '["Mezclá la premezcla con la levadura y la sal.","Agregá el agua y el aceite, y batí hasta lograr una masa húmeda.","Volcala en un molde aceitado y dejala leudar 40 minutos.","Decorá con semillas y horneá 40 minutos a 200 °C.","Dejalo enfriar antes de cortar."]'::jsonb, '["celinda-premezcla-sarraceno-nutrizio"]'::jsonb, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRn6Vp6O7B28wCGCzn2RB0T4gArAmQzNEGRlIVq42UbIwjQEv75Oowh5g1W&s=10', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794774774757-usj07o.jpeg"]'::jsonb, '2026-11-15T19:15:22.820685+00:00')
on conflict (id) do nothing;
insert into public.recipes (id, name, moment, minutes, servings, nutrition, ingredients, steps, product_ids, store_ids, active, image_url, images, created_at)
values ('receta-panqueques-banana', 'Panqueques de banana', 'Desayuno', 15, 2, '{"fats":9,"calories":310,"proteins":11,"carbohydrates":44}'::jsonb, '["1 banana madura","2 huevos","3 cdas de harina de arroz","1 cdita de canela"]'::jsonb, '["Pisá la banana hasta formar un puré.","Agregá los huevos, la harina y la canela, y batí hasta integrar.","Calentá una sartén antiadherente a fuego medio.","Cociná cucharadas de la mezcla 2 minutos de cada lado."]'::jsonb, '["celinda-harina-arroz-yamani-dicomere"]'::jsonb, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://assets.unileversolutions.com/recipes-v2/239667.jpg', '["https://assets.unileversolutions.com/recipes-v2/239667.jpg"]'::jsonb, '2026-11-15T19:15:22.820685+00:00')
on conflict (id) do nothing;
insert into public.recipes (id, name, moment, minutes, servings, nutrition, ingredients, steps, product_ids, store_ids, active, image_url, images, created_at)
values ('receta-picada-crackers', 'Crackers con hummus y vegetales', 'Merienda', 15, 4, '{"fats":12,"calories":260,"proteins":8,"carbohydrates":30}'::jsonb, '["1 paquete de crackers","1 lata de garbanzos","2 cdas de tahini","Jugo de 1 limón","1 diente de ajo","Zanahoria y pepino en bastones"]'::jsonb, '["Escurrí los garbanzos y reservá un poco del líquido.","Procesá los garbanzos con el tahini, el limón, el ajo y sal; agregá líquido hasta lograr una pasta cremosa.","Cortá los vegetales en bastones.","Serví el hummus con los crackers y los vegetales."]'::jsonb, '["rojas-crackers-schar","rojas-crackers-veganas-celula"]'::jsonb, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://www.lagloriavegana.com/wp-content/uploads/2020/08/IMG_9275-1280x1280.jpg', '["https://www.lagloriavegana.com/wp-content/uploads/2020/08/IMG_9275-1280x1280.jpg"]'::jsonb, '2026-11-15T19:15:22.820685+00:00')
on conflict (id) do nothing;
insert into public.recipes (id, name, moment, minutes, servings, nutrition, ingredients, steps, product_ids, store_ids, active, image_url, images, created_at)
values ('receta-pizza-casera', 'Pizza casera de muzzarella', 'Cena', 60, 4, '{"fats":18,"calories":520,"proteins":20,"carbohydrates":68}'::jsonb, '["500 g de premezcla para pizzas","1 sobre de levadura seca (con sello sin TACC)","300 ml de agua tibia","3 cdas de aceite de oliva","1 cdita de sal","200 ml de salsa de tomate (con sello sin TACC)","300 g de muzzarella (con sello sin TACC)","Orégano"]'::jsonb, '["Mezclá la premezcla con la levadura y la sal.","Agregá el agua tibia y el aceite, y uní hasta formar una masa suave.","Dejala reposar tapada 30 minutos en un lugar cálido.","Estirala en una pizzera aceitada y precociná 10 minutos a 220 °C.","Cubrí con la salsa y la muzzarella, y horneá 10 minutos más.","Terminá con orégano y serví."]'::jsonb, '["celinda-premezcla-pizza-dona-pacha","celinda-premezcla-pan-pizza-padoan"]'::jsonb, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://cdn.blog.paulinacocina.net/wp-content/uploads/2025/06/receta-de-pizza-sin-amasar-1750327835.jpg', '["https://cdn.blog.paulinacocina.net/wp-content/uploads/2025/06/receta-de-pizza-sin-amasar-1750327835.jpg"]'::jsonb, '2026-11-15T19:15:22.820685+00:00')
on conflict (id) do nothing;
insert into public.recipes (id, name, moment, minutes, servings, nutrition, ingredients, steps, product_ids, store_ids, active, image_url, images, created_at)
values ('receta-postre-oreo', 'Postre en vaso de galletitas y dulce de leche', 'Merienda', 20, 4, '{"fats":19,"calories":410,"proteins":7,"carbohydrates":52}'::jsonb, '["2 paquetes de galletitas Oreo sin TACC (95 g)","250 g de dulce de leche (con sello sin TACC)","200 ml de crema de leche","Cacao amargo"]'::jsonb, '["Batí la crema a punto chantilly.","Triturá las galletitas.","Armá capas en vasos: galletitas, dulce de leche y crema.","Repetí las capas y terminá con cacao.","Enfriá 1 hora antes de servir."]'::jsonb, '["rojas-oreo-95"]'::jsonb, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://encrypted-tbn3.gstatic.com/licensed-image?q=tbn:ANd9GcTsEPPAD62P5vErH9Sp-BZr10Mx_aLMZcxVds-NPHoKSKlcCX00XSGqwzxtviHbS7dyFyQtwiVTEsSQMQ8', '["https://encrypted-tbn3.gstatic.com/licensed-image?q=tbn:ANd9GcTsEPPAD62P5vErH9Sp-BZr10Mx_aLMZcxVds-NPHoKSKlcCX00XSGqwzxtviHbS7dyFyQtwiVTEsSQMQ8"]'::jsonb, '2026-11-15T19:15:22.820685+00:00')
on conflict (id) do nothing;
insert into public.recipes (id, name, moment, minutes, servings, nutrition, ingredients, steps, product_ids, store_ids, active, image_url, images, created_at)
values ('receta-raviolones-crema-hongos', 'Raviolones con crema de hongos', 'Almuerzo', 25, 2, '{"fats":30,"calories":560,"proteins":18,"carbohydrates":52}'::jsonb, '["1 caja de raviolones","200 g de champiñones","200 ml de crema de leche","1 diente de ajo","Queso rallado (con sello sin TACC)","Sal y pimienta"]'::jsonb, '["Saltá los champiñones fileteados con el ajo.","Agregá la crema y cociná 5 minutos a fuego bajo.","Hervi los raviolones según el envase, en una olla y un colador exclusivos o bien limpios.","Mezclá con la salsa y serví con queso rallado."]'::jsonb, '["sintaxis-raviolones"]'::jsonb, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://www.nestleprofessional.com.mx/sites/default/files/styles/np_recipe_detail/public/2023-08/479083-242911-157781-51c55683889fa48a3db3df491d6c90e2.png?itok=gHvlfnHc', '["https://www.nestleprofessional.com.mx/sites/default/files/styles/np_recipe_detail/public/2023-08/479083-242911-157781-51c55683889fa48a3db3df491d6c90e2.png?itok=gHvlfnHc"]'::jsonb, '2026-11-15T19:15:22.820685+00:00')
on conflict (id) do nothing;
insert into public.recipes (id, name, moment, minutes, servings, nutrition, ingredients, steps, product_ids, store_ids, active, image_url, images, created_at)
values ('receta-tallarines-caseros', 'Tallarines caseros con salsa de tomate', 'Almuerzo', 50, 3, '{"fats":11,"calories":480,"proteins":15,"carbohydrates":78}'::jsonb, '["500 g de premezcla para pastas","3 huevos","2 cdas de aceite","Agua (si hace falta)","400 g de tomate triturado (con sello sin TACC)","1 cebolla","Albahaca y sal"]'::jsonb, '["Mezclá la premezcla con los huevos y el aceite hasta formar una masa firme; sumá agua de a cucharadas si hace falta.","Dejala descansar 20 minutos tapada.","Estirala fina con palo de amasar y cortá tiras.","Rehogá la cebolla, agregá el tomate y cociná 15 minutos.","Hervi los tallarines 3 a 4 minutos en agua con sal.","Serví con la salsa y albahaca fresca."]'::jsonb, '["celinda-premezcla-pastas-dona-pacha"]'::jsonb, '["celinda-independencia","celinda-olazabal"]'::jsonb, true, 'https://coosol.es/wp-content/uploads/2023/05/placa-albahaca-cereza-menu-gourmet-1.jpg', '["https://coosol.es/wp-content/uploads/2023/05/placa-albahaca-cereza-menu-gourmet-1.jpg"]'::jsonb, '2026-11-15T19:15:22.820685+00:00')
on conflict (id) do nothing;
insert into public.recipes (id, name, moment, minutes, servings, nutrition, ingredients, steps, product_ids, store_ids, active, image_url, images, created_at)
values ('receta-torta-bizcochuelo', 'Torta de bizcochuelo con dulce de leche y frutillas', 'Merienda', 20, 8, '{"fats":14,"calories":350,"proteins":6,"carbohydrates":50}'::jsonb, '["1 bizcochuelo de chocolate (450 g)","400 g de dulce de leche (con sello sin TACC)","250 g de frutillas","200 ml de crema de leche"]'::jsonb, '["Cortá el bizcochuelo en dos o tres capas.","Batí la crema a punto chantilly.","Rellená cada capa con dulce de leche y frutillas en rodajas.","Cubrí con la crema y decorá con frutillas.","Enfriá 2 horas antes de servir."]'::jsonb, '["rojas-bizcochuelo-chocolate-glutal"]'::jsonb, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTCjIn2knbGhQDeV85uowvlfPTTNRwuZn9BKCVOvxGr5t4vkSeXJGfOg4Fp&s=10', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794774739156-bcrpa7.jpeg"]'::jsonb, '2026-11-15T19:15:22.820685+00:00')
on conflict (id) do nothing;
insert into public.recipes (id, name, moment, minutes, servings, nutrition, ingredients, steps, product_ids, store_ids, active, image_url, images, created_at)
values ('receta-tostadas-palta-huevo', 'Tostadas de pan sarraceno con palta y huevo', 'Desayuno', 10, 1, '{"fats":20,"calories":340,"proteins":14,"carbohydrates":28}'::jsonb, '["2 rebanadas de pan sarraceno de molde","½ palta","1 huevo","Sal y semillas"]'::jsonb, '["Tostá el pan.","Pisá la palta con sal.","Cociná el huevo a la plancha.","Armá las tostadas y sumá semillas."]'::jsonb, '["sintaxis-pan-sarraceno-molde","sintaxis-tostadas-sarraceno"]'::jsonb, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQjy8Xv1oV4em0GkkZVgLWp_cCLuYnwMph6k6byXO3RoNdrp4TSepeDM9nr&s=10', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794774726704-4sdbwh.jpeg"]'::jsonb, '2026-11-15T19:15:22.820685+00:00')
on conflict (id) do nothing;
insert into public.recipes (id, name, moment, minutes, servings, nutrition, ingredients, steps, product_ids, store_ids, active, image_url, images, created_at)
values ('receta-tostado-jamon-queso', 'Tostado de jamón y queso', 'Merienda', 10, 1, '{"fats":18,"calories":380,"proteins":20,"carbohydrates":34}'::jsonb, '["2 rebanadas de pan blanco de molde","2 fetas de jamón cocido (con sello sin TACC)","2 fetas de queso (con sello sin TACC)","Manteca"]'::jsonb, '["Untá el pan con una capa fina de manteca por fuera.","Armá el sándwich con el jamón y el queso.","Cocinalo en una sandwichera o sartén limpia hasta que el queso se derrita.","Usá una sandwichera exclusiva o bien limpia para evitar contaminación cruzada."]'::jsonb, '["sintaxis-pan-blanco-molde"]'::jsonb, '["sintaxis-palermo","sintaxis-urquiza"]'::jsonb, true, 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRF-VZTSuVJdAPLEUM9z9jsbEhErng0OxyrXkChBtewzn21iaBmjQqNBm8&s=10', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794774675582-8nw48.jpeg","https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794774684529-mc3p1f.jpg"]'::jsonb, '2026-11-15T19:15:22.820685+00:00')
on conflict (id) do nothing;
insert into public.recipes (id, name, moment, minutes, servings, nutrition, ingredients, steps, product_ids, store_ids, active, image_url, images, created_at)
values ('receta-yogur-granola', 'Bowl de yogur con granola y frutas', 'Desayuno', 5, 1, '{"fats":13,"calories":330,"proteins":12,"carbohydrates":40}'::jsonb, '["1 pote de yogur natural (con sello sin TACC)","4 cdas de granola de frutos secos","1 banana o frutillas","1 cdita de miel"]'::jsonb, '["Serví el yogur en un bowl.","Cortá la fruta en rodajas.","Sumá la granola y la fruta por encima.","Terminá con un hilo de miel."]'::jsonb, '["rojas-granola-felices-las-vacas"]'::jsonb, '["rojas-caballito","rojas-nunez","rojas-devoto"]'::jsonb, true, 'https://www.calidadpascual.com/wp-content/uploads/2022/10/db100ca2174cd1335e50bae480e19634-1296x600.jpeg', '["https://wigyzyerxbpynjqiboct.supabase.co/storage/v1/object/public/brand_assets/7defc86c-c566-4844-bcc9-3de7c6dc6efc-1794774439589-zaorig.jpeg"]'::jsonb, '2026-11-15T19:15:22.820685+00:00')
on conflict (id) do nothing;

commit;
