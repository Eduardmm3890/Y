-- Let each authenticated user read only their own outgoing follow relations.
create policy "follows_select_own"
on public.follows
for select
to authenticated
using (follower_id = (select auth.uid()));
