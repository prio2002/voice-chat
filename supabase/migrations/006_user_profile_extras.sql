-- =============================================================================
-- Migration 006: Per-User Social Profile Fields (Numeric ID, Stats, Levels, Wallet)
-- =============================================================================
-- Extends `public.profiles` so every user automatically gets a unique 8-digit
-- numeric ID, social stats, wealth/charm levels, country code, and wallet counters.

create sequence if not exists public.profile_numeric_id_seq start 66099951;

alter table public.profiles
  add column if not exists numeric_id bigint unique default nextval('public.profile_numeric_id_seq'),
  add column if not exists country_code text not null default 'BD',
  add column if not exists following_count integer not null default 0 check (following_count >= 0),
  add column if not exists followers_count integer not null default 0 check (followers_count >= 0),
  add column if not exists likes_count integer not null default 0 check (likes_count >= 0),
  add column if not exists visitors_count integer not null default 0 check (visitors_count >= 0),
  add column if not exists wealth_level integer not null default 0 check (wealth_level >= 0),
  add column if not exists charm_level integer not null default 0 check (charm_level >= 0),
  add column if not exists beans_balance bigint not null default 0 check (beans_balance >= 0),
  add column if not exists diamonds_balance bigint not null default 0 check (diamonds_balance >= 0);

-- Prevent regular users from tampering with their own wallet balances or levels directly
create or replace function public.guard_profile_privileged_fields()
returns trigger
language plpgsql
as $$
begin
  if not public.is_super_admin() then
    new.numeric_id := old.numeric_id;
    new.wealth_level := old.wealth_level;
    new.charm_level := old.charm_level;
    new.beans_balance := old.beans_balance;
    new.diamonds_balance := old.diamonds_balance;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_guard_profile_privileged_fields on public.profiles;
create trigger trg_guard_profile_privileged_fields
before update on public.profiles
for each row execute function public.guard_profile_privileged_fields();
