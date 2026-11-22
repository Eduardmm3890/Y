-- Public profiles are visible to authenticated users; private profiles are
-- visible to their owner and to users who follow them.
create policy "profiles_select_visible_to_authenticated"
on public.profiles
for select
to authenticated
using (
  user_id = (select auth.uid())
  or private is not true
  or exists (
    select 1
    from public.follows
    where follows.follower_id = (select auth.uid())
      and follows.follow_id = profiles.user_id
  )
);

-- The bucket is public for media delivery; authenticated clients also need
-- the media row to resolve profile image IDs to storage paths.
create policy "media_select_authenticated"
on public.media
for select
to authenticated
using (true);
