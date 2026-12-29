import { isSupabaseConfigured, supabase } from '../lib/supabase';

export type CosmeticAssetType =
  | 'gift'
  | 'badge'
  | 'level_badge'
  | 'cp'
  | 'vehicle'
  | 'frame'
  | 'theme'
  | 'emoji'
  | 'banner'
  | 'bubble'
  | 'daily_reward';

export interface CosmeticAssetItem {
  id: string;
  assetType: CosmeticAssetType;
  title: string;
  subCategory: string;
  description: string;
  imageUrl: string;
  animationUrl?: string;
  priceDiamonds: number;
  durationDays: number; // 0 = Permanent
  isFree: boolean;
  isActive: boolean;
  vipLevelRequired: string;
  createdAt: string;
}

const LOCAL_STORAGE_KEY = 'funmela_admin_cosmetic_assets_v1';

const INITIAL_CATALOG: CosmeticAssetItem[] = [
  {
    id: 'asset-gift-1',
    assetType: 'gift',
    title: 'Royal Golden Dragon Gift',
    subCategory: 'Animated Gift',
    description: 'Full-screen animated luxury gift with GIF/SVGA effect',
    imageUrl: './logo.png',
    priceDiamonds: 5000,
    durationDays: 0,
    isFree: false,
    isActive: true,
    vipLevelRequired: 'None',
    createdAt: '2026-12-26',
  },
  {
    id: 'asset-badge-1',
    assetType: 'badge',
    title: 'SVIP10 অনারেবল ব্যাজ',
    subCategory: 'অর্জন (Achievement)',
    description: 'SVIP10 Honor winged golden emblem',
    imageUrl: './logo.png',
    priceDiamonds: 0,
    durationDays: 0,
    isFree: false,
    isActive: true,
    vipLevelRequired: 'SVIP10',
    createdAt: '2026-12-26',
  },
  {
    id: 'asset-badge-2',
    assetType: 'badge',
    title: 'আই লাভ Fun Star',
    subCategory: 'একটিভ (Active)',
    description: 'Daily active check-in badge',
    imageUrl: './logo.png',
    priceDiamonds: 0,
    durationDays: 0,
    isFree: true,
    isActive: true,
    vipLevelRequired: 'None',
    createdAt: '2026-12-26',
  },
  {
    id: 'asset-level-1',
    assetType: 'level_badge',
    title: 'Wealth Level 10 — Royal Crest',
    subCategory: 'Wealth Level (Lv.1–100)',
    description: 'Unlocked at 10,000 Diamond Recharge / Wealth EXP',
    imageUrl: './logo.png',
    priceDiamonds: 10000,
    durationDays: 0,
    isFree: false,
    isActive: true,
    vipLevelRequired: 'None',
    createdAt: '2026-12-26',
  },
  {
    id: 'asset-level-2',
    assetType: 'level_badge',
    title: 'Charm Level 20 — Star Host Crest',
    subCategory: 'Charm Level (Lv.1–100)',
    description: 'Unlocked by receiving 25,000 Gift Charm EXP',
    imageUrl: './logo.png',
    priceDiamonds: 25000,
    durationDays: 0,
    isFree: false,
    isActive: true,
    vipLevelRequired: 'None',
    createdAt: '2026-12-26',
  },
  {
    id: 'asset-cp-1',
    assetType: 'cp',
    title: 'Royal Golden Couple Ring',
    subCategory: 'CP Ring',
    description: 'Animated golden heart ring for CP partners',
    imageUrl: './logo.png',
    priceDiamonds: 5000,
    durationDays: 30,
    isFree: false,
    isActive: true,
    vipLevelRequired: 'None',
    createdAt: '2026-12-26',
  },
  {
    id: 'asset-vehicle-1',
    assetType: 'vehicle',
    title: 'Cyber Sports Car',
    subCategory: 'Super Car',
    description: '3D neon sports car entrance animation',
    imageUrl: './logo.png',
    priceDiamonds: 15000,
    durationDays: 30,
    isFree: false,
    isActive: true,
    vipLevelRequired: 'VIP',
    createdAt: '2026-12-26',
  },
  {
    id: 'asset-frame-1',
    assetType: 'frame',
    title: 'Royal Gold Crown Frame',
    subCategory: 'Royal Gold',
    description: 'Glowing metallic gold avatar ring frame',
    imageUrl: './logo.png',
    priceDiamonds: 5000,
    durationDays: 30,
    isFree: false,
    isActive: true,
    vipLevelRequired: 'None',
    createdAt: '2026-12-26',
  },
  {
    id: 'asset-theme-1',
    assetType: 'theme',
    title: 'Royal Amethyst Stage Theme',
    subCategory: 'Royal Night',
    description: 'Animated concert spotlight voice room wallpaper',
    imageUrl: './logo.png',
    priceDiamonds: 2500,
    durationDays: 30,
    isFree: false,
    isActive: true,
    vipLevelRequired: 'None',
    createdAt: '2026-12-26',
  },
  {
    id: 'asset-emoji-1',
    assetType: 'emoji',
    title: 'Party Laugh Reaction',
    subCategory: 'Animated Emoji',
    description: 'Animated voice room mic seat laugh reaction emoji',
    imageUrl: './logo.png',
    priceDiamonds: 0,
    durationDays: 0,
    isFree: true,
    isActive: true,
    vipLevelRequired: 'None',
    createdAt: '2026-12-26',
  },
  {
    id: 'asset-banner-1',
    assetType: 'banner',
    title: 'Fun Star Grand Festival Promo',
    subCategory: 'Home Top Banner',
    description: 'Home screen top promotional carousel banner controlled by Admin',
    imageUrl: './logo.png',
    priceDiamonds: 0,
    durationDays: 7,
    isFree: true,
    isActive: true,
    vipLevelRequired: 'None',
    createdAt: '2026-12-26',
  },
  {
    id: 'asset-bubble-1',
    assetType: 'bubble',
    title: 'Neon Galaxy Chat Bubble',
    subCategory: 'VIP Chat Bubble',
    description: 'Glowing animated message bubble inside Voice Rooms',
    imageUrl: './logo.png',
    priceDiamonds: 1200,
    durationDays: 30,
    isFree: false,
    isActive: true,
    vipLevelRequired: 'VIP',
    createdAt: '2026-12-26',
  },
  {
    id: 'asset-daily-1',
    assetType: 'daily_reward',
    title: 'Day 7 Royal Mystery Box',
    subCategory: 'Day 7 Grand Reward',
    description: '7-day login streak reward item shown in the daily popup',
    imageUrl: './logo.png',
    priceDiamonds: 500,
    durationDays: 7,
    isFree: true,
    isActive: true,
    vipLevelRequired: 'None',
    createdAt: '2026-12-26',
  },
];

