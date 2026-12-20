-- Fintacc · categorías fijas
-- Las categorías son una lista para todo el catálogo que administra Fintacc. Las marcas eligen las de cada
-- producto desde el backoffice, pero solo la administración crea, edita o borra categorías.
-- Los productos cargados pasan de las categorías anteriores a las nuevas.
-- Se puede volver a correr sin romper datos existentes.

begin;

-- Lista fija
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

-- Solo la primera vez, mientras existen las categorías anteriores:
-- productos del catálogo inicial que cambian de grupo
update public.products set category = 'Dulces y pastelería'
where id in ('celinda-tapitas-alfajor-natuzen', 'celipanes-alfajor-mani-vegano-x2', 'celipanes-alfajor-oreo-x2', 'celipanes-cuadrado-limon-arandanos-x2', 'rojas-alfajor-mega-brownie-barrigon', 'rojas-bizcochuelo-chocolate-glutal', 'sintaxis-alfacookie', 'sintaxis-alfajores', 'sintaxis-alfajores-maicena-x6', 'sintaxis-brownie', 'sintaxis-budin', 'sintaxis-coco-ddl', 'sintaxis-key-lime-pie', 'sintaxis-tarta')
  and exists (select 1 from public.categories where name in ('Snacks', 'Refrigerados', 'Cafetería'));
update public.products set category = 'Almacén'
where id in ('celinda-muesli-dec', 'rojas-granola-felices-las-vacas', 'rojas-panquequitos-muuno')
  and exists (select 1 from public.categories where name in ('Snacks', 'Refrigerados', 'Cafetería'));
update public.products set category = 'Refrigerados y congelados'
where id in ('sintaxis-raviolones', 'sintaxis-tostadas-sarraceno')
  and exists (select 1 from public.categories where name in ('Snacks', 'Refrigerados', 'Cafetería'));

-- El resto pasa por equivalencia (también los productos con varias categorías separadas por coma)
update public.products p
set category = (
  select string_agg(distinct
    case trim(c)
      when 'Snacks' then 'Galletitas y snacks'
      when 'Almacén' then 'Harinas y premezclas'
      when 'Refrigerados' then 'Refrigerados y congelados'
      when 'Cafetería' then 'Bebidas y cafetería'
      when 'Bebidas' then 'Bebidas y cafetería'
      else trim(c)
    end, ', ')
  from unnest(string_to_array(p.category, ',')) as c
)
where p.category is not null
  and exists (select 1 from public.categories where name in ('Snacks', 'Refrigerados', 'Cafetería'))
  and p.id not in ('celinda-tapitas-alfajor-natuzen', 'celipanes-alfajor-mani-vegano-x2', 'celipanes-alfajor-oreo-x2', 'celipanes-cuadrado-limon-arandanos-x2', 'rojas-alfajor-mega-brownie-barrigon', 'rojas-bizcochuelo-chocolate-glutal', 'sintaxis-alfacookie', 'sintaxis-alfajores', 'sintaxis-alfajores-maicena-x6', 'sintaxis-brownie', 'sintaxis-budin', 'sintaxis-coco-ddl', 'sintaxis-key-lime-pie', 'sintaxis-tarta', 'celinda-muesli-dec', 'rojas-granola-felices-las-vacas', 'rojas-panquequitos-muuno', 'sintaxis-raviolones', 'sintaxis-tostadas-sarraceno');

-- Las categorías que no son de la lista ya no se ofrecen
delete from public.categories
where name not in ('Panificados', 'Dulces y pastelería', 'Galletitas y snacks', 'Harinas y premezclas', 'Almacén', 'Refrigerados y congelados', 'Bebidas y cafetería');

-- Solo la administración las crea, edita o borra
drop policy if exists "owner or admin can create categories" on public.categories;
drop policy if exists "owner or admin can edit categories" on public.categories;
drop policy if exists "owner or admin can delete categories" on public.categories;
drop policy if exists "admin can create categories" on public.categories;
drop policy if exists "admin can edit categories" on public.categories;
drop policy if exists "admin can delete categories" on public.categories;

grant insert, update, delete on public.categories to authenticated;
create policy "admin can create categories" on public.categories for insert to authenticated
  with check ((select public.is_admin()));
create policy "admin can edit categories" on public.categories for update to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));
create policy "admin can delete categories" on public.categories for delete to authenticated
  using ((select public.is_admin()));

commit;
