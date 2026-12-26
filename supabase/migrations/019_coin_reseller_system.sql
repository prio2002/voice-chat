-- ============================================================================
-- Migration 019: FunMela Coin Reseller & Official Seller System
-- Allows Admins to onboard Coin Resellers, sell wholesale coins to them,
-- and enables Resellers to sell/transfer coins from their stock to app users
-- with atomic PostgreSQL row-level locking and an immutable ledger.
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.coin_resellers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reseller_code TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  email TEXT NOT NULL DEFAULT '',
  country TEXT NOT NULL DEFAULT 'Bangladesh',
  tier TEXT NOT NULL DEFAULT 'Silver' CHECK (tier IN ('Bronze', 'Silver', 'Gold', 'Diamond Agency')),
  coin_balance BIGINT NOT NULL DEFAULT 0 CHECK (coin_balance >= 0),
  total_purchased BIGINT NOT NULL DEFAULT 0 CHECK (total_purchased >= 0),
  total_sold BIGINT NOT NULL DEFAULT 0 CHECK (total_sold >= 0),
  discount_percent NUMERIC(5,2) NOT NULL DEFAULT 8.00 CHECK (discount_percent >= 0 AND discount_percent <= 50),
  kyc_verified BOOLEAN NOT NULL DEFAULT FALSE,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'pending')),
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_coin_resellers_status ON public.coin_resellers (status, country);

CREATE TABLE IF NOT EXISTS public.reseller_coin_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tx_ref TEXT NOT NULL UNIQUE,
  reseller_id UUID NOT NULL REFERENCES public.coin_resellers(id) ON DELETE RESTRICT,
  tx_type TEXT NOT NULL CHECK (tx_type IN ('admin_topup', 'user_sale', 'admin_deduct', 'refund')),
  coin_amount BIGINT NOT NULL CHECK (coin_amount > 0),
  cash_amount NUMERIC(14,2) NOT NULL DEFAULT 0 CHECK (cash_amount >= 0),
  currency TEXT NOT NULL DEFAULT 'BDT',
  target_user_id TEXT,
  target_username TEXT,
  balance_before BIGINT NOT NULL CHECK (balance_before >= 0),
  balance_after BIGINT NOT NULL CHECK (balance_after >= 0),
  note TEXT NOT NULL DEFAULT '',
  created_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_reseller_tx_reseller_created
  ON public.reseller_coin_transactions (reseller_id, created_at DESC);

-- Enable RLS
ALTER TABLE public.coin_resellers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reseller_coin_transactions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "coin_resellers_admin_all" ON public.coin_resellers;
CREATE POLICY "coin_resellers_admin_all"
  ON public.coin_resellers
  FOR ALL
  USING (public.has_admin_role(ARRAY['Super Admin', 'Finance Admin', 'Manager', 'Regional Admin', 'BD Admin']))
  WITH CHECK (public.has_admin_role(ARRAY['Super Admin', 'Finance Admin', 'Manager', 'Regional Admin', 'BD Admin']));

DROP POLICY IF EXISTS "coin_resellers_self_read" ON public.coin_resellers;
CREATE POLICY "coin_resellers_self_read"
  ON public.coin_resellers
  FOR SELECT
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "reseller_tx_admin_read" ON public.reseller_coin_transactions;
CREATE POLICY "reseller_tx_admin_read"
  ON public.reseller_coin_transactions
  FOR SELECT
  USING (
    public.has_admin_role(ARRAY['Super Admin', 'Finance Admin', 'Manager', 'Regional Admin', 'BD Admin'])
    OR EXISTS (
      SELECT 1 FROM public.coin_resellers r
      WHERE r.id = reseller_id AND r.user_id = auth.uid()
    )
  );

