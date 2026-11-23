-- Users can see likes and follow relationships for social lists and counts.
create policy "likes_select_authenticated"
on public.likes
for select
to authenticated
using (true);

create policy "likes_insert_own"
on public.likes
for insert
to authenticated
with check (user_id = (select auth.uid()));

create policy "likes_delete_own"
on public.likes
for delete
to authenticated
using (user_id = (select auth.uid()));

create policy "follows_select_authenticated"
on public.follows
for select
to authenticated
using (true);

create policy "follows_insert_own"
on public.follows
for insert
to authenticated
with check (
  follower_id = (select auth.uid())
  and follow_id <> (select auth.uid())
);

create policy "follows_delete_own"
on public.follows
for delete
to authenticated
using (follower_id = (select auth.uid()));

-- User names are needed when rendering followers, followed users, and likers.
create policy "users_select_authenticated"
on public.users
for select
to authenticated
using (true);