function readFileAsDataUrl(file: File): Promise<string> {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => resolve(String(reader.result ?? ''));
    reader.onerror = () => reject(new Error('Failed to read selected file'));
    reader.readAsDataURL(file);
  });
}

function loadLocal(): CosmeticAssetItem[] {
  try {
    const raw = localStorage.getItem(LOCAL_STORAGE_KEY);
    if (!raw) return INITIAL_CATALOG;
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed : INITIAL_CATALOG;
  } catch {
    return INITIAL_CATALOG;
  }
}

function saveLocal(items: CosmeticAssetItem[]): void {
  try {
    localStorage.setItem(LOCAL_STORAGE_KEY, JSON.stringify(items));
  } catch {
    // Ignore localStorage quota errors for large previews
  }
}

export async function listCosmeticAssets(): Promise<CosmeticAssetItem[]> {
  if (isSupabaseConfigured && supabase) {
    try {
      const { data, error } = await supabase
        .from('cosmetic_assets')
        .select('*')
        .order('created_at', { ascending: false });
      if (!error && data) {
        return data.map((row) => ({
          id: String(row.id),
          assetType: row.asset_type as CosmeticAssetType,
          title: String(row.title),
          subCategory: String(row.sub_category ?? 'General'),
          description: String(row.description ?? ''),
          imageUrl: String(row.image_url ?? ''),
          animationUrl: row.animation_url ? String(row.animation_url) : undefined,
          priceDiamonds: Number(row.price_diamonds ?? 0),
          durationDays: Number(row.duration_days ?? 30),
          isFree: Boolean(row.is_free),
          isActive: Boolean(row.is_active),
          vipLevelRequired: String(row.vip_level_required ?? 'None'),
          createdAt: String(row.created_at ?? '').slice(0, 10),
        }));
      }
    } catch {
      // Fall through to local catalog
    }
  }
  return loadLocal();
}

