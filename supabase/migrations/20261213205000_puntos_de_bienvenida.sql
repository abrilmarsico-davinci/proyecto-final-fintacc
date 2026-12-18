-- Fintacc · 200 puntos de bienvenida
-- Cada cuenta nueva empieza con 200 puntos para animarla a comprar en las marcas aliadas
-- y conseguir sus primeros descuentos. Las cuentas que ya existen no cambian.
-- Se puede volver a correr sin romper datos existentes.

begin;

alter table public.profiles alter column points set default 200;
alter table public.profiles alter column earned set default 200;

-- Crea automáticamente el perfil y los puntos de bienvenida al registrarse.
create or replace function public.create_fintacc_profile()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  display_name text;
begin
  display_name := coalesce(nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''), split_part(new.email, '@', 1));
  insert into public.profiles(id, name, points, earned) values (new.id, display_name, 200, 200);
  insert into public.movements(user_id, detail, points) values (new.id, 'Bono de bienvenida', 200);
  return new;
end;
$$;

commit;
