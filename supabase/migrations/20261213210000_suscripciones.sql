-- Fintacc · suscripción mensual de las marcas
-- Planes, suscripciones (una por marca y por alta en Mercado Pago) y cobros mensuales.
-- Las suscripciones y los cobros solo los escriben las funciones del servidor que hablan con Mercado Pago,
-- por eso desde la web únicamente se pueden leer.
-- Se puede volver a correr sin romper datos existentes.

begin;

create table if not exists public.plans (
  id text primary key,
  name text not null,
  description text,
  price integer not null check (price > 0),
  max_products integer check (max_products > 0),
  max_stores integer check (max_stores > 0),
  points boolean not null default false,
  featured boolean not null default false,
  stats boolean not null default false,
  active boolean not null default true,
  position integer not null default 0
);

create table if not exists public.subscriptions (
  id bigint generated always as identity primary key,
  brand_user_id uuid not null references public.profiles(id) on delete cascade,
  plan_id text not null references public.plans(id),
  mp_preapproval_id text unique,
  status text not null default 'pending' check (status in ('pending', 'authorized', 'paused', 'cancelled')),
  next_payment_date timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.subscription_payments (
  id bigint generated always as identity primary key,
  subscription_id bigint not null references public.subscriptions(id) on delete cascade,
  mp_payment_id text not null unique,
  amount integer not null,
  status text not null,
  paid_at timestamptz not null default now()
);

create index if not exists subscriptions_brand_recent_idx on public.subscriptions(brand_user_id, created_at desc);
create index if not exists subscription_payments_recent_idx on public.subscription_payments(subscription_id, paid_at desc);

alter table public.plans enable row level security;
alter table public.subscriptions enable row level security;
alter table public.subscription_payments enable row level security;

-- Privilegios: los planes se leen sin sesión; las suscripciones y los cobros, con sesión
revoke all on public.plans, public.subscriptions, public.subscription_payments from anon, authenticated;
grant select on public.plans to anon, authenticated;
grant select on public.subscriptions, public.subscription_payments to authenticated;

-- Planes: se muestran los activos
drop policy if exists "active plans are public" on public.plans;
create policy "active plans are public" on public.plans for select to anon, authenticated
  using (active or (select public.is_admin()));

-- Suscripciones: cada marca ve las suyas y la administración, todas
drop policy if exists "brand or admin can read subscriptions" on public.subscriptions;
create policy "brand or admin can read subscriptions" on public.subscriptions for select to authenticated
  using (brand_user_id = (select auth.uid()) or (select public.is_admin()));

-- Cobros: los de las suscripciones propias, o todos para la administración
drop policy if exists "brand or admin can read payments" on public.subscription_payments;
create policy "brand or admin can read payments" on public.subscription_payments for select to authenticated
  using (
    (select public.is_admin()) or exists (
      select 1 from public.subscriptions s
      where s.id = subscription_payments.subscription_id and s.brand_user_id = (select auth.uid())
    )
  );

commit;
