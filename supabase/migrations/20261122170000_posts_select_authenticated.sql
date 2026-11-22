-- Authenticated users can read posts for feeds and user profiles.
create policy "posts_select_authenticated"
on public.posts
for select
to authenticated
using (true);
