-- ============================================================================
-- Migration 017: Financial Database Function Suite
-- Strict separation of User Diamond Wallet vs Host Cash Earnings.
-- ============================================================================

-- 1. Get User Diamond Wallet Balance (Owner or Finance Admin only)
CREATE OR REPLACE FUNCTION public.get_wallet_balance(p_user_id UUID)
RETURNS BIGINT
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_balance BIGINT;
BEGIN
  IF auth.uid() <> p_user_id AND NOT public.can_access_financial_data() THEN
    RAISE EXCEPTION 'Forbidden: cannot view another user wallet';
  END IF;

  SELECT COALESCE(diamond_balance, 0) INTO v_balance
  FROM public.user_wallets
  WHERE user_id = p_user_id;

  RETURN COALESCE(v_balance, 0);
END;
$$;

-- 2. Credit Diamonds (wraps atomic ledger RPC)
CREATE OR REPLACE FUNCTION public.credit_diamonds(
  p_user_id UUID,
  p_amount BIGINT,
  p_reason TEXT,
  p_idempotency_key TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF p_amount <= 0 THEN
    RAISE EXCEPTION 'Credit amount must be positive';
  END IF;
  RETURN public.admin_adjust_diamond_wallet_atomic(
    p_user_id, p_amount, 'credit', p_reason, p_idempotency_key
  );
END;
$$;

-- 3. Debit Diamonds (prevents negative balances)
CREATE OR REPLACE FUNCTION public.debit_diamonds(
  p_user_id UUID,
  p_amount BIGINT,
  p_reason TEXT,
  p_idempotency_key TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF p_amount <= 0 THEN
    RAISE EXCEPTION 'Debit amount must be positive';
  END IF;
  RETURN public.admin_adjust_diamond_wallet_atomic(
    p_user_id, -p_amount, 'debit', p_reason, p_idempotency_key
  );
END;
$$;

-- 4. Refund Diamonds
CREATE OR REPLACE FUNCTION public.refund_diamonds(
  p_user_id UUID,
  p_amount BIGINT,
  p_reason TEXT,
  p_idempotency_key TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF p_amount <= 0 THEN
    RAISE EXCEPTION 'Refund amount must be positive';
  END IF;
  RETURN public.admin_adjust_diamond_wallet_atomic(
    p_user_id, p_amount, 'refund', p_reason, p_idempotency_key
  );
END;
$$;

-- 5. Two-Person Wallet Adjustment Workflow
CREATE OR REPLACE FUNCTION public.create_wallet_adjustment(
  p_target_user_id UUID,
  p_delta_diamonds BIGINT,
  p_reason TEXT
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_id UUID;
BEGIN
  IF NOT public.has_permission('wallet.adjust') THEN
    RAISE EXCEPTION 'Forbidden: missing wallet.adjust permission';
  END IF;

  INSERT INTO public.wallet_adjustment_requests (
    target_user_id, delta_diamonds, reason, requested_by
  ) VALUES (
    p_target_user_id, p_delta_diamonds, p_reason, auth.uid()
  )
  RETURNING id INTO v_id;

  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.approve_wallet_adjustment(
  p_request_id UUID,
  p_approve BOOLEAN,
  p_note TEXT DEFAULT ''
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_req RECORD;
  v_result JSONB;
BEGIN
  IF NOT public.has_admin_role('Super Admin') AND NOT public.has_admin_role('Finance Admin') THEN
    RAISE EXCEPTION 'Forbidden: only Super Admin or Finance Admin may approve adjustments';
  END IF;

  SELECT * INTO v_req
  FROM public.wallet_adjustment_requests
  WHERE id = p_request_id
  FOR UPDATE;

  IF NOT FOUND OR v_req.status <> 'pending' THEN
    RAISE EXCEPTION 'Adjustment request not found or already processed';
  END IF;

  -- Two-person control: requester cannot approve their own adjustment
  IF v_req.requested_by = auth.uid() AND NOT public.has_admin_role('Super Admin') THEN
    RAISE EXCEPTION 'Two-person approval required: cannot approve your own request';
  END IF;

  IF NOT p_approve THEN
    UPDATE public.wallet_adjustment_requests
    SET status = 'rejected', approved_by = auth.uid(), decided_at = now()
    WHERE id = p_request_id;
    RETURN jsonb_build_object('status', 'rejected', 'request_id', p_request_id);
  END IF;

  v_result := public.admin_adjust_diamond_wallet_atomic(
    v_req.target_user_id,
    v_req.delta_diamonds,
    CASE WHEN v_req.delta_diamonds > 0 THEN 'credit' ELSE 'debit' END,
    v_req.reason || CASE WHEN length(p_note) > 0 THEN ' | ' || p_note ELSE '' END,
    'adj-' || p_request_id::text
  );

  UPDATE public.wallet_adjustment_requests
  SET status = 'approved',
      approved_by = auth.uid(),
      decided_at = now(),
      tx_ref = v_result->>'tx_ref'
  WHERE id = p_request_id;

  RETURN v_result;
END;
$$;

-- 6. Agency Commission Calculator (Integer Minor Units)
CREATE OR REPLACE FUNCTION public.calculate_agency_commission(
  p_host_earning_minor_units BIGINT,
  p_commission_percent NUMERIC
)
RETURNS BIGINT
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT FLOOR((p_host_earning_minor_units::numeric * p_commission_percent) / 100.0)::bigint;
$$;
