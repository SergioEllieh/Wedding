begin;

create table if not exists public.weddings (
  id uuid primary key default gen_random_uuid(),
  bride text not null,
  groom text not null,
  event_at timestamptz not null,
  timezone text not null default 'Asia/Beirut',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.couple_settings (
  wedding_id uuid primary key references public.weddings(id) on delete cascade,
  rsvp_enabled boolean not null default false,
  rsvp_deadline_at timestamptz,
  gift_enabled boolean not null default false,
  whish_number text,
  verse_enabled boolean not null default false,
  invitation_layout text not null default 'personalized',
  music_enabled boolean not null default false,
  music_play_on_open boolean not null default false,
  music_loop boolean not null default false,
  music_volume numeric not null default 0.5 check (music_volume between 0 and 1),
  music_storage_path text,
  updated_at timestamptz not null default now()
);

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.guests (
  id uuid primary key default gen_random_uuid(),
  wedding_id uuid not null references public.weddings(id) on delete cascade,
  full_name text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.invitation_groups (
  id uuid primary key default gen_random_uuid(),
  wedding_id uuid not null references public.weddings(id) on delete cascade,
  display_name text not null,
  slug text not null default replace(gen_random_uuid()::text, '-', ''),
  invited_by text not null,
  contact_phone text,
  revoked_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists invitation_groups_slug_key on public.invitation_groups (slug);
create unique index if not exists invitation_groups_wedding_id_id_key on public.invitation_groups (wedding_id, id);
create unique index if not exists guests_wedding_id_id_key on public.guests (wedding_id, id);

create table if not exists public.invitation_group_members (
  invitation_group_id uuid not null,
  guest_id uuid not null,
  wedding_id uuid not null,
  sort_order integer not null default 0,
  primary key (invitation_group_id, guest_id),
  foreign key (wedding_id, invitation_group_id)
    references public.invitation_groups(wedding_id, id) on delete cascade,
  foreign key (wedding_id, guest_id)
    references public.guests(wedding_id, id) on delete cascade
);

-- An existing membership table can have a surrogate primary key.
create unique index if not exists invitation_group_members_group_guest_key
  on public.invitation_group_members (invitation_group_id, guest_id);

create table if not exists public.rsvps (
  invitation_group_id uuid primary key references public.invitation_groups(id) on delete cascade,
  response text not null check (response in ('accepted', 'declined')),
  message text,
  submitted_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists rsvps_invitation_group_id_key
  on public.rsvps (invitation_group_id);

create table if not exists public.rsvp_attendees (
  invitation_group_id uuid not null references public.rsvps(invitation_group_id) on delete cascade,
  guest_id uuid not null,
  primary key (invitation_group_id, guest_id),
  foreign key (invitation_group_id, guest_id)
    references public.invitation_group_members(invitation_group_id, guest_id) on delete cascade
);

create table if not exists public.wedding_content (
  wedding_id uuid not null references public.weddings(id) on delete cascade,
  locale text not null check (locale in ('en', 'ar')),
  section_key text not null,
  content jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (wedding_id, locale, section_key)
);

create table if not exists public.wedding_events (
  id uuid primary key default gen_random_uuid(),
  wedding_id uuid not null references public.weddings(id) on delete cascade,
  event_type text not null,
  starts_at timestamptz not null,
  venue_name jsonb not null,
  venue_address jsonb,
  map_query text,
  icon text,
  sort_order integer not null default 0
);

create table if not exists public.wedding_photos (
  id uuid primary key default gen_random_uuid(),
  wedding_id uuid not null references public.weddings(id) on delete cascade,
  storage_path text not null,
  alt_text jsonb,
  created_at timestamptz not null default now(),
  unique (wedding_id, storage_path)
);

create unique index if not exists wedding_photos_wedding_id_id_key
  on public.wedding_photos (wedding_id, id);

create table if not exists public.website_images (
  wedding_id uuid not null references public.weddings(id) on delete cascade,
  slot text not null,
  photo_id uuid not null,
  position text,
  primary key (wedding_id, slot),
  foreign key (wedding_id, photo_id)
    references public.wedding_photos(wedding_id, id) on delete cascade
);

create table if not exists public.gallery_images (
  wedding_id uuid not null references public.weddings(id) on delete cascade,
  photo_id uuid not null,
  sort_order integer not null default 0,
  caption jsonb,
  primary key (wedding_id, photo_id),
  foreign key (wedding_id, photo_id)
    references public.wedding_photos(wedding_id, id) on delete cascade
);

-- Reconcile the defaults shown in the Table Editor without changing existing rows.
alter table public.admin_users alter column user_id drop default;
alter table public.couple_settings alter column wedding_id drop default;
alter table public.couple_settings add column if not exists music_storage_path text;

alter table public.admin_users enable row level security;
revoke all on table public.admin_users from public, anon, authenticated;
grant select on table public.admin_users to authenticated;
drop policy if exists wedding_admin_read_own_membership on public.admin_users;
create policy wedding_admin_read_own_membership on public.admin_users
  for select to authenticated using (user_id = (select auth.uid()));
drop policy if exists wedding_admin_membership_is_private on public.admin_users;
create policy wedding_admin_membership_is_private on public.admin_users as restrictive
  for select to authenticated using (user_id = (select auth.uid()));

-- Restrictive policy gates access even if a hand-created table has a broader policy.
do $$
declare
  table_name text;
begin
  foreach table_name in array array[
    'weddings', 'couple_settings', 'guests', 'invitation_groups',
    'invitation_group_members', 'rsvps', 'rsvp_attendees', 'wedding_content',
    'wedding_events', 'wedding_photos', 'website_images', 'gallery_images'
  ]
  loop
    execute format('alter table public.%I enable row level security', table_name);
    execute format('revoke all on table public.%I from public, anon, authenticated', table_name);
    execute format('grant select, insert, update, delete on table public.%I to authenticated', table_name);
    execute format('drop policy if exists wedding_admin_access on public.%I', table_name);
    execute format('drop policy if exists wedding_admin_required on public.%I', table_name);
    execute format('create policy wedding_admin_access on public.%I for all to authenticated using (true) with check (true)', table_name);
    execute format(
      'create policy wedding_admin_required on public.%I as restrictive for all to authenticated
       using (exists (select 1 from public.admin_users where user_id = (select auth.uid())))
       with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())))',
      table_name
    );
  end loop;
end;
$$;

commit;
