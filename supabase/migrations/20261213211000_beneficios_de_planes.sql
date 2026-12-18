-- Fintacc · beneficios de cada plan
-- Lo que habilita cada plan se controla en la base, no solo en la pantalla:
-- límite de productos y locales, carga de puntos y validación de cupones, y marcas destacadas.
-- La administración no tiene límites. Se puede volver a correr sin romper datos existentes.

begin;

-- Plan vigente de una marca: el de su suscripción autorizada más reciente (o una fila vacía si no tiene)
create or replace function public.plan_activo(p_brand uuid)
returns public.plans
language sql
stable
security definer
set search_path = public
as $$
  select p.*
  from public.subscriptions s
  join public.plans p on p.id = s.plan_id
  where s.brand_user_id = p_brand and s.status = 'authorized'
  order by s.updated_at desc
  limit 1
$$;
revoke all on function public.plan_activo(uuid) from public, anon, authenticated;

-- Límite de productos y locales según el plan de la marca que los carga
create or replace function public.check_plan_limit()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_role text;
  v_plan public.plans;
  v_total integer;
  v_limit integer;
  v_nombre text;
begin
  select role into v_role from public.profiles where id = v_uid;
  if v_role is distinct from 'brand' then return new; end if;

  v_plan := public.plan_activo(v_uid);
  if v_plan.id is null then
    raise exception 'Necesitás un plan activo para cargar productos y locales. Elegilo en Mi plan.';
  end if;

  if tg_table_name = 'products' then
    v_limit := v_plan.max_products;
    v_nombre := 'productos';
    select count(*) into v_total from public.products where merchant_user_id = v_uid;
  else
    v_limit := v_plan.max_stores;
    v_nombre := 'locales';
    select count(*) into v_total from public.stores where merchant_user_id = v_uid;
  end if;

  if v_limit is not null and v_total >= v_limit then
    raise exception 'Tu plan % permite hasta % %. Pasate a un plan superior desde Mi plan para cargar más.',
      v_plan.name, v_limit, v_nombre;
  end if;
  return new;
end;
$$;
revoke all on function public.check_plan_limit() from public, anon, authenticated;

drop trigger if exists check_plan_limit_products on public.products;
create trigger check_plan_limit_products
before insert on public.products
for each row execute function public.check_plan_limit();

drop trigger if exists check_plan_limit_stores on public.stores;
create trigger check_plan_limit_stores
before insert on public.stores
for each row execute function public.check_plan_limit();

-- Puntos y cupones: solo para las marcas con un plan que los incluya.
-- Son las mismas funciones de la migración de puntos, con el control del plan agregado.

-- Carga de una compra (marca dueña del local o administrador)
create or replace function public.award_points(p_customer text, p_store_id text, p_amount integer, p_receipt text default null)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_role text;
  v_store public.stores%rowtype;
  v_customer uuid;
  v_name text;
  v_points integer;
  v_matches integer;
  v_receipt text := nullif(trim(coalesce(p_receipt, '')), '');
begin
  if v_uid is null then raise exception 'Iniciá sesión para continuar'; end if;
  select role into v_role from public.profiles where id = v_uid;

  select * into v_store from public.stores where id = p_store_id;
  if not found then raise exception 'El local no existe'; end if;
  if not (v_role = 'administrator' or (v_role = 'brand' and v_store.merchant_user_id = v_uid)) then
    raise exception 'Solo la marca dueña del local puede cargar puntos';
  end if;
  if v_role = 'brand' and not coalesce((public.plan_activo(v_uid)).points, false) then
    raise exception 'Tu plan no incluye puntos y cupones. Pasate al plan Intermedio o Full desde Mi plan.';
  end if;

  if p_amount is null or p_amount < 1000 then raise exception 'La compra debe ser de al menos $1.000'; end if;
  if p_amount > 1000000 then raise exception 'El monto máximo por compra es $1.000.000'; end if;

  if position('@' in coalesce(p_customer, '')) > 0 then
    select u.id into v_customer from auth.users u where lower(u.email) = lower(trim(p_customer));
  else
    select count(*) into v_matches from public.profiles where public.codigo_cliente(id) = upper(trim(p_customer));
    if v_matches > 1 then raise exception 'El código coincide con más de una cuenta; usá el email del cliente'; end if;
    select id into v_customer from public.profiles where public.codigo_cliente(id) = upper(trim(p_customer));
  end if;
  if v_customer is null then raise exception 'No encontramos un cliente con ese código o email'; end if;
  if v_customer = v_uid then raise exception 'No podés cargarte puntos a vos mismo'; end if;

  select name into v_name from public.profiles where id = v_customer;
  v_points := floor(p_amount / 1000.0)::integer;

  insert into public.purchases (user_id, store_id, amount, points, status, reviewed_at, receipt)
  values (v_customer, p_store_id, p_amount, v_points, 'confirmed', now(), v_receipt);

  update public.profiles set points = points + v_points, earned = earned + v_points where id = v_customer;
  insert into public.movements (user_id, detail, points) values (v_customer, 'Compra en ' || v_store.name, v_points);

  return jsonb_build_object('cliente', v_name, 'puntos', v_points, 'local', v_store.name);
