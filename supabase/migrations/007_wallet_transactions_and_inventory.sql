-- =============================================================================
-- Migration 007: Local-Currency Wallet Transactions, Badges, Vehicles & Avatars
-- =============================================================================

alter table public.profiles
  add column if not exists preferred_language text not null default 'bn',
  add column if not exists preferred_currency text not null default 'BDT',
  add column if not exists equipped_badge_id text not null default 'badge-2026',
  add column if not exists equipped_vehicle_id text not null default 'ride-car';

create table if not exists public.wallet_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  tx_type text not null check (tx_type in ('deposit', 'withdraw', 'exchange', 'gift')),
  currency_code text not null default 'BDT',
  amount numeric(14, 2) not null check (amount > 0),
  payment_method text not null,
  account_reference text not null default '',
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected', 'completed')),
  reviewed_by uuid references public.users (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_wallet_tx_user_created
  on public.wallet_transactions (user_id, created_at desc);

drop trigger if exists trg_wallet_tx_updated_at on public.wallet_transactions;
create trigger trg_wallet_tx_updated_at
before update on public.wallet_transactions
for each row execute function public.set_updated_at();

alter table public.wallet_transactions enable row level security;

drop policy if exists "wallet_tx_select_own_or_admin" on public.wallet_transactions;
create policy "wallet_tx_select_own_or_admin"
  on public.wallet_transactions for select
  to authenticated
  using (auth.uid() = user_id or public.is_admin());

drop policy if exists "wallet_tx_insert_own" on public.wallet_transactions;
create policy "wallet_tx_insert_own"
  on public.wallet_transactions for insert
  to authenticated
  with check (
    auth.uid() = user_id
    and public.is_active_user()
    and status = 'pending'
  );

drop policy if exists "wallet_tx_update_admin_only" on public.wallet_transactions;
create policy "wallet_tx_update_admin_only"
  on public.wallet_transactions for update
  to authenticated
  using (public.is_super_admin())
  with check (public.is_super_admin());
