-- Fintacc · alta de contenido según el rol
-- Productos, locales y categorías los cargan solo las marcas (con el límite de su plan) y la administración:
-- además de que merchant_user_id sea la propia cuenta, la política de insert pide el rol, para que una cuenta
-- 'user' no pueda cargar contenido desde la API. Las recetas, igual que en el backoffice, solo la administración.
-- La política de lectura de marcas usa el mismo idioma que las demás.
-- Se puede volver a correr sin romper datos existentes.

begin;

-- Función que usan las políticas para reconocer a las marcas
create or replace function public.is_brand()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'brand')
$$;
revoke all on function public.is_brand() from public;
grant execute on function public.is_brand() to anon, authenticated;

drop policy if exists "owner or admin can create categories" on public.categories;
create policy "owner or admin can create categories" on public.categories for insert to authenticated
  with check ((merchant_user_id = (select auth.uid()) and (select public.is_brand())) or (select public.is_admin()));

drop policy if exists "owner or admin can create products" on public.products;
create policy "owner or admin can create products" on public.products for insert to authenticated
  with check ((merchant_user_id = (select auth.uid()) and (select public.is_brand())) or (select public.is_admin()));

drop policy if exists "owner or admin can create stores" on public.stores;
create policy "owner or admin can create stores" on public.stores for insert to authenticated
  with check ((merchant_user_id = (select auth.uid()) and (select public.is_brand())) or (select public.is_admin()));

drop policy if exists "owner or admin can create recipes" on public.recipes;
drop policy if exists "admin can create recipes" on public.recipes;
create policy "admin can create recipes" on public.recipes for insert to authenticated
  with check ((select public.is_admin()));

drop policy if exists "brands son publicas" on public.brands;
drop policy if exists "brands are public" on public.brands;
create policy "brands are public" on public.brands for select to anon, authenticated
  using (true);

commit;
