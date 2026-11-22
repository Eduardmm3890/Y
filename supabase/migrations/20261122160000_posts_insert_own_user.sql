-- Allow authenticated users to create posts only for their own auth account.
create policy "posts_insert_own_user"
on public.posts
for insert
to authenticated
with check (user_id = (select auth.uid()));
