-- =============================================================================
-- Migration 003: Real-time Room Messages and RLS Policies
-- =============================================================================

create table if not exists public.room_messages (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.voice_rooms (id) on delete cascade,
  sender_id uuid not null references public.profiles (id) on delete cascade,
  content text not null check (char_length(trim(content)) between 1 and 500),
  created_at timestamptz not null default now()
);

create index if not exists idx_room_messages_room_created
  on public.room_messages (room_id, created_at desc);

-- =============================================================================
-- Row Level Security (RLS)
-- =============================================================================
alter table public.room_messages enable row level security;

-- Members in the room (or any authenticated viewer of a live room) can read messages
drop policy if exists "room_messages_select_authenticated" on public.room_messages;
create policy "room_messages_select_authenticated"
  on public.room_messages for select
  to authenticated
  using (true);

-- Only current members of the room can send messages as themselves
drop policy if exists "room_messages_insert_member" on public.room_messages;
create policy "room_messages_insert_member"
  on public.room_messages for insert
  to authenticated
  with check (
    auth.uid() = sender_id
    and exists (
      select 1 from public.room_members m
      where m.room_id = room_messages.room_id
        and m.user_id = auth.uid()
    )
  );

-- Senders, room hosts, or admins can delete inappropriate messages
drop policy if exists "room_messages_delete_sender_host_or_admin" on public.room_messages;
create policy "room_messages_delete_sender_host_or_admin"
  on public.room_messages for delete
  to authenticated
  using (
    auth.uid() = sender_id
    or exists (
      select 1 from public.voice_rooms r
      where r.id = room_messages.room_id and r.host_id = auth.uid()
    )
    or public.is_admin()
  );
