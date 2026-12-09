begin;

-- Keep editable invitation slugs in the admin UI and use a random token for guest access.
alter table public.invitation_groups
  add column public_token uuid not null default gen_random_uuid() unique;

insert into public.couple_settings (wedding_id, rsvp_enabled, rsvp_deadline_at)
select id, true, '2027-07-01 23:59:59 Asia/Beirut'::timestamptz
from public.weddings
on conflict (wedding_id) do nothing;

create function public.get_public_invitation(p_token uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'name', invitation.display_name,
    'enabled', coalesce(settings.rsvp_enabled, false),
    'deadline', settings.rsvp_deadline_at,
    'timezone', wedding.timezone,
    'canRespond', coalesce(settings.rsvp_enabled, false)
      and (settings.rsvp_deadline_at is null or settings.rsvp_deadline_at >= now()),
    'members', coalesce((
      select jsonb_agg(jsonb_build_object('id', guest.id, 'name', guest.full_name)
        order by member.sort_order, guest.id)
      from public.invitation_group_members as member
      join public.guests as guest on guest.id = member.guest_id
      where member.invitation_group_id = invitation.id
    ), '[]'::jsonb),
    'response', result.response,
    'message', result.message,
    'attendees', coalesce((
      select jsonb_agg(attendee.guest_id) from public.rsvp_attendees as attendee
      where attendee.invitation_group_id = invitation.id
    ), '[]'::jsonb)
  )
  from public.invitation_groups as invitation
  join public.weddings as wedding on wedding.id = invitation.wedding_id
  left join public.couple_settings as settings on settings.wedding_id = wedding.id
  left join public.rsvps as result on result.invitation_group_id = invitation.id
  where invitation.public_token = p_token and invitation.revoked_at is null;
$$;

create function public.submit_public_rsvp(
  p_token uuid, p_response text, p_attendees uuid[], p_message text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  target record;
  attendee_count integer := coalesce(cardinality(p_attendees), 0);
begin
  select invitation.id, invitation.wedding_id into target
  from public.invitation_groups as invitation
  where invitation.public_token = p_token and invitation.revoked_at is null
  for update;

  if not found or not exists (
    select 1 from public.couple_settings as settings
    where settings.wedding_id = target.wedding_id and settings.rsvp_enabled
      and (settings.rsvp_deadline_at is null or settings.rsvp_deadline_at >= clock_timestamp())
  ) then
    raise exception 'RSVP is unavailable.';
  end if;

  if p_response is null or p_response not in ('accepted', 'declined')
    or (p_response = 'accepted' and attendee_count = 0)
    or (p_response = 'declined' and attendee_count <> 0)
    or length(coalesce(p_message, '')) > 2000
    or attendee_count <> (
      select count(*) from public.invitation_group_members as member
      where member.invitation_group_id = target.id and member.guest_id = any(p_attendees)
    ) then
    raise exception 'Invalid RSVP.';
  end if;

  insert into public.rsvps (invitation_group_id, response, message)
  values (target.id, p_response, nullif(btrim(p_message), ''))
  on conflict (invitation_group_id) do update
    set response = excluded.response, message = excluded.message, updated_at = now();

  delete from public.rsvp_attendees where invitation_group_id = target.id;

  insert into public.rsvp_attendees (invitation_group_id, guest_id)
  select target.id, attendee.id from unnest(p_attendees) as attendee(id);
end;
$$;

-- The admin keeps using the same RLS-protected guest list.
create function public.list_invitation_tokens(p_wedding_id uuid)
returns table (invitation_id uuid, public_token uuid)
language sql
stable
security invoker
set search_path = ''
as $$
  select id, public_token from public.invitation_groups
  where wedding_id = p_wedding_id and revoked_at is null;
$$;

revoke execute on function public.get_public_invitation(uuid) from public;
revoke execute on function public.submit_public_rsvp(uuid, text, uuid[], text) from public;
revoke execute on function public.list_invitation_tokens(uuid) from public, anon;
grant execute on function public.get_public_invitation(uuid) to anon, authenticated;
grant execute on function public.submit_public_rsvp(uuid, text, uuid[], text) to anon, authenticated;
grant execute on function public.list_invitation_tokens(uuid) to authenticated;

commit;