-- Atomic RPC 1: Admin tops up wholesale coins to a Reseller
CREATE OR REPLACE FUNCTION public.admin_topup_reseller_coins(
  p_reseller_id UUID,
  p_coin_amount BIGINT,
  p_cash_amount NUMERIC,
  p_currency TEXT,
  p_tx_ref TEXT,
  p_note TEXT DEFAULT ''
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_reseller public.coin_resellers%ROWTYPE;
  v_after BIGINT;
BEGIN
  IF p_coin_amount IS NULL OR p_coin_amount <= 0 THEN
    RAISE EXCEPTION 'Coin amount must be positive';
  END IF;

  IF NOT public.has_admin_role(ARRAY['Super Admin', 'Finance Admin', 'Manager']) THEN
    RAISE EXCEPTION 'Unauthorized: Finance Admin or Super Admin role required';
  END IF;

  SELECT * INTO v_reseller
  FROM public.coin_resellers
  WHERE id = p_reseller_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Reseller not found';
  END IF;

  v_after := v_reseller.coin_balance + p_coin_amount;

  UPDATE public.coin_resellers
  SET coin_balance = v_after,
      total_purchased = total_purchased + p_coin_amount,
      updated_at = NOW()
  WHERE id = p_reseller_id;

  INSERT INTO public.reseller_coin_transactions (
    tx_ref, reseller_id, tx_type, coin_amount, cash_amount, currency,
    balance_before, balance_after, note, created_by
  ) VALUES (
    p_tx_ref, p_reseller_id, 'admin_topup', p_coin_amount, COALESCE(p_cash_amount, 0),
    COALESCE(p_currency, 'BDT'), v_reseller.coin_balance, v_after,
    COALESCE(p_note, ''), auth.uid()
  );

  RETURN jsonb_build_object(
    'reseller_id', p_reseller_id,
    'balance_before', v_reseller.coin_balance,
    'balance_after', v_after,
    'tx_ref', p_tx_ref
  );
END;
$$;

-- Atomic RPC 2: Reseller sells/transfers coins from their stock to an App User
CREATE OR REPLACE FUNCTION public.reseller_sell_coins_to_user(
  p_reseller_id UUID,
  p_target_user_id TEXT,
  p_target_username TEXT,
  p_coin_amount BIGINT,
  p_tx_ref TEXT,
  p_note TEXT DEFAULT ''
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_reseller public.coin_resellers%ROWTYPE;
  v_after BIGINT;
BEGIN
  IF p_coin_amount IS NULL OR p_coin_amount <= 0 THEN
    RAISE EXCEPTION 'Transfer coin amount must be positive';
  END IF;

  SELECT * INTO v_reseller
  FROM public.coin_resellers
  WHERE id = p_reseller_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Reseller not found';
  END IF;

  IF v_reseller.status <> 'active' THEN
    RAISE EXCEPTION 'Reseller account is not active';
  END IF;

  IF NOT (
    v_reseller.user_id = auth.uid()
    OR public.has_admin_role(ARRAY['Super Admin', 'Finance Admin', 'Manager'])
  ) THEN
    RAISE EXCEPTION 'Unauthorized reseller transfer';
  END IF;

  IF v_reseller.coin_balance < p_coin_amount THEN
    RAISE EXCEPTION 'Insufficient reseller coin balance';
  END IF;

  v_after := v_reseller.coin_balance - p_coin_amount;

  UPDATE public.coin_resellers
  SET coin_balance = v_after,
      total_sold = total_sold + p_coin_amount,
      updated_at = NOW()
  WHERE id = p_reseller_id;

  INSERT INTO public.reseller_coin_transactions (
    tx_ref, reseller_id, tx_type, coin_amount, cash_amount, currency,
    target_user_id, target_username, balance_before, balance_after, note, created_by
  ) VALUES (
    p_tx_ref, p_reseller_id, 'user_sale', p_coin_amount, 0, 'BDT',
    p_target_user_id, COALESCE(p_target_username, p_target_user_id),
    v_reseller.coin_balance, v_after, COALESCE(p_note, ''), auth.uid()
  );

  RETURN jsonb_build_object(
    'reseller_id', p_reseller_id,
    'target_user_id', p_target_user_id,
    'balance_before', v_reseller.coin_balance,
    'balance_after', v_after,
    'tx_ref', p_tx_ref
  );
END;
$$;
