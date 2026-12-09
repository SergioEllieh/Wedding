begin;

alter table public.invitation_groups
  add column if not exists is_group boolean not null default false;

update public.invitation_groups as invitation
set is_group = true
where (
  select count(*) from public.invitation_group_members as member
  where member.invitation_group_id = invitation.id
) > 1;

-- This installation currently has one wedding. Preserve any wedding already configured.
insert into public.weddings (bride, groom, event_at, timezone)
select 'Thouraya', 'Nemer', '2027-07-17T00:00:00+03:00'::timestamptz, 'Asia/Beirut'
where not exists (select 1 from public.weddings);

create function public.list_wedding_guests(p_wedding_id uuid)
returns table (
  id uuid, invitation_id uuid, name text, group_name text, slug text,
  invited_by text, phone text, status text, maximum integer
)
language sql
stable
security invoker
set search_path = ''
as $$
  select guest.id, invitation.id, guest.full_name,
    case when invitation.is_group then invitation.display_name end,
    invitation.slug, invitation.invited_by, invitation.contact_phone,
    case
      when result.invitation_group_id is null then 'pending'
      when attendee.guest_id is not null then 'confirmed'
      else 'declined'
    end,
    (count(*) over (partition by invitation.id))::integer
  from public.invitation_groups as invitation
  join public.invitation_group_members as member on member.invitation_group_id = invitation.id
  join public.guests as guest on guest.id = member.guest_id
  left join public.rsvps as result on result.invitation_group_id = invitation.id
  left join public.rsvp_attendees as attendee
    on attendee.invitation_group_id = invitation.id and attendee.guest_id = guest.id
  where invitation.wedding_id = p_wedding_id
  order by invitation.created_at, invitation.id, member.sort_order, guest.id;
$$;

create function public.save_wedding_invitation(
  p_wedding_id uuid, p_invitation_id uuid, p_name text, p_slug text,
  p_invited_by text, p_phone text, p_is_group boolean, p_members jsonb
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  invitation_id uuid;
  member record;
  member_id uuid;
  keep_ids uuid[] := '{}';
begin
  if nullif(btrim(p_name), '') is null
     or p_slug is null or p_slug !~ '^[a-z0-9]+(-[a-z0-9]+)*$'
     or jsonb_typeof(p_members) is distinct from 'array' then
    raise exception 'Invalid invitation.';
  end if;

  if jsonb_array_length(p_members) = 0
     or (not p_is_group and jsonb_array_length(p_members) <> 1) then
    raise exception 'Invalid number of guests.';
  end if;

  if p_invitation_id is null then
    insert into public.invitation_groups (
      wedding_id, display_name, slug, invited_by, contact_phone, is_group
    ) values (
      p_wedding_id, btrim(p_name), p_slug, p_invited_by, nullif(btrim(p_phone), ''), p_is_group
    ) returning id into invitation_id;
  else
    update public.invitation_groups
    set display_name = btrim(p_name), slug = p_slug, invited_by = p_invited_by,
        contact_phone = nullif(btrim(p_phone), ''), is_group = p_is_group, updated_at = now()
    where id = p_invitation_id and wedding_id = p_wedding_id
    returning id into invitation_id;

    if not found then raise exception 'Invitation not found.'; end if;
  end if;

  for member in
    select value, ordinality from jsonb_array_elements(p_members) with ordinality
  loop
    member_id := (member.value ->> 'id')::uuid;
    if nullif(btrim(member.value ->> 'name'), '') is null then
      raise exception 'A guest name is required.';
    end if;

    if member_id is null then
      insert into public.guests (wedding_id, full_name)
      values (p_wedding_id, btrim(member.value ->> 'name')) returning id into member_id;

      insert into public.invitation_group_members (invitation_group_id, guest_id, wedding_id, sort_order)
      values (invitation_id, member_id, p_wedding_id, member.ordinality::integer);
    else
      update public.invitation_group_members
      set sort_order = member.ordinality::integer
      where invitation_group_id = invitation_id and guest_id = member_id;

      if not found or member_id = any(keep_ids) then
        raise exception 'Invalid invitation member.';
      end if;

      update public.guests set full_name = btrim(member.value ->> 'name'), updated_at = now()
      where id = member_id and wedding_id = p_wedding_id;
    end if;

    keep_ids := array_append(keep_ids, member_id);
  end loop;

  with removed as (
    delete from public.invitation_group_members
    where invitation_group_id = invitation_id and not (guest_id = any(keep_ids))
    returning guest_id
  )
  delete from public.guests as guest
  using removed
  where guest.id = removed.guest_id and not exists (
    select 1 from public.invitation_group_members as other_member
    where other_member.guest_id = guest.id and other_member.invitation_group_id <> invitation_id
  );

  return invitation_id;
end;
$$;

create function public.remove_wedding_guest(p_invitation_id uuid, p_guest_id uuid)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
begin
  perform 1 from public.invitation_groups where id = p_invitation_id for update;
  if not found then raise exception 'Invitation not found.'; end if;

  delete from public.invitation_group_members
  where invitation_group_id = p_invitation_id and guest_id = p_guest_id;
  if not found then raise exception 'Guest not found.'; end if;

  delete from public.guests as guest
  where guest.id = p_guest_id and not exists (
    select 1 from public.invitation_group_members where guest_id = guest.id
  );

  delete from public.invitation_groups as invitation
  where invitation.id = p_invitation_id and not exists (
    select 1 from public.invitation_group_members where invitation_group_id = invitation.id
  );
end;
$$;

revoke execute on function public.list_wedding_guests(uuid) from public, anon;
revoke execute on function public.save_wedding_invitation(uuid, uuid, text, text, text, text, boolean, jsonb) from public, anon;
revoke execute on function public.remove_wedding_guest(uuid, uuid) from public, anon;
grant execute on function public.list_wedding_guests(uuid) to authenticated;
grant execute on function public.save_wedding_invitation(uuid, uuid, text, text, text, text, boolean, jsonb) to authenticated;
grant execute on function public.remove_wedding_guest(uuid, uuid) to authenticated;

commit;
