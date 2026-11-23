-- Profile identity and avatars remain visible to authenticated users. Privacy
-- controls access to posts, likes, and relationship lists.
drop policy if exists "profiles_select_visible_to_authenticated"
on public.profiles;

create policy "profiles_select_visible_to_authenticated"
on public.profiles
for select to authenticated
using (true);

create or replace function public.can_view_profile_content(target_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $function$
  select exists (
    select 1
    from public.profiles p
    where p.user_id = target_user_id
      and (
        p.user_id = (select auth.uid())
        or p.private is not true
        or exists (
          select 1
          from public.follows f
          where f.follower_id = (select auth.uid())
            and f.follow_id = target_user_id
        )
      )
  );
$function$;

revoke all on function public.can_view_profile_content(uuid) from public;
grant execute on function public.can_view_profile_content(uuid) to authenticated;

drop policy if exists "posts_select_authenticated" on public.posts;
create policy "posts_select_authenticated"
on public.posts
for select to authenticated
using (public.can_view_profile_content(user_id));

drop policy if exists "likes_select_authenticated" on public.likes;
create policy "likes_select_authenticated"
on public.likes
for select to authenticated
using (
  user_id = (select auth.uid())
  or (
    public.can_view_profile_content(user_id)
    and exists (
      select 1
      from public.posts p
      where p.post_id = likes.post_id
        and public.can_view_profile_content(p.user_id)
    )
  )
);

drop policy if exists "follows_select_authenticated" on public.follows;
create policy "follows_select_authenticated"
on public.follows
for select to authenticated
using (
  public.can_view_profile_content(follower_id)
  and public.can_view_profile_content(follow_id)
);
