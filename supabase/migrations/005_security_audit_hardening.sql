-- =============================================================================
-- Migration 005: Security Audit Hardening (RBAC Separation + Active User Checks)
-- =============================================================================
-- Hardens RLS policies discovered during the security audit:
-- 1. Separates `is_super_admin()` (admin only) from `is_admin()` (admin/moderator)
--    so moderators cannot escalate their own role or ban administrators.
-- 2. Adds `is_active_user()` so banned/suspended accounts are blocked at the DB
--    layer from creating rooms, joining rooms, taking seats, or sending chat.
-- 3. Prevents non-hosts from self-assigning `role = 'host'` in `room_members`.

create or replace function public.is_super_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.users
    where id = auth.uid()
      and role = 'admin'
      and account_status = 'active'
  );
$$;

create or replace function public.is_active_user()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.users
    where id = auth.uid()
      and account_status = 'active'
  );
$$;

-- Restrict user role & ban updates strictly to full administrators
drop policy if exists "users_update_admin_only" on public.users;
create policy "users_update_admin_only"
  on public.users for update
  to authenticated
  using (public.is_super_admin())
  with check (public.is_super_admin());

-- Require active (non-banned) status to create voice rooms
drop policy if exists "voice_rooms_insert_host" on public.voice_rooms;
create policy "voice_rooms_insert_host"
  on public.voice_rooms for insert
  to authenticated
  with check (auth.uid() = host_id and public.is_active_user());

-- Prevent banned users from joining rooms and prevent non-hosts from claiming host role
drop policy if exists "room_members_insert_self" on public.room_members;
create policy "room_members_insert_self"
  on public.room_members for insert
  to authenticated
  with check (
    auth.uid() = user_id
    and public.is_active_user()
    and (
      role <> 'host'
      or exists (
        select 1 from public.voice_rooms r
        where r.id = room_members.room_id and r.host_id = auth.uid()
      )
    )
  );

drop policy if exists "room_members_update_self_or_host" on public.room_members;
create policy "room_members_update_self_or_host"
  on public.room_members for update
  to authenticated
  using (
    (auth.uid() = user_id and public.is_active_user())
    or exists (
      select 1 from public.voice_rooms r
      where r.id = room_members.room_id and r.host_id = auth.uid()
    )
    or public.is_admin()
  )
  with check (
    (
      auth.uid() = user_id
      and public.is_active_user()
      and (
        role <> 'host'
        or exists (
          select 1 from public.voice_rooms r
          where r.id = room_members.room_id and r.host_id = auth.uid()
        )
      )
    )
    or exists (
      select 1 from public.voice_rooms r
      where r.id = room_members.room_id and r.host_id = auth.uid()
    )
    or public.is_admin()
  );

-- Require active (non-banned) status to send room chat messages
drop policy if exists "room_messages_insert_member" on public.room_messages;
create policy "room_messages_insert_member"
  on public.room_messages for insert
  to authenticated
  with check (
    auth.uid() = sender_id
    and public.is_active_user()
    and exists (
      select 1 from public.room_members m
      where m.room_id = room_messages.room_id
        and m.user_id = auth.uid()
    )
  );
