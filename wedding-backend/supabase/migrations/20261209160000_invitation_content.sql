begin;

-- Only explicitly published invitation content is readable without an admin session.
create function public.get_wedding_website()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'date', to_char(wedding.event_at at time zone wedding.timezone, 'YYYY-MM-DD'),
    'eventAt', wedding.event_at,
    'timezone', wedding.timezone,
    'rsvpEnabled', coalesce(settings.rsvp_enabled, false),
    'rsvpDeadline', settings.rsvp_deadline_at,
    'content', coalesce((
      select jsonb_object_agg(content.section_key || ':' || content.locale, content.content)
      from public.wedding_content as content
      where content.wedding_id = wedding.id and content.section_key in ('site_settings', 'site_text', 'site_media')
    ), '{}'::jsonb)
  )
  from public.weddings as wedding
  left join public.couple_settings as settings on settings.wedding_id = wedding.id
  order by wedding.created_at, wedding.id
  limit 1;
$$;

create function public.save_wedding_website(
  p_wedding_id uuid, p_settings jsonb, p_english jsonb, p_arabic jsonb
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  wedding record;
  event_date date := (p_settings #>> '{weddingDate,date}')::date;
  deadline date := nullif(p_settings #>> '{rsvp,deadline}', '')::date;
begin
  select event_at, timezone into wedding from public.weddings where id = p_wedding_id for update;
  if not found then raise exception 'Wedding not found.'; end if;

  update public.weddings
  set event_at = (event_date + (wedding.event_at at time zone wedding.timezone)::time)
                 at time zone wedding.timezone,
      updated_at = now()
  where id = p_wedding_id;

  insert into public.couple_settings (wedding_id, rsvp_enabled, rsvp_deadline_at)
  values (
    p_wedding_id, coalesce((p_settings #>> '{rsvp,enabled}')::boolean, false),
    (deadline + time '23:59:59') at time zone wedding.timezone
  )
  on conflict (wedding_id) do update
  set rsvp_enabled = excluded.rsvp_enabled, rsvp_deadline_at = excluded.rsvp_deadline_at,
      updated_at = now();

  insert into public.wedding_content (wedding_id, locale, section_key, content)
  values (p_wedding_id, 'en', 'site_settings', p_settings),
         (p_wedding_id, 'en', 'site_text', p_english),
         (p_wedding_id, 'ar', 'site_text', p_arabic)
  on conflict (wedding_id, locale, section_key) do update
  set content = excluded.content, updated_at = now();
end;
$$;

create function public.save_wedding_media(p_wedding_id uuid, p_patch jsonb)
returns void
language sql
security invoker
set search_path = ''
as $$
  insert into public.wedding_content as content (wedding_id, locale, section_key, content)
  values (p_wedding_id, 'en', 'site_media', p_patch)
  on conflict (wedding_id, locale, section_key) do update
    set content = content.content || excluded.content, updated_at = now();
$$;

revoke execute on function public.get_wedding_website() from public;
grant execute on function public.get_wedding_website() to anon, authenticated;
revoke execute on function public.save_wedding_website(uuid, jsonb, jsonb, jsonb) from public, anon;
revoke execute on function public.save_wedding_media(uuid, jsonb) from public, anon;
grant execute on function public.save_wedding_website(uuid, jsonb, jsonb, jsonb) to authenticated;
grant execute on function public.save_wedding_media(uuid, jsonb) to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('wedding-site-media', 'wedding-site-media', true, 20000000,
  array['image/png', 'image/jpeg', 'image/webp', 'image/gif', 'audio/mpeg',
        'audio/mp4', 'audio/wav', 'audio/x-wav', 'audio/ogg', 'audio/aac', 'audio/x-m4a'])
on conflict (id) do nothing;

create policy wedding_site_media_admin_upload on storage.objects
for insert to authenticated with check (
  bucket_id = 'wedding-site-media'
  and exists (select 1 from public.admin_users where user_id = (select auth.uid()))
);

commit;
