-- Allow authenticated users to upload media only into their own posts folder.
create policy "post_media_upload_own_posts"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'media'
  and (storage.foldername(name))[1] = 'posts'
  and exists (
    select 1
    from public.posts
    where posts.post_id::text = (storage.foldername(name))[2]
      and posts.user_id = (select auth.uid())
  )
);

-- A file relation can only be added to a post owned by the current user.
create policy "files_insert_own_posts"
on public.files
for insert
to authenticated
with check (
  exists (
    select 1
    from public.posts
    where posts.post_id = files.post_id
      and posts.user_id = (select auth.uid())
  )
);

-- Allow the feed and profiles to read file relations.
create policy "files_select_authenticated"
on public.files
for select
to authenticated
using (true);
