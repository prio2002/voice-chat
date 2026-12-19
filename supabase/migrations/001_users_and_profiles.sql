-- =============================================================================
-- Migration 001: Users, Profiles, Auth Sync Trigger, and RLS Policies
-- =============================================================================
-- Note: Supabase Auth manages credentials securely inside `auth.users`.
-- `public.users` stores safe application-level account metadata (role, status).
-- `public.profiles` stores public social profile information.

create extension if not exists "pgcrypto";

-- Helper function to auto-update `updated_at` timestamps
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- 1. Application users table (linked 1-to-1 with auth.users)
create table if not exists public.users (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null unique,
  role text not null default 'user' check (role in ('user', 'moderator', 'admin')),
  account_status text not null default 'active' check (account_status in ('active', 'suspended', 'banned')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists trg_users_updated_at on public.users;
create trigger trg_users_updated_at
before update on public.users
for each row execute function public.set_updated_at();

-- Helper function to check whether the current authenticated user is an admin
create or replace function public.is_admin()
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
      and role in ('admin', 'moderator')
      and account_status = 'active'
  );
$$;

-- 2. Public user profiles table
create table if not exists public.profiles (
  id uuid primary key references public.users (id) on delete cascade,
  username text not null unique check (char_length(username) between 3 and 32),
  display_name text not null check (char_length(display_name) between 1 and 60),
  avatar_url text,
  bio text default '' check (char_length(bio) <= 280),
  country text,
  is_online boolean not null default false,
  last_seen_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

-- Auto-create rows in public.users and public.profiles when a user signs up
create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_username text;
  v_display_name text;
begin
  v_username := lower(
    coalesce(
      nullif(trim(new.raw_user_meta_data->>'username'), ''),
      'user_' || substr(replace(new.id::text, '-', ''), 1, 10)
    )
  );
  v_display_name := coalesce(
    nullif(trim(new.raw_user_meta_data->>'display_name'), ''),
    v_username
  );

  insert into public.users (id, email)
  values (new.id, coalesce(new.email, ''))
  on conflict (id) do nothing;

  insert into public.profiles (id, username, display_name)
  values (new.id, v_username, v_display_name)
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_auth_user();

-- =============================================================================
-- Row Level Security (RLS)
-- =============================================================================
alter table public.users enable row level security;
alter table public.profiles enable row level security;

-- public.users policies: users can only view their own account record; admins can view/manage all
drop policy if exists "users_select_own_or_admin" on public.users;
create policy "users_select_own_or_admin"
  on public.users for select
  to authenticated
  using (auth.uid() = id or public.is_admin());

drop policy if exists "users_update_admin_only" on public.users;
create policy "users_update_admin_only"
  on public.users for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- public.profiles policies: authenticated users can view profiles; users can only edit their own
drop policy if exists "profiles_select_authenticated" on public.profiles;
create policy "profiles_select_authenticated"
  on public.profiles for select
  to authenticated
  using (true);

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own"
  on public.profiles for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);