export async function uploadAssetFile(
  file: File,
  assetType: CosmeticAssetType
): Promise<string> {
  if (isSupabaseConfigured && supabase) {
    const ext = file.name.split('.').pop() || 'png';
    const path = `${assetType}/${Date.now()}_${Math.random().toString(36).slice(2, 8)}.${ext}`;
    const { error } = await supabase.storage
      .from('cosmetic-assets')
      .upload(path, file, { upsert: true });
    if (!error) {
      const { data } = supabase.storage.from('cosmetic-assets').getPublicUrl(path);
      return data.publicUrl;
    }
  }
  return readFileAsDataUrl(file);
}

export async function createCosmeticAsset(
  input: Omit<CosmeticAssetItem, 'id' | 'createdAt'>
): Promise<CosmeticAssetItem> {
  const today = new Date().toISOString().slice(0, 10);

  if (isSupabaseConfigured && supabase) {
    try {
      const { data, error } = await supabase
        .from('cosmetic_assets')
        .insert({
          asset_type: input.assetType,
          title: input.title,
          sub_category: input.subCategory,
          description: input.description,
          image_url: input.imageUrl,
          animation_url: input.animationUrl ?? null,
          price_diamonds: input.isFree ? 0 : input.priceDiamonds,
          duration_days: input.durationDays,
          is_free: input.isFree,
          is_active: input.isActive,
          vip_level_required: input.vipLevelRequired,
        })
        .select()
        .single();
      if (!error && data) {
        return {
          ...input,
          id: String(data.id),
          priceDiamonds: input.isFree ? 0 : input.priceDiamonds,
          createdAt: today,
        };
      }
    } catch {
      // Fallback to local save
    }
  }

  const created: CosmeticAssetItem = {
    ...input,
    id: `asset-${input.assetType}-${Date.now()}`,
    priceDiamonds: input.isFree ? 0 : input.priceDiamonds,
    createdAt: today,
  };
  const all = [created, ...loadLocal()];
  saveLocal(all);
  return created;
}

export async function toggleCosmeticAssetActive(
  id: string,
  nextActive: boolean
): Promise<void> {
  if (isSupabaseConfigured && supabase) {
    try {
      await supabase
        .from('cosmetic_assets')
        .update({ is_active: nextActive, updated_at: new Date().toISOString() })
        .eq('id', id);
      return;
    } catch {
      // Fallback
    }
  }
  const all = loadLocal().map((item) =>
    item.id === id ? { ...item, isActive: nextActive } : item
  );
  saveLocal(all);
}

export async function updateCosmeticAsset(
  id: string,
  updates: Partial<Omit<CosmeticAssetItem, 'id' | 'createdAt'>>
): Promise<CosmeticAssetItem | null> {
  const normalizedPrice = updates.isFree
    ? 0
    : updates.priceDiamonds !== undefined
      ? Math.max(0, updates.priceDiamonds)
      : undefined;

  if (isSupabaseConfigured && supabase) {
    try {
      const payload: Record<string, unknown> = {
        updated_at: new Date().toISOString(),
      };
      if (updates.title !== undefined) payload.title = updates.title;
      if (updates.subCategory !== undefined) payload.sub_category = updates.subCategory;
      if (updates.description !== undefined) payload.description = updates.description;
      if (updates.imageUrl !== undefined) payload.image_url = updates.imageUrl;
      if (updates.animationUrl !== undefined) payload.animation_url = updates.animationUrl;
      if (normalizedPrice !== undefined) payload.price_diamonds = normalizedPrice;
      if (updates.durationDays !== undefined) payload.duration_days = updates.durationDays;
      if (updates.isFree !== undefined) payload.is_free = updates.isFree;
      if (updates.isActive !== undefined) payload.is_active = updates.isActive;
      if (updates.vipLevelRequired !== undefined)
        payload.vip_level_required = updates.vipLevelRequired;

      await supabase.from('cosmetic_assets').update(payload).eq('id', id);
    } catch {
      // Fallback to local update below
    }
  }

  let updatedItem: CosmeticAssetItem | null = null;
  const all = loadLocal().map((item) => {
    if (item.id !== id) return item;
    updatedItem = {
      ...item,
      ...updates,
      priceDiamonds:
        normalizedPrice !== undefined ? normalizedPrice : item.priceDiamonds,
    };
    return updatedItem;
  });
  saveLocal(all);
  return updatedItem;
}

export async function deleteCosmeticAsset(id: string): Promise<void> {
  if (isSupabaseConfigured && supabase) {
    try {
      await supabase.from('cosmetic_assets').delete().eq('id', id);
      return;
    } catch {
      // Fallback
    }
  }
  const all = loadLocal().filter((item) => item.id !== id);
  saveLocal(all);
}
