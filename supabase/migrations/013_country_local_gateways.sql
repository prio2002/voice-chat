-- ============================================================================
-- MyVoice Payment Roadmap — Phase 6: Country-Based Local Gateways
-- 013_country_local_gateways.sql
--
-- Registers country-specific local payment gateways for all 9 target markets.
-- All remain DISABLED until written merchant approval is granted.
-- ============================================================================

INSERT INTO public.payment_providers (
  code, display_name, provider_type, country_code, supported_currencies, is_enabled, api_status, config_public
) VALUES
  ('in_upi_gateway', 'India UPI / Cards (Pending Approval)', 'local_gateway', 'IN', ARRAY['INR'], FALSE, 'disabled', '{"methods": ["UPI", "PhonePe", "Google Pay", "Paytm"]}'::jsonb),
  ('pk_local_gateway', 'Pakistan JazzCash / EasyPaisa (Pending Approval)', 'local_gateway', 'PK', ARRAY['PKR'], FALSE, 'disabled', '{"methods": ["JazzCash", "EasyPaisa", "Bank Card"]}'::jsonb),
  ('id_qris_gateway', 'Indonesia QRIS / GoPay / OVO (Pending Approval)', 'local_gateway', 'ID', ARRAY['IDR'], FALSE, 'disabled', '{"methods": ["QRIS", "GoPay", "OVO", "DANA"]}'::jsonb),
  ('my_fpx_gateway', 'Malaysia FPX / Touch n Go (Pending Approval)', 'local_gateway', 'MY', ARRAY['MYR'], FALSE, 'disabled', '{"methods": ["FPX", "Touch n Go", "GrabPay"]}'::jsonb),
  ('sa_mada_gateway', 'Saudi Arabia Mada / STC Pay (Pending Approval)', 'local_gateway', 'SA', ARRAY['SAR'], FALSE, 'disabled', '{"methods": ["Mada", "STC Pay", "Apple Pay"]}'::jsonb),
  ('af_paystack_gateway', 'Africa Paystack / M-Pesa (Pending Approval)', 'local_gateway', 'NG', ARRAY['NGN', 'KES', 'GHS'], FALSE, 'disabled', '{"methods": ["Paystack", "M-Pesa", "Mobile Money"]}'::jsonb)
ON CONFLICT (code) DO NOTHING;

-- Returns enabled payment gateways for a given user country (plus global providers)
CREATE OR REPLACE FUNCTION public.get_country_payment_methods(p_country_code TEXT)
RETURNS TABLE (
  code TEXT,
  display_name TEXT,
  provider_type TEXT,
  supported_currencies TEXT[],
  is_enabled BOOLEAN,
  config_public JSONB
)
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
  SELECT code, display_name, provider_type, supported_currencies, is_enabled, config_public
  FROM public.payment_providers
  WHERE country_code = UPPER(p_country_code)
     OR country_code = 'GLOBAL'
  ORDER BY is_enabled DESC, code ASC;
$$;
