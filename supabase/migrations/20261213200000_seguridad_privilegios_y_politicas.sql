-- Fintacc · seguridad: privilegios (GRANT / REVOKE) y políticas (RLS)
-- Se puede volver a correr sin romper datos existentes.
--
-- 1. Privilegios: primero se revocan todos los privilegios de anon y authenticated
--    y después se da solo lo que la web necesita. Así un usuario no puede, por ejemplo,
--    cambiarse el rol o los puntos editando su perfil: solo puede editar las columnas permitidas.
-- 2. Políticas: se borran las políticas anteriores (las de las migraciones y las creadas desde el panel
--    de Supabase) y se crea una por cláusula (select, insert, update, delete). No se usa "for all".
-- 3. Storage: cada marca sube imágenes solo a su propia carpeta, que se llama como su id.

begin;

-- Función que usan las políticas para reconocer a la administración.
-- Es la misma de la migración de contenido; se vuelve a crear por si la base no la tiene.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'administrator')
$$;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

-- 1. Privilegios ---------------------------------------------------------------

revoke all on public.profiles, public.stores, public.merchants, public.purchases, public.reviews,
  public.coupons, public.movements, public.categories, public.products, public.recipes, public.brands
  from anon, authenticated;
revoke all on public.brand_profiles from anon, authenticated;

-- Catálogo y reviews: lectura pública
grant select on public.stores, public.reviews, public.categories, public.products, public.recipes,
  public.brands, public.brand_profiles
  to anon, authenticated;

-- Formulario de alta de comercios
grant insert on public.merchants to anon, authenticated;

-- Datos de la propia cuenta (las políticas limitan cada fila a su dueño)
grant select on public.profiles, public.purchases, public.coupons, public.movements to authenticated;
grant insert on public.reviews to authenticated;

-- Nombre y perfil público: solo estas columnas. role, points y earned no se pueden editar desde la web.
grant update (name, brand_name, brand_description, logo_url, featured_categories, featured_products, featured_stores)
  on public.profiles to authenticated;

-- Backoffice (las políticas limitan a la marca dueña o a la administración)
grant insert, update, delete on public.categories, public.products, public.recipes, public.stores to authenticated;

-- El código del cliente solo se usa dentro de las funciones de puntos
revoke all on function public.codigo_cliente(uuid) from public, anon, authenticated;

-- 2. Políticas -----------------------------------------------------------------
-- Las cargas de puntos, los canjes y la validación de cupones pasan por las funciones award_points,
-- redeem_coupon y use_coupon, así que compras, cupones y movimientos solo necesitan lectura.

-- Perfiles: cada cuenta lee y edita solo el suyo
drop policy if exists "profile owner can read" on public.profiles;
drop policy if exists "profile owner can update" on public.profiles;
drop policy if exists "brand owner can update public profile" on public.profiles;
drop policy if exists "users read own profile" on public.profiles;
drop policy if exists "users can update own profile" on public.profiles;
drop policy if exists "administrators read all profiles" on public.profiles;

create policy "profile owner can read" on public.profiles for select to authenticated
  using (id = (select auth.uid()));
create policy "profile owner can update" on public.profiles for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- Solicitudes de comercios: cualquiera puede enviar una, nadie las lee desde la web
drop policy if exists "merchant applications can be submitted" on public.merchants;
drop policy if exists "public submits merchant applications" on public.merchants;
drop policy if exists "administrators manage merchants" on public.merchants;

create policy "merchant applications can be submitted" on public.merchants for insert to anon, authenticated
  with check (status = 'pending');

-- Compras: las ve quien compró y la marca dueña del local
drop policy if exists "buyer or store merchant can read purchase" on public.purchases;
drop policy if exists "brands read own store purchases" on public.purchases;
drop policy if exists "administrators manage purchases" on public.purchases;

