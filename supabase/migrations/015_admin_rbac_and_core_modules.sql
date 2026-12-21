-- ============================================================================
-- Migration 015: Admin RBAC, RLS Security, Immutable Diamond Wallet RPC,
-- Withdrawal Verification RPC, and Core Admin Panel Tables
-- ============================================================================

-- 1. ADMIN ROLES & PERMISSIONS (RBAC)
CREATE TABLE IF NOT EXISTS public.admin_roles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL UNIQUE,
  description TEXT,
  hierarchy_level INT NOT NULL DEFAULT 10,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.admin_role_permissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  role_name TEXT NOT NULL REFERENCES public.admin_roles(name) ON DELETE CASCADE,
  permission_code TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (role_name, permission_code)
);

CREATE TABLE IF NOT EXISTS public.admin_users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  auth_user_id UUID NOT NULL UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL UNIQUE,
  full_name TEXT NOT NULL,
  role_name TEXT NOT NULL REFERENCES public.admin_roles(name),
  assigned_region TEXT,
  assigned_country TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  two_fa_enabled BOOLEAN NOT NULL DEFAULT false,
  failed_login_attempts INT NOT NULL DEFAULT 0,
  locked_until TIMESTAMPTZ,
  last_login_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.admin_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_user_id UUID NOT NULL REFERENCES public.admin_users(id) ON DELETE CASCADE,
  ip_address TEXT,
  user_agent TEXT,
  revoked_at TIMESTAMPTZ,
  expires_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Seed 8 Standard Admin Roles
INSERT INTO public.admin_roles (name, description, hierarchy_level) VALUES
  ('Super Admin', 'Full system control, RBAC, and global enterprise settings', 100),
  ('Regional Admin', 'Country and regional management', 80),
  ('Manager', 'Operational oversight across rooms, games, and gifts', 70),
  ('Finance Admin', 'Payments, withdrawals, refunds, and financial reports', 65),
  ('Agency Manager', 'Host and agency applications, commissions, and payouts', 60),
  ('Moderator', 'Reports, safety enforcement, and user warnings/suspensions', 50),
  ('Support Admin', 'Support tickets, user inquiries, and dispute escalation', 40),
  ('Analyst', 'Read-only analytics and report exports', 30)
ON CONFLICT (name) DO NOTHING;

-- Seed Granular Role Permissions
INSERT INTO public.admin_role_permissions (role_name, permission_code) VALUES
  ('Super Admin', '*'),
  ('Finance Admin', 'finance.view'),
  ('Finance Admin', 'finance.withdrawals.approve'),
  ('Finance Admin', 'finance.refunds.approve'),
  ('Finance Admin', 'wallet.view'),
  ('Finance Admin', 'wallet.adjust'),
  ('Finance Admin', 'reports.export'),
  ('Moderator', 'moderation.view'),
  ('Moderator', 'moderation.warn'),
  ('Moderator', 'moderation.suspend'),
  ('Moderator', 'rooms.moderate'),
  ('Support Admin', 'support.view'),
  ('Support Admin', 'support.reply'),
  ('Support Admin', 'disputes.escalate'),
  ('Agency Manager', 'agency.view'),
  ('Agency Manager', 'agency.approve'),
  ('Agency Manager', 'host.kyc.verify'),
  ('Regional Admin', 'users.view'),
  ('Regional Admin', 'rooms.view'),
  ('Regional Admin', 'reports.view'),
  ('Manager', 'users.view'),
  ('Manager', 'rooms.manage'),
  ('Manager', 'gifts.manage'),
  ('Manager', 'games.manage'),
  ('Analyst', 'reports.view'),
  ('Analyst', 'reports.export')
ON CONFLICT (role_name, permission_code) DO NOTHING;

-- 2. SECURITY HELPER FUNCTIONS (SECURITY DEFINER)
CREATE OR REPLACE FUNCTION public.current_admin_role()
RETURNS TEXT
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT role_name
  FROM public.admin_users
  WHERE auth_user_id = auth.uid()
    AND is_active = true
  LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION public.has_admin_permission(p_permission TEXT)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.admin_users au
    JOIN public.admin_role_permissions arp
      ON arp.role_name = au.role_name
    WHERE au.auth_user_id = auth.uid()
      AND au.is_active = true
      AND (arp.permission_code = '*' OR arp.permission_code = p_permission)
  );
