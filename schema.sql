-- Pega todo esto en Supabase > SQL Editor > Run
create table app_owner(user_id uuid primary key references auth.users(id) on delete cascade);
create table state(id int primary key check (id=1), data jsonb not null);
create table profile(user_id uuid primary key references auth.users(id) on delete cascade,
  name text not null check (char_length(name)<=20), emoji text not null check (char_length(emoji)<=16));
create table requests(user_id uuid primary key references auth.users(id) on delete cascade, list jsonb not null default '[]');
alter table app_owner enable row level security;
alter table state enable row level security;
alter table profile enable row level security;
alter table requests enable row level security;
-- Todos los usuarios con sesion pueden leer
create policy leer on app_owner for select to authenticated using (true);
create policy leer on state for select to authenticated using (true);
create policy leer on profile for select to authenticated using (true);
create policy leer on requests for select to authenticated using (true);
-- Solo el propietario escribe puntos y recompensas (tabla state)
create policy duenio on state for all to authenticated
  using (exists (select 1 from app_owner o where o.user_id = auth.uid()))
  with check (exists (select 1 from app_owner o where o.user_id = auth.uid()));
-- Cada quien solo escribe su propio perfil y sus propias solicitudes
create policy propio on profile for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy propio on requests for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
-- app_owner no tiene politica de escritura: solo se llena desde el SQL Editor (paso 6)
