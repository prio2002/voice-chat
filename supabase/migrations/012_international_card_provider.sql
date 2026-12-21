-- ============================================================================
-- MyVoice Payment Roadmap — Phase 5: International Card Payments
-- 012_international_card_provider.sql
--
-- Registers the provider-independent International Card processor
-- (Visa / Mastercard / Amex) with multi-currency support.
-- Remains DISABLED until merchant approval & server-side secrets are configured.
-- ============================================================================

INSERT INTO public.payment_providers (
  code,
  display_name,
  provider_type,
  country_code,
  supported_currencies,
  is_enabled,
  api_status,
  config_public
) VALUES (
  'international_cards',
  'International Debit & Credit Cards (Pending Approval)',
  'local_gateway',
  'GLOBAL',
  ARRAY['USD', 'BDT', 'INR', 'PKR', 'IDR', 'SAR', 'MYR', 'NGN', 'KES', 'GHS'],
  FALSE,
  'disabled',
  '{"card_networks": ["Visa", "Mastercard", "Amex"], "requires_3ds": true}'::jsonb
)
ON CONFLICT (code) DO NOTHING;
