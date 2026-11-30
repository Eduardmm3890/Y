-- Perfil privado con solicitudes de seguimiento (#52).
-- Si un perfil es privado, seguirlo crea una solicitud que el dueño acepta o rechaza.

create table public.follow_requests (
  requester_id uuid not null references public.users (user_id) on delete cascade,
  target_id uuid not null references public.users (user_id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (requester_id, target_id),
  constraint follow_requests_not_self check (requester_id <> target_id)
);

create index follow_requests_target_id_idx on public.follow_requests (target_id);

alter table public.follow_requests enable row level security;

-- Cada uno ve las solicitudes que envió y las que recibió.
create policy follow_requests_select_own on public.follow_requests
for select to authenticated
using (requester_id = (select auth.uid()) or target_id = (select auth.uid()));

-- Solo se puede pedir seguir, a nombre propio, a un perfil privado que todavía no sigues.
create policy follow_requests_insert_own on public.follow_requests
for insert to authenticated
with check (
  requester_id = (select auth.uid())
  and exists (select 1 from public.profiles p where p.user_id = target_id and p.private)
  and not exists (select 1 from public.follows f where f.follower_id = requester_id and f.follow_id = target_id)
);

-- Quien la envió la puede cancelar; quien la recibió, aceptarla o rechazarla (se borra).
create policy follow_requests_delete_own on public.follow_requests
for delete to authenticated
using (requester_id = (select auth.uid()) or target_id = (select auth.uid()));

-- Seguir directo solo a perfiles públicos (antes se podía seguir a cualquiera).
drop policy if exists follows_insert_own on public.follows;
create policy follows_insert_own on public.follows
for insert to authenticated
with check (
  follower_id = (select auth.uid())
  and follow_id <> (select auth.uid())
  and not exists (select 1 from public.profiles p where p.user_id = follow_id and p.private)
);

-- El dueño de un perfil privado acepta una solicitud: crea el follow de quien la pidió.
create policy follows_insert_accepted_request on public.follows
for insert to authenticated
with check (
  follow_id = (select auth.uid())
  and exists (
    select 1 from public.follow_requests r
    where r.requester_id = follows.follower_id and r.target_id = (select auth.uid())
  )
);
