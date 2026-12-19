-- =============================================================================
-- Migration 002: Voice Rooms, Room Members (8 Speaker Seats), and RLS Policies
-- =============================================================================

create table if not exists public.voice_rooms (
  id uuid primary key default gen_random_uuid(),
  host_id uuid not null references public.profiles (id) on delete cascade,
  title text not null check (char_length(title) between 2 and 80),
  description text not null default '' check (char_length(description) <= 300),
  category text not null default 'Chill',
  agora_channel_name text not null unique,
  max_speakers smallint not null default 8 check (max_speakers between 1 and 8),
  is_live boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  ended_at timestamptz
);

create index if not exists idx_voice_rooms_is_live on public.voice_rooms (is_live, created_at desc);
create index if not exists idx_voice_rooms_host_id on public.voice_rooms (host_id);

drop trigger if exists trg_voice_rooms_updated_at on public.voice_rooms;
create trigger trg_voice_rooms_updated_at
before update on public.voice_rooms
for each row execute function public.set_updated_at();

create table if not exists public.room_members (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.voice_rooms (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  role text not null default 'listener' check (role in ('host', 'speaker', 'listener')),
  seat_number smallint check (seat_number between 1 and 8),
  is_muted boolean not null default false,
  joined_at timestamptz not null default now(),
  unique (room_id, user_id)
);

-- Ensure no two speakers occupy the same seat number inside the same room
create unique index if not exists idx_room_members_unique_seat
  on public.room_members (room_id, seat_number)
  where seat_number is not null;

create index if not exists idx_room_members_room_id on public.room_members (room_id);

-- =============================================================================
-- Row Level Security (RLS)
-- =============================================================================
alter table public.voice_rooms enable row level security;
alter table public.room_members enable row level security;

-- voice_rooms policies
drop policy if exists "voice_rooms_select_authenticated" on public.voice_rooms;
create policy "voice_rooms_select_authenticated"
  on public.voice_rooms for select
  to authenticated
  using (true);

drop policy if exists "voice_rooms_insert_host" on public.voice_rooms;
create policy "voice_rooms_insert_host"
  on public.voice_rooms for insert
  to authenticated
  with check (auth.uid() = host_id);

drop policy if exists "voice_rooms_update_host_or_admin" on public.voice_rooms;
create policy "voice_rooms_update_host_or_admin"
  on public.voice_rooms for update
  to authenticated
  using (auth.uid() = host_id or public.is_admin())
  with check (auth.uid() = host_id or public.is_admin());

drop policy if exists "voice_rooms_delete_host_or_admin" on public.voice_rooms;
create policy "voice_rooms_delete_host_or_admin"
  on public.voice_rooms for delete
  to authenticated
  using (auth.uid() = host_id or public.is_admin());

-- room_members policies
drop policy if exists "room_members_select_authenticated" on public.room_members;
create policy "room_members_select_authenticated"
  on public.room_members for select
  to authenticated
  using (true);

drop policy if exists "room_members_insert_self" on public.room_members;
create policy "room_members_insert_self"
  on public.room_members for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "room_members_update_self_or_host" on public.room_members;
create policy "room_members_update_self_or_host"
  on public.room_members for update
  to authenticated
  using (
    auth.uid() = user_id
    or exists (
      select 1 from public.voice_rooms r
      where r.id = room_members.room_id and r.host_id = auth.uid()
    )
    or public.is_admin()
  );

drop policy if exists "room_members_delete_self_or_host" on public.room_members;
create policy "room_members_delete_self_or_host"
  on public.room_members for delete
  to authenticated
  using (
    auth.uid() = user_id
    or exists (
      select 1 from public.voice_rooms r
      where r.id = room_members.room_id and r.host_id = auth.uid()
    )
    or public.is_admin()
  );