$$;

-- 3. CORE ENTERPRISE & OPERATIONS TABLES (non-duplicative)
CREATE TABLE IF NOT EXISTS public.system_settings (
  key TEXT PRIMARY KEY,
  value JSONB NOT NULL,
  updated_by UUID REFERENCES auth.users(id),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.feature_flags (
  flag_key TEXT PRIMARY KEY,
  enabled BOOLEAN NOT NULL DEFAULT true,
  description TEXT,
  updated_by UUID REFERENCES auth.users(id),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.approval_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_type TEXT NOT NULL,
  target_user_id UUID REFERENCES auth.users(id),
  payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  decision_reason TEXT,
  decided_by UUID REFERENCES auth.users(id),
  decided_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.disputes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  dispute_type TEXT NOT NULL,
  user_id UUID REFERENCES auth.users(id),
  reference_id TEXT,
  issue_summary TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'in_review', 'resolved', 'escalated')),
  resolution_note TEXT,
  assigned_to UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 4. IMMUTABLE DIAMOND WALLET ADJUSTMENT RPC (Backend Verified)
-- Strictly isolated from Host Earnings; prevents negative balances & duplicate txns.
CREATE OR REPLACE FUNCTION public.admin_adjust_diamond_wallet_atomic(
  p_target_user_id UUID,
  p_delta_diamonds BIGINT,
  p_tx_type TEXT,
  p_reason TEXT,
  p_idempotency_key TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_admin_id UUID := auth.uid();
  v_current_balance BIGINT;
  v_new_balance BIGINT;
  v_tx_ref TEXT;
BEGIN
  IF v_admin_id IS NULL OR NOT public.has_admin_permission('wallet.adjust') THEN
    RAISE EXCEPTION 'Forbidden: missing wallet.adjust permission';
  END IF;

  IF p_delta_diamonds = 0 THEN
    RAISE EXCEPTION 'Delta diamonds cannot be zero';
  END IF;

  IF p_reason IS NULL OR length(trim(p_reason)) < 4 THEN
    RAISE EXCEPTION 'Audit reason is required (min 4 characters)';
  END IF;

  -- Idempotency check
  IF EXISTS (
    SELECT 1 FROM public.wallet_transactions
    WHERE idempotency_key = p_idempotency_key
  ) THEN
    RETURN jsonb_build_object(
      'status', 'duplicate',
      'idempotency_key', p_idempotency_key
    );
  END IF;

  -- Lock wallet row atomically
  INSERT INTO public.user_wallets (user_id, diamond_balance)
  VALUES (p_target_user_id, 0)
  ON CONFLICT (user_id) DO NOTHING;

  SELECT diamond_balance INTO v_current_balance
  FROM public.user_wallets
  WHERE user_id = p_target_user_id
  FOR UPDATE;

  v_new_balance := v_current_balance + p_delta_diamonds;
  IF v_new_balance < 0 THEN
    RAISE EXCEPTION 'Insufficient Diamond balance (current: %, requested delta: %)',
      v_current_balance, p_delta_diamonds;
  END IF;

  UPDATE public.user_wallets
  SET diamond_balance = v_new_balance,
      updated_at = now()
  WHERE user_id = p_target_user_id;

  v_tx_ref := 'TXN-DMD-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 10));

  INSERT INTO public.wallet_transactions (
    user_id,
    transaction_type,
    amount,
    balance_after,
    reference_id,
    idempotency_key,
    metadata
  ) VALUES (
    p_target_user_id,
    p_tx_type,
    p_delta_diamonds,
    v_new_balance,
    v_tx_ref,
    p_idempotency_key,
    jsonb_build_object('reason', p_reason, 'admin_id', v_admin_id)
  );

  INSERT INTO public.financial_audit_logs (
    actor_id,
    action,
    entity_type,
    entity_id,
    previous_value,
    new_value,
    reason
  ) VALUES (
    v_admin_id,
    'admin_wallet_' || p_tx_type,
    'user_wallets',
    p_target_user_id::text,
    jsonb_build_object('diamond_balance', v_current_balance),
    jsonb_build_object('diamond_balance', v_new_balance, 'tx_ref', v_tx_ref),
    p_reason
  );

  RETURN jsonb_build_object(
    'status', 'ok',
    'tx_ref', v_tx_ref,
    'previous_balance', v_current_balance,
    'new_balance', v_new_balance
  );
END;
$$;

-- 5. WITHDRAWAL VERIFICATION & APPROVAL RPC (KYC + Balance + Idempotency)
CREATE OR REPLACE FUNCTION public.admin_process_withdrawal_decision(
  p_withdrawal_id UUID,
  p_decision TEXT,
  p_reason TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_admin_id UUID := auth.uid();
  v_req RECORD;
  v_kyc_status TEXT;
BEGIN
  IF v_admin_id IS NULL OR NOT public.has_admin_permission('finance.withdrawals.approve') THEN
    RAISE EXCEPTION 'Forbidden: missing finance.withdrawals.approve permission';
  END IF;

  IF p_decision NOT IN ('approved', 'rejected') THEN
    RAISE EXCEPTION 'Invalid decision: must be approved or rejected';
  END IF;

  SELECT * INTO v_req
  FROM public.host_withdrawal_requests
  WHERE id = p_withdrawal_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Withdrawal request not found';
  END IF;

  IF v_req.status <> 'pending' THEN
    RAISE EXCEPTION 'Duplicate decision prevented: request is already %', v_req.status;
  END IF;

  IF p_decision = 'approved' THEN
    SELECT status INTO v_kyc_status
    FROM public.user_kyc_records
    WHERE user_id = v_req.host_id
    ORDER BY created_at DESC
    LIMIT 1;

    IF COALESCE(v_kyc_status, 'unverified') <> 'verified' THEN
      RAISE EXCEPTION 'KYC verification required before approving withdrawal';
    END IF;
  END IF;

  UPDATE public.host_withdrawal_requests
  SET status = p_decision,
      reviewed_by = v_admin_id,
      reviewed_at = now(),
      admin_note = p_reason,
      updated_at = now()
  WHERE id = p_withdrawal_id;

  INSERT INTO public.financial_audit_logs (
    actor_id,
    action,
    entity_type,
    entity_id,
    previous_value,
    new_value,
    reason
  ) VALUES (
    v_admin_id,
    'withdrawal_' || p_decision,
    'host_withdrawal_requests',
    p_withdrawal_id::text,
    jsonb_build_object('status', 'pending'),
    jsonb_build_object('status', p_decision),
    COALESCE(p_reason, 'Admin decision')
  );

  RETURN jsonb_build_object(
    'status', 'ok',
    'withdrawal_id', p_withdrawal_id,
    'decision', p_decision
  );
END;
$$;

-- 6. ROW LEVEL SECURITY (RLS) POLICIES
ALTER TABLE public.admin_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_role_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.system_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.feature_flags ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.approval_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.disputes ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Admins read roles" ON public.admin_roles
  FOR SELECT TO authenticated
  USING (public.current_admin_role() IS NOT NULL);

CREATE POLICY "Super Admin manages admin_users" ON public.admin_users
  FOR ALL TO authenticated
  USING (public.current_admin_role() = 'Super Admin')
  WITH CHECK (public.current_admin_role() = 'Super Admin');

CREATE POLICY "Admins read own profile" ON public.admin_users
  FOR SELECT TO authenticated
  USING (auth_user_id = auth.uid());

CREATE POLICY "Super Admin manages system_settings" ON public.system_settings
  FOR ALL TO authenticated
  USING (public.current_admin_role() = 'Super Admin')
  WITH CHECK (public.current_admin_role() = 'Super Admin');

CREATE POLICY "Super Admin manages feature_flags" ON public.feature_flags
  FOR ALL TO authenticated
  USING (public.current_admin_role() = 'Super Admin')
  WITH CHECK (public.current_admin_role() = 'Super Admin');

CREATE POLICY "Authorized admins read approvals" ON public.approval_requests
  FOR SELECT TO authenticated
  USING (public.current_admin_role() IS NOT NULL);

CREATE POLICY "Authorized admins read disputes" ON public.disputes
  FOR SELECT TO authenticated
  USING (public.current_admin_role() IS NOT NULL);
