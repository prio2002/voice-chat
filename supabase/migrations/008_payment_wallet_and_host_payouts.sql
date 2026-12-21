-- ============================================================================
-- MyVoice Financial Architecture Migration (Phase A)
-- 008_payment_wallet_and_host_payouts.sql
--
-- Strictly separates:
--   1. User Diamond Wallet (virtual in-app currency, non-withdrawable)
--   2. Host Earnings Wallet (pending / available / withdrawn fiat liabilities)
--   3. Immutable Payment & Wallet Transaction Ledgers
--   4. Provider-Independent Payment Gateways (all DISABLED by default)
--   5. KYC, Withdrawals, Payouts & Immutable Financial Audit Logs
-- ============================================================================

-- 1. Diamond Packages (configurable via Super Admin Panel)
CREATE TABLE IF NOT EXISTS public.diamond_packages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  sku TEXT NOT NULL UNIQUE, -- e.g. myvoice_diamonds_100
  title TEXT NOT NULL,
  diamond_quantity INTEGER NOT NULL CHECK (diamond_quantity > 0),
  bonus_diamonds INTEGER NOT NULL DEFAULT 0 CHECK (bonus_diamonds >= 0),
  currency_code TEXT NOT NULL DEFAULT 'BDT',
  price_minor BIGINT NOT NULL CHECK (price_minor > 0), -- integer minor units (poisha/cents)
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  display_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 2. User Diamond Wallets (strictly separate from Host Cash Earnings)
CREATE TABLE IF NOT EXISTS public.user_wallets (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  diamond_balance BIGINT NOT NULL DEFAULT 0 CHECK (diamond_balance >= 0),
  total_purchased_diamonds BIGINT NOT NULL DEFAULT 0 CHECK (total_purchased_diamonds >= 0),
  total_spent_diamonds BIGINT NOT NULL DEFAULT 0 CHECK (total_spent_diamonds >= 0),
  bonus_diamonds BIGINT NOT NULL DEFAULT 0 CHECK (bonus_diamonds >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3. Immutable Diamond Wallet Transaction Ledger
CREATE TABLE IF NOT EXISTS public.wallet_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  idempotency_key TEXT NOT NULL UNIQUE,
  tx_type TEXT NOT NULL CHECK (
    tx_type IN (
      'diamond_purchase', 'gift_spend', 'vip_purchase',
      'profile_upgrade', 'room_feature', 'game_feature',
      'bonus_credit', 'refund_reversal', 'admin_adjustment'
    )
  ),
  diamond_delta BIGINT NOT NULL, -- positive for credit, negative for debit
  balance_after BIGINT NOT NULL CHECK (balance_after >= 0),
  reference_id UUID,
  reason TEXT,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_wallet_tx_user_created
  ON public.wallet_transactions (user_id, created_at DESC);

-- 4. Payment Providers (ALL DISABLED until merchant approval)
CREATE TABLE IF NOT EXISTS public.payment_providers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code TEXT NOT NULL UNIQUE, -- google_play, sslcommerz, shurjopay, bkash_payout, nagad_payout
  display_name TEXT NOT NULL,
  provider_type TEXT NOT NULL CHECK (provider_type IN ('in_app_billing', 'local_gateway', 'payout')),
  country_code TEXT NOT NULL DEFAULT 'BD',
  supported_currencies TEXT[] NOT NULL DEFAULT ARRAY['BDT'],
  is_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  api_status TEXT NOT NULL DEFAULT 'disabled' CHECK (api_status IN ('disabled', 'sandbox', 'live')),
  webhook_status TEXT NOT NULL DEFAULT 'unconfigured',
  config_public JSONB NOT NULL DEFAULT '{}'::jsonb, -- never store secrets here
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 5. Payment Orders
CREATE TABLE IF NOT EXISTS public.payment_orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  package_id UUID NOT NULL REFERENCES public.diamond_packages(id),
  provider_code TEXT NOT NULL REFERENCES public.payment_providers(code),
  idempotency_key TEXT NOT NULL UNIQUE,
  currency_code TEXT NOT NULL DEFAULT 'BDT',
  amount_minor BIGINT NOT NULL CHECK (amount_minor > 0),
  status TEXT NOT NULL DEFAULT 'created' CHECK (
    status IN ('created', 'pending', 'verified', 'credited', 'failed', 'refunded')
  ),
  external_order_ref TEXT UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 6. Verified Google Play / Store Diamond Purchases
CREATE TABLE IF NOT EXISTS public.diamond_purchases (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID REFERENCES public.payment_orders(id),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  package_id UUID NOT NULL REFERENCES public.diamond_packages(id),
  provider_code TEXT NOT NULL DEFAULT 'google_play',
  product_id TEXT NOT NULL,
  purchase_token TEXT NOT NULL UNIQUE, -- prevents duplicate Diamond credit
  diamond_credited BIGINT NOT NULL CHECK (diamond_credited > 0),
  amount_minor BIGINT NOT NULL CHECK (amount_minor > 0),
  currency_code TEXT NOT NULL DEFAULT 'BDT',
  verification_status TEXT NOT NULL DEFAULT 'pending' CHECK (
    verification_status IN ('pending', 'verified', 'failed', 'refunded')
  ),
  verified_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_diamond_purchases_user
  ON public.diamond_purchases (user_id, created_at DESC);

-- 7. Payment Webhook Events (idempotent raw webhook log)
CREATE TABLE IF NOT EXISTS public.payment_webhook_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  provider_code TEXT NOT NULL,
  event_id TEXT NOT NULL UNIQUE,
  signature_valid BOOLEAN NOT NULL DEFAULT FALSE,
  payload JSONB NOT NULL,
  processed BOOLEAN NOT NULL DEFAULT FALSE,
  received_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 8. Gift Catalog
CREATE TABLE IF NOT EXISTS public.gift_catalog (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT 'Classic',
  diamond_price INTEGER NOT NULL CHECK (diamond_price > 0),
  icon_emoji TEXT NOT NULL DEFAULT '🌹',
  animation_url TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  display_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 9. Versioned Host Earning & Commission Conversion Rules
CREATE TABLE IF NOT EXISTS public.host_earning_rules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  version INTEGER NOT NULL UNIQUE,
  currency_code TEXT NOT NULL DEFAULT 'BDT',
  minor_units_per_diamond INTEGER NOT NULL CHECK (minor_units_per_diamond > 0),
  host_commission_bps INTEGER NOT NULL CHECK (host_commission_bps BETWEEN 0 AND 10000), -- e.g. 5000 = 50%
  agency_commission_bps INTEGER NOT NULL DEFAULT 0 CHECK (agency_commission_bps BETWEEN 0 AND 10000),
  settlement_hold_hours INTEGER NOT NULL DEFAULT 72,
  min_withdrawal_minor BIGINT NOT NULL DEFAULT 50000, -- 500.00 BDT
  max_withdrawal_minor BIGINT NOT NULL DEFAULT 5000000, -- 50,000.00 BDT
  is_active BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 10. Gift Transactions
CREATE TABLE IF NOT EXISTS public.gift_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  idempotency_key TEXT NOT NULL UNIQUE,
  sender_id UUID NOT NULL REFERENCES auth.users(id),
  receiver_id UUID NOT NULL REFERENCES auth.users(id),
  room_id TEXT,
  gift_id UUID NOT NULL REFERENCES public.gift_catalog(id),
  quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity > 0),
  total_diamonds BIGINT NOT NULL CHECK (total_diamonds > 0),
  rule_version INTEGER NOT NULL,
  host_earning_minor BIGINT NOT NULL CHECK (host_earning_minor >= 0),
  currency_code TEXT NOT NULL DEFAULT 'BDT',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (sender_id <> receiver_id)
);
CREATE INDEX IF NOT EXISTS idx_gift_tx_receiver
  ON public.gift_transactions (receiver_id, created_at DESC);

-- 11. Independent Host Earnings Ledger (Pending -> Available -> Withdrawn)
CREATE TABLE IF NOT EXISTS public.host_earnings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  host_user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  gift_transaction_id UUID UNIQUE REFERENCES public.gift_transactions(id),
  currency_code TEXT NOT NULL DEFAULT 'BDT',
  amount_minor BIGINT NOT NULL CHECK (amount_minor > 0),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (
    status IN ('pending', 'available', 'withdrawn', 'reversed')
  ),
  available_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_host_earnings_host_status
  ON public.host_earnings (host_user_id, status);

-- 12. User KYC Records
CREATE TABLE IF NOT EXISTS public.user_kyc_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
  full_legal_name TEXT NOT NULL,
  country_code TEXT NOT NULL DEFAULT 'BD',
  document_type TEXT NOT NULL CHECK (document_type IN ('nid', 'passport', 'driving_license')),
  document_last4 TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (
    status IN ('pending', 'verified', 'rejected', 'additional_info_required')
  ),
  reviewed_by UUID REFERENCES auth.users(id),
  review_note TEXT,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 13. Host Withdrawal Methods
CREATE TABLE IF NOT EXISTS public.host_withdrawal_methods (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  host_user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  provider_code TEXT NOT NULL, -- bkash_payout, nagad_payout, bank_transfer
  account_holder_name TEXT NOT NULL,
  account_masked TEXT NOT NULL,
  is_verified BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 14. Host Withdrawal Requests
CREATE TABLE IF NOT EXISTS public.host_withdrawal_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  idempotency_key TEXT NOT NULL UNIQUE,
  host_user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  withdrawal_method_id UUID NOT NULL REFERENCES public.host_withdrawal_methods(id),
  currency_code TEXT NOT NULL DEFAULT 'BDT',
  amount_minor BIGINT NOT NULL CHECK (amount_minor > 0),
  fee_minor BIGINT NOT NULL DEFAULT 0 CHECK (fee_minor >= 0),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (
    status IN ('pending', 'approved', 'processing', 'completed', 'rejected')
  ),
  requires_dual_approval BOOLEAN NOT NULL DEFAULT FALSE,
  first_approver_id UUID REFERENCES auth.users(id),
  second_approver_id UUID REFERENCES auth.users(id),
  rejection_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 15. Payout Transactions
CREATE TABLE IF NOT EXISTS public.payout_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  withdrawal_request_id UUID NOT NULL UNIQUE REFERENCES public.host_withdrawal_requests(id),
  provider_code TEXT NOT NULL,
  provider_payout_ref TEXT UNIQUE,
  amount_minor BIGINT NOT NULL CHECK (amount_minor > 0),
  currency_code TEXT NOT NULL DEFAULT 'BDT',
  status TEXT NOT NULL DEFAULT 'processing' CHECK (status IN ('processing', 'completed', 'failed')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 16. Immutable Financial Audit Logs (no ordinary admin can delete)
CREATE TABLE IF NOT EXISTS public.financial_audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_user_id UUID NOT NULL REFERENCES auth.users(id),
  action_type TEXT NOT NULL,
  target_table TEXT NOT NULL,
  target_id UUID,
  previous_value JSONB,
  new_value JSONB,
  reason TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 17. Admin Permissions & Activity Logs
CREATE TABLE IF NOT EXISTS public.admin_permissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  role_name TEXT NOT NULL,
  permission_key TEXT NOT NULL,
  UNIQUE (role_name, permission_key)
);

CREATE TABLE IF NOT EXISTS public.admin_activity_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_user_id UUID NOT NULL REFERENCES auth.users(id),
  action TEXT NOT NULL,
  resource TEXT NOT NULL,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS)
-- Users may only READ their own records; NO direct client writes to balances.
-- ============================================================================
ALTER TABLE public.diamond_packages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wallet_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.diamond_purchases ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment_providers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment_webhook_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gift_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gift_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.host_earnings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.host_earning_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.host_withdrawal_methods ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.host_withdrawal_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payout_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_kyc_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.financial_audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_activity_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view active diamond packages"
  ON public.diamond_packages FOR SELECT USING (is_active = TRUE);

CREATE POLICY "Anyone can view active gift catalog"
  ON public.gift_catalog FOR SELECT USING (is_active = TRUE);

CREATE POLICY "Users read own diamond wallet"
  ON public.user_wallets FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users read own wallet transactions"
  ON public.wallet_transactions FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users read own diamond purchases"
  ON public.diamond_purchases FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users read own host earnings"
  ON public.host_earnings FOR SELECT USING (auth.uid() = host_user_id);

CREATE POLICY "Users read own KYC record"
  ON public.user_kyc_records FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users read own withdrawal requests"
  ON public.host_withdrawal_requests FOR SELECT USING (auth.uid() = host_user_id);

-- ============================================================================
-- ATOMIC SERVER-SIDE FINANCIAL FUNCTIONS
-- ============================================================================
CREATE OR REPLACE FUNCTION public.process_diamond_credit_atomic(
  p_user_id UUID,
  p_package_id UUID,
  p_purchase_token TEXT,
  p_idempotency_key TEXT
) RETURNS BIGINT
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_pkg RECORD;
  v_total_diamonds BIGINT;
  v_new_balance BIGINT;
BEGIN
  IF EXISTS (SELECT 1 FROM public.diamond_purchases WHERE purchase_token = p_purchase_token) THEN
    SELECT diamond_balance INTO v_new_balance FROM public.user_wallets WHERE user_id = p_user_id;
    RETURN COALESCE(v_new_balance, 0);
  END IF;

  SELECT * INTO v_pkg FROM public.diamond_packages WHERE id = p_package_id AND is_active = TRUE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Invalid or inactive diamond package';
  END IF;

  v_total_diamonds := v_pkg.diamond_quantity + v_pkg.bonus_diamonds;

  INSERT INTO public.user_wallets (user_id, diamond_balance, total_purchased_diamonds, bonus_diamonds)
  VALUES (p_user_id, v_total_diamonds, v_pkg.diamond_quantity, v_pkg.bonus_diamonds)
  ON CONFLICT (user_id) DO UPDATE SET
    diamond_balance = public.user_wallets.diamond_balance + v_total_diamonds,
    total_purchased_diamonds = public.user_wallets.total_purchased_diamonds + v_pkg.diamond_quantity,
    bonus_diamonds = public.user_wallets.bonus_diamonds + v_pkg.bonus_diamonds,
    updated_at = now()
  RETURNING diamond_balance INTO v_new_balance;

  INSERT INTO public.diamond_purchases (
    user_id, package_id, product_id, purchase_token, diamond_credited,
    amount_minor, currency_code, verification_status, verified_at
  ) VALUES (
    p_user_id, p_package_id, v_pkg.sku, p_purchase_token, v_total_diamonds,
    v_pkg.price_minor, v_pkg.currency_code, 'verified', now()
  );

  INSERT INTO public.wallet_transactions (
    user_id, idempotency_key, tx_type, diamond_delta, balance_after, reason
  ) VALUES (
    p_user_id, p_idempotency_key, 'diamond_purchase', v_total_diamonds, v_new_balance,
    'Verified purchase of ' || v_pkg.sku
  );

  RETURN v_new_balance;
END;
$$;

-- ============================================================================
-- INITIAL SEED DATA (Packages + Version 1 Rule + DISABLED Providers)
-- ============================================================================
INSERT INTO public.diamond_packages (sku, title, diamond_quantity, bonus_diamonds, currency_code, price_minor, display_order)
VALUES
  ('myvoice_diamonds_100', '100 Diamonds', 100, 0, 'BDT', 12000, 1),
  ('myvoice_diamonds_550', '550 Diamonds', 500, 50, 'BDT', 60000, 2),
  ('myvoice_diamonds_1200', '1,200 Diamonds', 1050, 150, 'BDT', 120000, 3),
  ('myvoice_diamonds_6500', '6,500 Diamonds', 5500, 1000, 'BDT', 600000, 4),
  ('myvoice_diamonds_13500', '13,500 Diamonds', 11000, 2500, 'BDT', 1200000, 5)
ON CONFLICT (sku) DO NOTHING;

INSERT INTO public.payment_providers (code, display_name, provider_type, country_code, supported_currencies, is_enabled, api_status)
VALUES
  ('google_play', 'Google Play Billing', 'in_app_billing', 'BD', ARRAY['BDT','USD','INR','SAR'], FALSE, 'disabled'),
  ('sslcommerz', 'SSLCOMMERZ (Pending Approval)', 'local_gateway', 'BD', ARRAY['BDT'], FALSE, 'disabled'),
  ('shurjopay', 'shurjoPay (Pending Approval)', 'local_gateway', 'BD', ARRAY['BDT'], FALSE, 'disabled'),
  ('bkash_payout', 'bKash Business Payout (Pending Approval)', 'payout', 'BD', ARRAY['BDT'], FALSE, 'disabled'),
  ('nagad_payout', 'Nagad Business Payout (Pending Approval)', 'payout', 'BD', ARRAY['BDT'], FALSE, 'disabled')
ON CONFLICT (code) DO NOTHING;

INSERT INTO public.host_earning_rules (version, currency_code, minor_units_per_diamond, host_commission_bps, agency_commission_bps, is_active)
VALUES (1, 'BDT', 100, 5000, 1000, TRUE)
ON CONFLICT (version) DO NOTHING;
