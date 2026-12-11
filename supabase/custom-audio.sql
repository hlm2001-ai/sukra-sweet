-- Run only in the dedicated Sukkara Supabase project after review.
-- Create the admin user via Authentication > Users (disable public signups).
-- Then set their app metadata, using the real UUID rather than a placeholder:
-- update auth.users set raw_app_meta_data = coalesce(raw_app_meta_data,'{}'::jsonb) || '{"sukra_audio_admin":true}'::jsonb where id = '<ADMIN_UUID>'::uuid;
-- The admin must sign in again after this change.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('sukra-audio','sukra-audio',true,10485760,array['audio/mpeg'])
on conflict (id) do nothing;

-- Public bucket downloads are accessible to anyone who knows the object URL.
-- Listing and new uploads are limited to authenticated, explicitly designated admins.
create policy "sukra audio admin insert" on storage.objects
for insert to authenticated
with check (
  bucket_id = 'sukra-audio'
  and (auth.jwt() -> 'app_metadata' ->> 'sukra_audio_admin') = 'true'
  and name ~ '^(library|gift)/[0-9a-f-]{36}(-[A-Za-z0-9_-]{1,180})?[.]mp3$'
);

create policy "sukra audio admin select" on storage.objects
for select to authenticated
using (
  bucket_id = 'sukra-audio'
  and (auth.jwt() -> 'app_metadata' ->> 'sukra_audio_admin') = 'true'
);
-- No update or delete policy: existing recipient links must keep working.