create policy "buyer or store merchant can read purchase" on public.purchases for select to authenticated
  using (user_id = (select auth.uid()) or exists (
    select 1 from public.stores s where s.id = purchases.store_id and s.merchant_user_id = (select auth.uid())
  ));

-- Cupones y movimientos: cada cuenta ve los suyos
drop policy if exists "users can read own coupons" on public.coupons;
drop policy if exists "users read own coupons" on public.coupons;
drop policy if exists "administrators manage coupons" on public.coupons;

create policy "users can read own coupons" on public.coupons for select to authenticated
  using (user_id = (select auth.uid()));

drop policy if exists "users can read own movements" on public.movements;
drop policy if exists "users read own movements" on public.movements;
drop policy if exists "administrators manage movements" on public.movements;

create policy "users can read own movements" on public.movements for select to authenticated
  using (user_id = (select auth.uid()));

-- Reviews: lectura pública y cada cuenta publica a su nombre
drop policy if exists "reviews are public" on public.reviews;
drop policy if exists "public reads reviews" on public.reviews;
drop policy if exists "users can publish own review" on public.reviews;
drop policy if exists "administrators manage reviews" on public.reviews;

create policy "reviews are public" on public.reviews for select to anon, authenticated
  using (true);
create policy "users can publish own review" on public.reviews for insert to authenticated
  with check (user_id = (select auth.uid()));

-- Marcas: lectura pública
drop policy if exists "brands son publicas" on public.brands;
drop policy if exists "brands are public" on public.brands;

create policy "brands are public" on public.brands for select to anon, authenticated
  using (true);

-- Categorías: lectura pública; cada marca edita las suyas y la administración, todas
drop policy if exists "categories are public" on public.categories;
drop policy if exists "Everyone can read categories" on public.categories;
drop policy if exists "Admin and Brand can manage categories" on public.categories;
drop policy if exists "owner or admin manage categories" on public.categories;
drop policy if exists "owner or admin can create categories" on public.categories;
drop policy if exists "owner or admin can edit categories" on public.categories;
drop policy if exists "owner or admin can delete categories" on public.categories;

create policy "categories are public" on public.categories for select to anon, authenticated
  using (true);
create policy "owner or admin can create categories" on public.categories for insert to authenticated
  with check (merchant_user_id = (select auth.uid()) or (select public.is_admin()));
create policy "owner or admin can edit categories" on public.categories for update to authenticated
  using (merchant_user_id = (select auth.uid()) or (select public.is_admin()))
  with check (merchant_user_id = (select auth.uid()) or (select public.is_admin()));
create policy "owner or admin can delete categories" on public.categories for delete to authenticated
  using (merchant_user_id = (select auth.uid()) or (select public.is_admin()));

-- Productos
drop policy if exists "products are public" on public.products;
drop policy if exists "Everyone can read products" on public.products;
drop policy if exists "public reads active products" on public.products;
drop policy if exists "Admin and Brand can manage products" on public.products;
drop policy if exists "administrators manage products" on public.products;
drop policy if exists "brands manage own products" on public.products;
drop policy if exists "owner or admin manage products" on public.products;
drop policy if exists "owner or admin can create products" on public.products;
drop policy if exists "owner or admin can edit products" on public.products;
drop policy if exists "owner or admin can delete products" on public.products;

create policy "products are public" on public.products for select to anon, authenticated
  using (true);
create policy "owner or admin can create products" on public.products for insert to authenticated
  with check (merchant_user_id = (select auth.uid()) or (select public.is_admin()));
create policy "owner or admin can edit products" on public.products for update to authenticated
  using (merchant_user_id = (select auth.uid()) or (select public.is_admin()))
  with check (merchant_user_id = (select auth.uid()) or (select public.is_admin()));
create policy "owner or admin can delete products" on public.products for delete to authenticated
  using (merchant_user_id = (select auth.uid()) or (select public.is_admin()));

