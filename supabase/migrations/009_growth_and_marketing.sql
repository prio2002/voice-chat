-- ============================================================================
-- MyVoice Global Growth & Marketing Management Migration
-- 009_growth_and_marketing.sql
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.marketing_campaigns (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  channel TEXT NOT NULL, -- organic, google_ads, meta_ads, tiktok, influencer
  target_country TEXT NOT NULL DEFAULT 'BD',
  target_language TEXT NOT NULL DEFAULT 'bn',
  budget_minor BIGINT NOT NULL DEFAULT 0 CHECK (budget_minor >= 0),
  currency_code TEXT NOT NULL DEFAULT 'BDT',
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'active', 'paused', 'completed')),
  created_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.install_attributions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  campaign_id UUID REFERENCES public.marketing_campaigns(id) ON DELETE SET NULL,
  source TEXT NOT NULL DEFAULT 'organic', -- organic, paid, referral, influencer
  country_code TEXT NOT NULL DEFAULT 'BD',
  installed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_install_attr_country_date
  ON public.install_attributions (country_code, installed_at DESC);

CREATE TABLE IF NOT EXISTS public.referral_codes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
  code TEXT NOT NULL UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.referral_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  referrer_user_id UUID NOT NULL REFERENCES auth.users(id),
  referred_user_id UUID NOT NULL UNIQUE REFERENCES auth.users(id),
  referral_code TEXT NOT NULL,
  reward_diamonds INTEGER NOT NULL DEFAULT 50 CHECK (reward_diamonds >= 0),
  fraud_risk_score INTEGER NOT NULL DEFAULT 0 CHECK (fraud_risk_score BETWEEN 0 AND 100),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'flagged')),
  reviewed_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (referrer_user_id <> referred_user_id)
);

CREATE TABLE IF NOT EXISTS public.host_applications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  country_code TEXT NOT NULL DEFAULT 'BD',
  language_code TEXT NOT NULL DEFAULT 'bn',
  agency_name TEXT,
  experience_note TEXT,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  reviewed_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.influencers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  social_url TEXT NOT NULL,
  platform TEXT NOT NULL DEFAULT 'YouTube',
  country_code TEXT NOT NULL DEFAULT 'BD',
  language_code TEXT NOT NULL DEFAULT 'bn',
  promo_code TEXT NOT NULL UNIQUE,
  campaign_id UUID REFERENCES public.marketing_campaigns(id) ON DELETE SET NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.retention_snapshots (
  snapshot_date DATE NOT NULL,
  country_code TEXT NOT NULL DEFAULT 'ALL',
  dau INTEGER NOT NULL DEFAULT 0,
  wau INTEGER NOT NULL DEFAULT 0,
  mau INTEGER NOT NULL DEFAULT 0,
  d1_retention_pct NUMERIC(5,2) NOT NULL DEFAULT 0,
  d7_retention_pct NUMERIC(5,2) NOT NULL DEFAULT 0,
  d30_retention_pct NUMERIC(5,2) NOT NULL DEFAULT 0,
  uninstalls INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (snapshot_date, country_code)
);

CREATE TABLE IF NOT EXISTS public.marketing_audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_user_id UUID NOT NULL REFERENCES auth.users(id),
  action TEXT NOT NULL,
  target_table TEXT NOT NULL,
  target_id UUID,
  reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.marketing_campaigns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.install_attributions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.referral_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.referral_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.host_applications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.influencers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.retention_snapshots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.marketing_audit_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users read own referral code"
  ON public.referral_codes FOR SELECT USING (auth.uid() = user_id);
