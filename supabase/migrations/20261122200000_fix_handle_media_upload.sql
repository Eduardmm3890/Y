-- Keep the storage trigger aligned with the current public.media columns.
create or replace function public.handle_media_upload()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
  insert into public.media (media_id, path, bucket, file_name, byte_size)
  values (
    new.id,
    new.name,
    new.bucket_id,
    regexp_replace(new.name, '^.*/', ''),
    coalesce(nullif(new.metadata ->> 'size', '')::bigint, 0)
  )
  on conflict (media_id)
  do update set
    path = excluded.path,
    bucket = excluded.bucket,
    file_name = excluded.file_name,
    byte_size = excluded.byte_size;

  return new;
end;
$function$;
