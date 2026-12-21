-- ============================================================================
-- MyVoice Payment Roadmap — Phase 1 Completion
-- 011_diamond_debit_and_host_ledger_rpc.sql
--
-- Atomic server-side Diamond debit (prevents negative balances & duplicates)
-- and Host Earnings summary RPC (strictly separated from Diamond Wallet).
-- ============================================================================

CREATE OR REPLACE FUNCTION public.process_diamond_debit_atomic(
  p_user_id UUID,
  p_diamond_amount BIGINT,
  p_tx_type TEXT,
  p_idempotency_key TEXT,
  p_reason TEXT,
  p_reference_id UUID DEFAULT NULL
) RETURNS BIGINT
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_current_balance BIGINT;
  v_new_balance BIGINT;
BEGIN
  IF p_diamond_amount <= 0 THEN
    RAISE EXCEPTION 'Debit amount must be positive';
  END IF;

  -- Idempotency: return existing balance if already processed
  IF EXISTS (SELECT 1 FROM public.wallet_transactions WHERE idempotency_key = p_idempotency_key) THEN
    SELECT diamond_balance INTO v_current_balance
    FROM public.user_wallets
    WHERE user_id = p_user_id;
    RETURN COALESCE(v_current_balance, 0);
  END IF;

  -- Lock user wallet row to prevent concurrent double-spend
  SELECT diamond_balance INTO v_current_balance
  FROM public.user_wallets
  WHERE user_id = p_user_id
  FOR UPDATE;

  IF v_current_balance IS NULL OR v_current_balance < p_diamond_amount THEN
    RAISE EXCEPTION 'Insufficient Diamond balance';
  END IF;

  v_new_balance := v_current_balance - p_diamond_amount;

  UPDATE public.user_wallets
  SET
    diamond_balance = v_new_balance,
    total_spent_diamonds = total_spent_diamonds + p_diamond_amount,
    updated_at = now()
  WHERE user_id = p_user_id;

  INSERT INTO public.wallet_transactions (
    user_id, idempotency_key, tx_type, diamond_delta, balance_after, reference_id, reason
  ) VALUES (
    p_user_id, p_idempotency_key, p_tx_type, -p_diamond_amount, v_new_balance, p_reference_id, p_reason
  );

  RETURN v_new_balance;
END;
$$;

-- Read-only Host Earnings summary (Pending / Available / Withdrawn)
CREATE OR REPLACE FUNCTION public.get_host_earnings_summary(p_host_user_id UUID)
RETURNS TABLE (
  pending_minor BIGINT,
  available_minor BIGINT,
  withdrawn_minor BIGINT
)
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
  SELECT
    COALESCE(SUM(CASE WHEN status = 'pending' THEN amount_minor ELSE 0 END), 0) AS pending_minor,
    COALESCE(SUM(CASE WHEN status = 'available' THEN amount_minor ELSE 0 END), 0) AS available_minor,
    COALESCE(SUM(CASE WHEN status = 'withdrawn' THEN amount_minor ELSE 0 END), 0) AS withdrawn_minor
  FROM public.host_earnings
  WHERE host_user_id = p_host_user_id;
$$;