exception
  when unique_violation then raise exception 'Ese número de ticket ya se cargó en este local';
end;
$$;

-- Validación de un cupón
create or replace function public.use_coupon(p_code text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_role text;
  v_coupon public.coupons%rowtype;
  v_name text;
begin
  if v_uid is null then raise exception 'Iniciá sesión para continuar'; end if;
  select role into v_role from public.profiles where id = v_uid;
  if v_role not in ('brand', 'administrator') then raise exception 'Solo una marca puede validar cupones'; end if;
  if v_role = 'brand' and not coalesce((public.plan_activo(v_uid)).points, false) then
    raise exception 'Tu plan no incluye puntos y cupones. Pasate al plan Intermedio o Full desde Mi plan.';
  end if;

  update public.coupons
  set status = 'used', used_by = v_uid, used_at = now()
  where code = upper(trim(p_code)) and status = 'active'
  returning * into v_coupon;
  if not found then raise exception 'El cupón no existe o ya fue utilizado'; end if;
  if v_coupon.user_id = v_uid then raise exception 'No podés validar tu propio cupón'; end if;

  select name into v_name from public.profiles where id = v_coupon.user_id;
  return jsonb_build_object('cliente', v_name, 'codigo', v_coupon.code, 'descuento', v_coupon.discount, 'puntos', v_coupon.points);
end;
$$;

revoke all on function public.award_points(text, text, integer, text) from public, anon;
revoke all on function public.use_coupon(text) from public, anon;
grant execute on function public.award_points(text, text, integer, text) to authenticated;
grant execute on function public.use_coupon(text) to authenticated;

-- La administración puede dar un plan sin cobro (convenios, pruebas o demos) o quitarlo
create or replace function public.assign_plan(p_brand uuid, p_plan text)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin() then raise exception 'Solo la administración puede asignar planes'; end if;
  if not exists (select 1 from public.profiles where id = p_brand and role = 'brand') then
    raise exception 'La cuenta elegida no es una marca';
  end if;
  if exists (
    select 1 from public.subscriptions
    where brand_user_id = p_brand and status in ('authorized', 'paused') and mp_preapproval_id is not null
  ) then
    raise exception 'Esta marca paga su plan con Mercado Pago. Para cambiarlo, tiene que hacerlo desde Mi plan';
  end if;

  update public.subscriptions set status = 'cancelled', updated_at = now()
  where brand_user_id = p_brand and status in ('authorized', 'paused', 'pending');

  if p_plan is not null then
    if not exists (select 1 from public.plans where id = p_plan) then raise exception 'El plan no existe'; end if;
    insert into public.subscriptions (brand_user_id, plan_id, status) values (p_brand, p_plan, 'authorized');
  end if;
end;
$$;
revoke all on function public.assign_plan(uuid, text) from public, anon;
grant execute on function public.assign_plan(uuid, text) to authenticated;

-- Marcas destacadas en el inicio de los usuarios (plan Full)
create or replace view public.featured_brands as
select bp.id, bp.name, bp.brand_name, bp.brand_description, bp.logo_url
from public.brand_profiles bp
where exists (
  select 1
  from public.subscriptions s
  join public.plans p on p.id = s.plan_id
  where s.brand_user_id = bp.id and s.status = 'authorized' and p.featured
);

revoke all on public.featured_brands from anon, authenticated;
grant select on public.featured_brands to anon, authenticated;

commit;