-- Recetas
drop policy if exists "recipes are public" on public.recipes;
drop policy if exists "Everyone can read recipes" on public.recipes;
drop policy if exists "public reads active recipes" on public.recipes;
drop policy if exists "brands read public recipes" on public.recipes;
drop policy if exists "Admin and Brand can manage recipes" on public.recipes;
drop policy if exists "administrators manage recipes" on public.recipes;
drop policy if exists "owner or admin manage recipes" on public.recipes;
drop policy if exists "owner or admin can create recipes" on public.recipes;
drop policy if exists "owner or admin can edit recipes" on public.recipes;
drop policy if exists "owner or admin can delete recipes" on public.recipes;

create policy "recipes are public" on public.recipes for select to anon, authenticated
  using (true);
create policy "owner or admin can create recipes" on public.recipes for insert to authenticated
  with check (merchant_user_id = (select auth.uid()) or (select public.is_admin()));
create policy "owner or admin can edit recipes" on public.recipes for update to authenticated
  using (merchant_user_id = (select auth.uid()) or (select public.is_admin()))
  with check (merchant_user_id = (select auth.uid()) or (select public.is_admin()));
create policy "owner or admin can delete recipes" on public.recipes for delete to authenticated
  using (merchant_user_id = (select auth.uid()) or (select public.is_admin()));

-- Locales: se ven los activos; la marca dueña y la administración ven y editan los suyos
drop policy if exists "active stores are public" on public.stores;
drop policy if exists "stores read public" on public.stores;
drop policy if exists "public reads active stores" on public.stores;
drop policy if exists "stores read admin brand" on public.stores;
drop policy if exists "brands can update own stores" on public.stores;
drop policy if exists "brands manage own stores" on public.stores;
drop policy if exists "Admin and Brand can manage stores" on public.stores;
drop policy if exists "administrators manage stores" on public.stores;
drop policy if exists "owner or admin manage stores" on public.stores;
drop policy if exists "owner or admin can view stores" on public.stores;
drop policy if exists "owner or admin can create stores" on public.stores;
drop policy if exists "owner or admin can edit stores" on public.stores;
drop policy if exists "owner or admin can delete stores" on public.stores;

create policy "active stores are public" on public.stores for select to anon, authenticated
  using (status = 'active');
create policy "owner or admin can view stores" on public.stores for select to authenticated
  using (merchant_user_id = (select auth.uid()) or (select public.is_admin()));
create policy "owner or admin can create stores" on public.stores for insert to authenticated
  with check (merchant_user_id = (select auth.uid()) or (select public.is_admin()));
create policy "owner or admin can edit stores" on public.stores for update to authenticated
  using (merchant_user_id = (select auth.uid()) or (select public.is_admin()))
  with check (merchant_user_id = (select auth.uid()) or (select public.is_admin()));
create policy "owner or admin can delete stores" on public.stores for delete to authenticated
  using (merchant_user_id = (select auth.uid()) or (select public.is_admin()));

-- 3. Storage -------------------------------------------------------------------
-- Las imágenes se suben como "<id de la cuenta>/<nombre>". storage.foldername() devuelve las carpetas
-- del nombre del archivo; la primera tiene que ser el id de quien sube. Solo suben marcas y administración.

drop policy if exists "Public Access" on storage.objects;
drop policy if exists "Auth Insert" on storage.objects;
drop policy if exists "brand assets are public" on storage.objects;
drop policy if exists "accounts can upload brand assets" on storage.objects;
drop policy if exists "brands can upload to own folder" on storage.objects;

create policy "brand assets are public" on storage.objects for select to anon, authenticated
  using (bucket_id = 'brand_assets');
create policy "brands can upload to own folder" on storage.objects for insert to authenticated
  with check (
    bucket_id = 'brand_assets'
    and (select auth.uid())::text = (storage.foldername(name))[1]
    and exists (
      select 1 from public.profiles where id = (select auth.uid()) and role in ('brand', 'administrator')
    )
  );

commit;
