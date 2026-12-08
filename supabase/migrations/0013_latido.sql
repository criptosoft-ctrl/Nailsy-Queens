-- 0013 Latido: una escritura pequeña varias veces al día para que Supabase (plan gratuito)
-- vea actividad real en la base de datos y no pause el proyecto.
create table if not exists public.latido (
  id int primary key default 1 check (id = 1),
  ultimo timestamptz not null default now(),
  veces bigint not null default 0
);
alter table public.latido enable row level security;
insert into public.latido (id) values (1) on conflict do nothing;

create or replace function public.latido() returns timestamptz
language sql volatile security definer set search_path = public as $$
  update latido set ultimo = now(), veces = veces + 1 where id = 1 returning ultimo;
$$;
revoke execute on function public.latido() from public;
grant execute on function public.latido() to anon, authenticated;
