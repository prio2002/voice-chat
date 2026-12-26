-- ============================================================================
-- Migration 018: FunMela All-in-One Asset Store (Gift, Badge, Level Badge, CP, Vehicle, Frame, Theme, Emoji, Banner, Bubble, Daily Reward)
-- Supports Admin Panel uploads (image/GIF + animation), pricing, VIP gating, and
-- real-time delivery to the FunMela Flutter application.
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.cosmetic_assets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  asset_type TEXT NOT NULL CHECK (asset_type IN ('gift', 'badge', 'level_badge', 'cp', 'vehicle', 'frame', 'theme', 'emoji', 'banner', 'bubble', 'daily_reward')),
  title TEXT NOT NULL,
  sub_category TEXT NOT NULL DEFAULT 'General',
  description TEXT NOT NULL DEFAULT '',
  image_url TEXT NOT NULL,
  animation_url TEXT,
  price_diamonds INTEGER NOT NULL DEFAULT 0 CHECK (price_diamonds >= 0),
  duration_days INTEGER NOT NULL DEFAULT 30 CHECK (duration_days >= 0),
  is_free BOOLEAN NOT NULL DEFAULT FALSE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  vip_level_required TEXT NOT NULL DEFAULT 'None',
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_cosmetic_assets_type_active
  ON public.cosmetic_assets (asset_type, is_active, sort_order);

-- Enable Row Level Security
ALTER TABLE public.cosmetic_assets ENABLE ROW LEVEL SECURITY;

-- Public/authenticated mobile app users can read active cosmetic items
DROP POLICY IF EXISTS "cosmetic_assets_public_read" ON public.cosmetic_assets;
CREATE POLICY "cosmetic_assets_public_read"
  ON public.cosmetic_assets
  FOR SELECT
  USING (is_active = TRUE OR public.has_admin_role(ARRAY['Super Admin', 'Manager', 'Super Admin Assistant']));

-- Only authorized Admins can insert, update, or delete cosmetic assets
DROP POLICY IF EXISTS "cosmetic_assets_admin_write" ON public.cosmetic_assets;
CREATE POLICY "cosmetic_assets_admin_write"
  ON public.cosmetic_assets
  FOR ALL
  USING (public.has_admin_role(ARRAY['Super Admin', 'Manager', 'Super Admin Assistant']))
  WITH CHECK (public.has_admin_role(ARRAY['Super Admin', 'Manager', 'Super Admin Assistant']));

-- Create public Supabase Storage bucket for uploaded Badge/CP/Vehicle/Frame/Theme files
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'cosmetic-assets',
  'cosmetic-assets',
  TRUE,
  15728640, -- 15 MB max per asset
  ARRAY['image/png', 'image/jpeg', 'image/webp', 'image/gif', 'video/webm', 'application/octet-stream']
)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "cosmetic_storage_public_read" ON storage.objects;
CREATE POLICY "cosmetic_storage_public_read"
  ON storage.objects
  FOR SELECT
  USING (bucket_id = 'cosmetic-assets');

DROP POLICY IF EXISTS "cosmetic_storage_admin_upload" ON storage.objects;
CREATE POLICY "cosmetic_storage_admin_upload"
  ON storage.objects
  FOR INSERT
  WITH CHECK (
    bucket_id = 'cosmetic-assets'
    AND public.has_admin_role(ARRAY['Super Admin', 'Manager', 'Super Admin Assistant'])
  );

DROP POLICY IF EXISTS "cosmetic_storage_admin_delete" ON storage.objects;
CREATE POLICY "cosmetic_storage_admin_delete"
  ON storage.objects
  FOR DELETE
  USING (
    bucket_id = 'cosmetic-assets'
    AND public.has_admin_role(ARRAY['Super Admin', 'Manager', 'Super Admin Assistant'])
  );
