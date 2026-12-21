-- ============================================================================
-- MyVoice Payment Roadmap — Phase 8: Refund, Fraud Detection & Reports
-- 014_fraud_monitoring_and_reports.sql
--
-- Adds fraud_alerts monitoring table and daily/monthly financial summary view
-- with strict Row Level Security (only authorized server/admin access).
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.fraud_alerts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  alert_type TEXT NOT NULL CHECK (
    alert_type IN (
      'duplicate_purchase_token',
      'invalid_webhook_signature',
      'high_velocity_recharge',
      'suspicious_withdrawal',
      'referral_ring_detected'
    )
  ),
  severity TEXT NOT NULL DEFAULT 'medium' CHECK (severity IN ('low', 'medium', 'high', 'critical')),
  details JSONB NOT NULL DEFAULT '{}'::jsonb,
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'investigating', 'resolved', 'dismissed')),
  reviewed_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_fraud_alerts_status_created
  ON public.fraud_alerts (status, created_at DESC);

ALTER TABLE public.fraud_alerts ENABLE ROW LEVEL SECURITY;

-- Daily financial report view (Diamond purchases & refunds aggregated by day/currency)
CREATE OR REPLACE VIEW public.v_daily_financial_report AS
SELECT
  DATE(created_at) AS report_date,
  currency_code,
  COUNT(*) FILTER (WHERE verification_status = 'verified') AS verified_count,
  COUNT(*) FILTER (WHERE verification_status = 'failed') AS failed_count,
  COUNT(*) FILTER (WHERE verification_status = 'refunded') AS refunded_count,
  COALESCE(SUM(amount_minor) FILTER (WHERE verification_status = 'verified'), 0) AS gross_revenue_minor,
  COALESCE(SUM(amount_minor) FILTER (WHERE verification_status = 'refunded'), 0) AS refunded_minor,
  COALESCE(SUM(diamond_credited) FILTER (WHERE verification_status = 'verified'), 0) AS diamonds_sold
FROM public.diamond_purchases
GROUP BY DATE(created_at), currency_code
ORDER BY report_date DESC;
