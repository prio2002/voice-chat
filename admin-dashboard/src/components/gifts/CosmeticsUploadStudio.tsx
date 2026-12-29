import { useEffect, useRef, useState, type FormEvent } from 'react';
import {
  Award,
  Calendar,
  Car,
  CheckCircle2,
  CircleDashed,
  Edit3,
  Gift,
  Heart,
  Image as ImageIcon,
  Megaphone,
  MessageSquare,
  Palette,
  Plus,
  Search,
  Smile,
  Sparkles,
  Trash2,
  Trophy,
  UploadCloud,
  X,
} from 'lucide-react';
import { isSupabaseConfigured } from '../../lib/supabase';
import {
  createCosmeticAsset,
  deleteCosmeticAsset,
  listCosmeticAssets,
  toggleCosmeticAssetActive,
  updateCosmeticAsset,
  uploadAssetFile,
  type CosmeticAssetItem,
  type CosmeticAssetType,
} from '../../services/cosmeticAssetsService';

const ASSET_TABS: {
  id: CosmeticAssetType;
  label: string;
  bnLabel: string;
  icon: typeof Award;
  color: string;
  subCategories: string[];
}[] = [
  {
    id: 'gift',
    label: 'Gifts',
    bnLabel: 'গিফট / GIF',
    icon: Gift,
    color: 'from-[#E11D48] to-[#9333EA]',
    subCategories: [
      'Popular Gift',
      'Animated Gift (GIF/SVGA)',
      'Luxury / SVIP',
      'CP Gift',
      'Event Gift',
    ],
  },
  {
    id: 'badge',
    label: 'Badges',
    bnLabel: 'ব্যাজ',
    icon: Award,
    color: 'from-[#F59E0B] to-[#D97706]',
    subCategories: [
      'অর্জন (Achievement)',
      'ইভেন্ট (Event)',
      'গিফট (Gift)',
      'একটিভ (Active)',
    ],
  },
  {
    id: 'level_badge',
    label: 'Level Badges',
    bnLabel: 'লেভেল ব্যাজ',
    icon: Trophy,
    color: 'from-[#059669] to-[#0D9488]',
    subCategories: [
      'Wealth Level (Lv.1–100)',
      'Charm Level (Lv.1–100)',
      'Host Level Badge',
      'Room Level Badge',
      'VIP / SVIP Level Badge',
    ],
  },
  {
    id: 'cp',
    label: 'CP Items',
    bnLabel: 'সিপি',
    icon: Heart,
    color: 'from-[#EC4899] to-[#DB2777]',
    subCategories: ['CP Ring', 'CP Frame', 'CP Badge', 'Couple Effect'],
  },
  {
    id: 'vehicle',
    label: 'Vehicles',
    bnLabel: 'যানবাহন / রাইড',
    icon: Car,
    color: 'from-[#2563EB] to-[#06B6D4]',
    subCategories: ['Super Car', 'Sky Ride', 'Street Bike', 'Ocean Yacht', 'Mythic'],
  },
  {
    id: 'frame',
    label: 'Profile Frames',
    bnLabel: 'প্রোফাইল ফ্রেম',
    icon: CircleDashed,
    color: 'from-[#7138F5] to-[#A855F7]',
    subCategories: [
      'Royal Gold Frame',
      'SVIP Profile Frame',
      'Aurora Halo Frame',
      'CP Couple Frame',
      'Animated GIF Frame',
      'Free Profile Frame',
    ],
  },
  {
    id: 'theme',
    label: 'Room Themes',
    bnLabel: 'থিম / ওয়ালপেপার',
    icon: Palette,
    color: 'from-[#10B981] to-[#059669]',
    subCategories: [
      'Royal Night',
      'Party Stage',
      'Music Lounge',
      'Romantic',
      'Free Wallpaper',
    ],
  },
  {
    id: 'emoji',
    label: 'Emojis',
    bnLabel: 'ইমোজি / স্টিকার',
    icon: Smile,
    color: 'from-[#F97316] to-[#E11D48]',
    subCategories: [
      'Room Reaction',
      'Animated Emoji',
      'VIP Emoji',
      'Funny Sticker',
      'Love & Heart',
    ],
  },
  {
    id: 'banner',
    label: 'Home Banners',
    bnLabel: 'হোম ব্যানার',
    icon: Megaphone,
    color: 'from-[#0EA5E9] to-[#6366F1]',
    subCategories: [
      'Home Top Banner',
      'Event Promo Slider',
      'Recharge Offer Banner',
      'Room Notice Banner',
    ],
  },
  {
    id: 'bubble',
    label: 'Chat Bubbles',
    bnLabel: 'চ্যাট বাবল',
    icon: MessageSquare,
    color: 'from-[#8B5CF6] to-[#EC4899]',
    subCategories: [
      'VIP Chat Bubble',
      'Neon Glow Bubble',
      'Couple Bubble',
      'Free Bubble',
    ],
  },
  {
    id: 'daily_reward',
    label: 'Daily Rewards',
    bnLabel: 'ডেইলি রিওয়ার্ড',
    icon: Calendar,
    color: 'from-[#D97706] to-[#DC2626]',
    subCategories: [
      'Day 1–3 Reward',
      'Day 4–6 Reward',
      'Day 7 Grand Reward',
      'Bonus Coins / Diamonds',
    ],
  },
];

const VIP_OPTIONS = [
  'None',
  'VIP',
  'SVIP1',
  'SVIP2',
  'SVIP3',
  'SVIP4',
  'SVIP5',
  'SVIP6',
  'SVIP7',
  'SVIP8',
  'SVIP9',
  'SVIP10',
];

export function CosmeticsUploadStudio() {
  const [activeTab, setActiveTab] = useState<CosmeticAssetType>('badge');
  const [items, setItems] = useState<CosmeticAssetItem[]>([]);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState<'all' | 'active' | 'inactive'>('all');
  const [showUploadModal, setShowUploadModal] = useState(false);
  const [editingItem, setEditingItem] = useState<CosmeticAssetItem | null>(null);
  const [saving, setSaving] = useState(false);
  const [toast, setToast] = useState<string | null>(null);

  // Upload / Edit form state
  const currentTabConfig = ASSET_TABS.find((t) => t.id === activeTab)!;
  const [title, setTitle] = useState('');
  const [subCategory, setSubCategory] = useState(currentTabConfig.subCategories[0]);
  const [description, setDescription] = useState('');
  const [priceDiamonds, setPriceDiamonds] = useState('1500');
  const [durationDays, setDurationDays] = useState('30');
  const [isFree, setIsFree] = useState(false);
  const [vipLevelRequired, setVipLevelRequired] = useState('None');
  const [imageFile, setImageFile] = useState<File | null>(null);
  const [imagePreview, setImagePreview] = useState<string>('');
  const [animationFile, setAnimationFile] = useState<File | null>(null);

  const imageInputRef = useRef<HTMLInputElement>(null);
  const animInputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    listCosmeticAssets().then(setItems);
  }, []);

  useEffect(() => {
    if (!editingItem) {
      setSubCategory(currentTabConfig.subCategories[0]);
    }
  }, [activeTab]);

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 3200);
  };

  const resetForm = () => {
    setEditingItem(null);
    setTitle('');
    setSubCategory(currentTabConfig.subCategories[0]);
    setDescription('');
    setPriceDiamonds('1500');
    setDurationDays('30');
    setIsFree(false);
    setVipLevelRequired('None');
    setImageFile(null);
    setImagePreview('');
    setAnimationFile(null);
  };

  const openEditModal = (item: CosmeticAssetItem) => {
    setEditingItem(item);
    setTitle(item.title);
    setSubCategory(
      currentTabConfig.subCategories.includes(item.subCategory)
        ? item.subCategory
        : currentTabConfig.subCategories[0]
    );
    setDescription(item.description);
    setPriceDiamonds(String(item.priceDiamonds));
    setDurationDays(String(item.durationDays));
    setIsFree(item.isFree);
    setVipLevelRequired(item.vipLevelRequired);
    setImageFile(null);
    setImagePreview(item.imageUrl);
    setAnimationFile(null);
    setShowUploadModal(true);
  };

  const handleImagePick = (file: File | undefined) => {
    if (!file) return;
    setImageFile(file);
    const url = URL.createObjectURL(file);
    setImagePreview(url);
  };

  const handleUploadSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (!title.trim()) return;
    setSaving(true);
    try {
      let imageUrl = editingItem ? editingItem.imageUrl : './logo.png';
      if (imageFile) {
        imageUrl = await uploadAssetFile(imageFile, activeTab);
      }
      let animationUrl: string | undefined = editingItem?.animationUrl;
      if (animationFile) {
        animationUrl = await uploadAssetFile(animationFile, activeTab);
      }

      const finalPrice = isFree ? 0 : Math.max(0, Number(priceDiamonds) || 0);
      const finalDuration = Math.max(0, Number(durationDays) || 0);

      if (editingItem) {
        const updated = await updateCosmeticAsset(editingItem.id, {
          title: title.trim(),
          subCategory,
          description: description.trim(),
          imageUrl,
          animationUrl,
          priceDiamonds: finalPrice,
          durationDays: finalDuration,
          isFree,
          vipLevelRequired,
        });
        setItems((prev) =>
          prev.map((x) =>
            x.id === editingItem.id
              ? updated ?? {
                  ...x,
                  title: title.trim(),
                  subCategory,
                  description: description.trim(),
                  imageUrl,
                  animationUrl,
                  priceDiamonds: finalPrice,
                  durationDays: finalDuration,
                  isFree,
                  vipLevelRequired,
                }
              : x
          )
        );
        setShowUploadModal(false);
        resetForm();
        notify(
          `Updated "${title.trim()}" — ${isFree ? 'FREE' : `💎 ${finalPrice.toLocaleString()}`}`
        );
        return;
      }

      const created = await createCosmeticAsset({
        assetType: activeTab,
        title: title.trim(),
        subCategory,
        description: description.trim(),
        imageUrl,
        animationUrl,
        priceDiamonds: finalPrice,
        durationDays: finalDuration,
        isFree,
        isActive: true,
        vipLevelRequired,
      });

      setItems((prev) => [created, ...prev]);
      setShowUploadModal(false);
      resetForm();
      notify(`"${created.title}" successfully uploaded to ${currentTabConfig.label}!`);
    } finally {
      setSaving(false);
    }
  };

  const handleToggleActive = async (item: CosmeticAssetItem) => {
    const next = !item.isActive;
    await toggleCosmeticAssetActive(item.id, next);
    setItems((prev) =>
      prev.map((x) => (x.id === item.id ? { ...x, isActive: next } : x))
    );
    notify(`${item.title} is now ${next ? 'Active' : 'Hidden'}`);
  };

  const handleDelete = async (item: CosmeticAssetItem) => {
    await deleteCosmeticAsset(item.id);
    setItems((prev) => prev.filter((x) => x.id !== item.id));
    notify(`Deleted "${item.title}"`);
  };

  const filteredItems = items.filter((item) => {
    if (item.assetType !== activeTab) return false;
    if (statusFilter === 'active' && !item.isActive) return false;
    if (statusFilter === 'inactive' && item.isActive) return false;
    if (search.trim()) {
      const q = search.toLowerCase();
      return (
        item.title.toLowerCase().includes(q) ||
        item.subCategory.toLowerCase().includes(q)
      );
    }
    return true;
  });

  const totalCount = items.length;
  const activeCount = items.filter((i) => i.isActive).length;
  const freeCount = items.filter((i) => i.isFree).length;

  return (
    <div className="space-y-6">
      {/* Header Banner */}
      <div className="rounded-3xl bg-gradient-to-r from-[#17103D] via-[#3B1882] to-[#2563EB] p-6 text-white shadow-lg flex flex-col md:flex-row md:items-center md:justify-between gap-4">
        <div>
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-white/15 text-xs font-bold mb-2">
            <Sparkles className="w-3.5 h-3.5 text-amber-300" />
            <span>
              {isSupabaseConfigured
                ? 'Supabase Storage Connected (Live Sync)'
                : 'Asset Upload Studio (Ready for Supabase Storage)'}
            </span>
          </div>
          <h1 className="text-2xl font-extrabold tracking-tight">
            All-in-One App Upload & Price Studio
          </h1>
          <p className="text-sm text-purple-100/85 mt-1">
            Add, upload (PNG/GIF/SVGA), and set Diamond prices for Gifts, Badges, CP, Vehicles, Profile Frames, Room Themes, Emojis, Home Banners, Chat Bubbles & Daily Rewards.
          </p>
        </div>
        <button
          type="button"
          onClick={() => {
            resetForm();
            setShowUploadModal(true);
          }}
          className="inline-flex items-center justify-center gap-2 px-5 py-3 rounded-2xl bg-gradient-to-r from-amber-400 to-orange-500 text-[#1F1206] font-extrabold text-sm shadow-lg hover:brightness-105 transition cursor-pointer shrink-0"
        >
          <Plus className="w-4 h-4" />
          Add New {currentTabConfig.label.replace(/s$/, '')}
        </button>
      </div>

      {toast && (
        <div className="rounded-2xl bg-emerald-50 border border-emerald-200 px-4 py-3 text-sm font-semibold text-emerald-800 flex items-center gap-2">
          <CheckCircle2 className="w-4 h-4 text-emerald-600" />
          <span>{toast}</span>
        </div>
      )}

      {/* KPI Row */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <div className="bg-white rounded-2xl p-4 border border-slate-100 shadow-xs">
          <div className="text-xs font-bold text-slate-500 uppercase">Total Assets</div>
          <div className="text-2xl font-extrabold text-[#17103D] mt-1">{totalCount}</div>
        </div>
        <div className="bg-white rounded-2xl p-4 border border-slate-100 shadow-xs">
          <div className="text-xs font-bold text-slate-500 uppercase">Live Active</div>
          <div className="text-2xl font-extrabold text-emerald-600 mt-1">{activeCount}</div>
        </div>
        <div className="bg-white rounded-2xl p-4 border border-slate-100 shadow-xs">
          <div className="text-xs font-bold text-slate-500 uppercase">Diamond Paid</div>
          <div className="text-2xl font-extrabold text-[#7138F5] mt-1">
            {totalCount - freeCount}
          </div>
        </div>
        <div className="bg-white rounded-2xl p-4 border border-slate-100 shadow-xs">
          <div className="text-xs font-bold text-slate-500 uppercase">Free Starter</div>
          <div className="text-2xl font-extrabold text-[#2563EB] mt-1">{freeCount}</div>
        </div>
      </div>

      {/* 10 Category Tabs (2x5 Grid): Gift | Badge | CP | Vehicle | Frame | Theme | Emoji | Banner | Bubble | Daily Reward */}
      <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-3">
        {ASSET_TABS.map((tab) => {
          const Icon = tab.icon;
          const selected = activeTab === tab.id;
          const count = items.filter((i) => i.assetType === tab.id).length;
          return (
            <button
              key={tab.id}
              type="button"
              onClick={() => setActiveTab(tab.id)}
              className={`rounded-2xl p-3.5 text-left transition border cursor-pointer flex items-center gap-3 ${
                selected
                  ? `bg-gradient-to-r ${tab.color} text-white border-transparent shadow-md`
                  : 'bg-white text-slate-700 border-slate-200 hover:border-[#7138F5]/40'
              }`}
            >
              <div
                className={`w-10 h-10 rounded-xl flex items-center justify-center shrink-0 ${
                  selected ? 'bg-white/20 text-white' : 'bg-slate-100 text-[#7138F5]'
                }`}
              >
                <Icon className="w-5 h-5" />
              </div>
              <div className="min-w-0">
                <div className="font-extrabold text-sm truncate">{tab.label}</div>
                <div
                  className={`text-[11px] font-semibold truncate ${
                    selected ? 'text-white/85' : 'text-slate-400'
                  }`}
                >
                  {tab.bnLabel} • {count}
                </div>
              </div>
            </button>
          );
        })}
      </div>

      {/* Filter & Search Bar */}
      <div className="bg-white rounded-2xl p-4 border border-slate-100 shadow-xs flex flex-col sm:flex-row gap-3 items-stretch sm:items-center justify-between">
        <div className="relative flex-1 max-w-md">
          <Search className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder={`Search ${currentTabConfig.label.toLowerCase()}...`}
            className="w-full pl-10 pr-4 py-2 rounded-xl border border-slate-200 bg-slate-50 text-sm focus:outline-none focus:ring-2 focus:ring-[#7138F5] focus:bg-white"
          />
        </div>
        <div className="flex items-center gap-2">
          {(['all', 'active', 'inactive'] as const).map((st) => (
            <button
              key={st}
              type="button"
              onClick={() => setStatusFilter(st)}
              className={`px-3.5 py-2 rounded-xl text-xs font-bold capitalize cursor-pointer transition ${
                statusFilter === st
                  ? 'bg-[#7138F5] text-white'
                  : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
              }`}
            >
              {st}
            </button>
          ))}
        </div>
      </div>

      {/* Asset Cards Grid */}
      {filteredItems.length === 0 ? (
        <div className="bg-white rounded-3xl p-12 text-center border border-dashed border-slate-300">
          <UploadCloud className="w-12 h-12 text-[#7138F5] mx-auto mb-3" />
          <h3 className="text-lg font-extrabold text-[#17103D]">
            No {currentTabConfig.label} Found
          </h3>
          <p className="text-sm text-slate-500 mt-1 mb-5">
            Upload your first {currentTabConfig.label.toLowerCase()} image or animation to publish it to the Fun Star app.
          </p>
          <button
            type="button"
            onClick={() => {
              resetForm();
              setShowUploadModal(true);
            }}
            className="px-5 py-2.5 rounded-xl bg-[#7138F5] text-white font-bold text-sm cursor-pointer hover:bg-[#5b21e0]"
          >
            + Upload {currentTabConfig.label}
          </button>
        </div>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-4">
          {filteredItems.map((item) => (
            <div
              key={item.id}
              className="bg-white rounded-2xl border border-slate-100 shadow-xs overflow-hidden flex flex-col hover:shadow-md transition"
            >
              <div className="relative h-40 bg-gradient-to-br from-[#17103D] to-[#2E1065] flex items-center justify-center p-4">
                {item.assetType === 'frame' ? (
                  <div className="relative w-28 h-28 flex items-center justify-center">
                    <div className="w-20 h-20 rounded-full bg-gradient-to-tr from-[#7138F5] to-[#EC4899] border-2 border-white/30 flex items-center justify-center text-white font-extrabold text-sm shadow-inner">
                      USER
                    </div>
                    <img
                      src={item.imageUrl}
                      alt={item.title}
                      className="absolute inset-0 w-28 h-28 object-contain pointer-events-none drop-shadow-lg"
                    />
                  </div>
                ) : (
                  <img
                    src={item.imageUrl}
                    alt={item.title}
                    className="max-h-28 max-w-full object-contain rounded-xl drop-shadow-lg"
                  />
                )}
                <span
                  className={`absolute top-3 left-3 px-2.5 py-0.5 rounded-full text-[10px] font-extrabold ${
                    item.isActive
                      ? 'bg-emerald-500 text-white'
                      : 'bg-slate-600 text-white'
                  }`}
                >
                  {item.isActive ? 'ACTIVE' : 'HIDDEN'}
                </span>
                {item.vipLevelRequired !== 'None' && (
                  <span className="absolute top-3 right-3 px-2.5 py-0.5 rounded-full bg-amber-400 text-[#2B1C06] text-[10px] font-extrabold">
                    {item.vipLevelRequired}
                  </span>
                )}
              </div>

              <div className="p-4 flex-1 flex flex-col justify-between gap-3">
                <div>
                  <div className="text-[11px] font-bold text-[#7138F5] uppercase">
                    {item.subCategory}
                  </div>
                  <h4 className="font-extrabold text-[#17103D] text-sm mt-0.5 truncate">
                    {item.title}
                  </h4>
                  {item.description && (
                    <p className="text-xs text-slate-500 mt-1 line-clamp-2">
                      {item.description}
                    </p>
                  )}
                </div>

                <div className="flex items-center justify-between text-xs font-bold pt-2 border-t border-slate-100">
                  <span className={item.isFree ? 'text-emerald-600' : 'text-[#2563EB]'}>
                    {item.isFree ? 'FREE' : `💎 ${item.priceDiamonds.toLocaleString()}`}
                  </span>
                  <span className="text-slate-500">
                    {item.durationDays === 0 ? 'Permanent' : `${item.durationDays} Days`}
                  </span>
                </div>

                <div className="flex items-center gap-2">
                  <button
                    type="button"
                    onClick={() => openEditModal(item)}
                    className="flex-1 py-2 rounded-xl bg-purple-50 text-[#7138F5] hover:bg-purple-100 text-xs font-bold cursor-pointer transition inline-flex items-center justify-center gap-1"
                    title="Set / Edit Price & Details"
                  >
                    <Edit3 className="w-3.5 h-3.5" />
                    Edit Price
                  </button>
                  <button
                    type="button"
                    onClick={() => handleToggleActive(item)}
                    className={`px-3 py-2 rounded-xl text-xs font-bold cursor-pointer transition ${
                      item.isActive
                        ? 'bg-slate-100 text-slate-700 hover:bg-slate-200'
                        : 'bg-emerald-600 text-white hover:bg-emerald-700'
                    }`}
                  >
                    {item.isActive ? 'Disable' : 'Enable'}
                  </button>
                  <button
                    type="button"
                    onClick={() => handleDelete(item)}
                    className="p-2 rounded-xl bg-red-50 text-red-600 hover:bg-red-100 cursor-pointer"
                    title="Delete asset"
                  >
                    <Trash2 className="w-4 h-4" />
                  </button>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}

      {/* Upload / Edit Price Modal */}
      {showUploadModal && (
        <div className="fixed inset-0 z-50 bg-black/60 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-3xl w-full max-w-lg max-h-[90vh] overflow-y-auto shadow-2xl p-6">
            <div className="flex items-center justify-between mb-4">
              <div>
                <h2 className="text-lg font-extrabold text-[#17103D]">
                  {editingItem
                    ? `Edit Price & Details — ${editingItem.title}`
                    : `Upload New ${currentTabConfig.label} (${currentTabConfig.bnLabel})`}
                </h2>
                <p className="text-xs text-slate-500">
                  {editingItem
                    ? 'Update diamond price, duration, VIP lock, or replace image/GIF'
                    : 'Supports PNG, JPG, WebP, GIF, SVGA / Lottie animations'}
                </p>
              </div>
              <button
                type="button"
                onClick={() => {
                  setShowUploadModal(false);
                  resetForm();
                }}
                className="p-1.5 rounded-xl bg-slate-100 text-slate-500 hover:text-slate-800 cursor-pointer"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            <form onSubmit={handleUploadSubmit} className="space-y-4">
              {/* Primary Image / GIF Upload Dropzone */}
              <div>
                <label className="block text-xs font-bold text-slate-600 mb-1.5">
                  Preview Image / Icon (PNG, WebP, GIF) *
                </label>
                <input
                  ref={imageInputRef}
                  type="file"
                  accept="image/*,.gif,.webp"
                  onChange={(e) => handleImagePick(e.target.files?.[0])}
                  className="hidden"
                />
                <div
                  onClick={() => imageInputRef.current?.click()}
                  className="rounded-2xl border-2 border-dashed border-[#7138F5]/40 bg-[#F4F6FC] p-4 text-center cursor-pointer hover:bg-purple-50/70 transition"
                >
                  {imagePreview ? (
                    <div className="flex flex-col items-center gap-2">
                      {activeTab === 'frame' ? (
                        <div className="relative h-28 w-28 rounded-2xl bg-[#17103D] flex items-center justify-center p-2">
                          <div className="w-16 h-16 rounded-full bg-gradient-to-tr from-[#7138F5] to-[#EC4899] border-2 border-white/40 flex items-center justify-center text-white text-xs font-extrabold">
                            USER
                          </div>
                          <img
                            src={imagePreview}
                            alt="Profile Frame Preview"
                            className="absolute inset-0 h-28 w-28 object-contain p-1 pointer-events-none"
                          />
                        </div>
                      ) : (
                        <img
                          src={imagePreview}
                          alt="Preview"
                          className="h-24 w-24 object-contain rounded-xl bg-[#17103D] p-2"
                        />
                      )}
                      <span className="text-xs font-bold text-[#7138F5]">
                        {imageFile?.name} (Click to change)
                      </span>
                    </div>
                  ) : (
                    <div className="flex flex-col items-center gap-1.5 py-2">
                      <ImageIcon className="w-8 h-8 text-[#7138F5]" />
                      <span className="text-xs font-bold text-[#17103D]">
                        Click to choose {currentTabConfig.label} image / GIF
                      </span>
                      <span className="text-[11px] text-slate-500">
                        Max 15MB • Transparent PNG or Animated GIF recommended
                      </span>
                    </div>
                  )}
                </div>
              </div>

              {/* Optional Animation File (SVGA / WebM / Lottie JSON) */}
              <div>
                <label className="block text-xs font-bold text-slate-600 mb-1.5">
                  Optional Entrance / Full-Screen Animation (SVGA, GIF, WebM, JSON)
                </label>
                <input
                  ref={animInputRef}
                  type="file"
                  accept=".svga,.json,.gif,.webm,.mp4"
                  onChange={(e) => setAnimationFile(e.target.files?.[0] ?? null)}
                  className="hidden"
                />
                <button
                  type="button"
                  onClick={() => animInputRef.current?.click()}
                  className="w-full py-2.5 px-3.5 rounded-xl border border-slate-200 bg-slate-50 text-xs font-semibold text-slate-700 hover:bg-slate-100 flex items-center justify-between cursor-pointer"
                >
                  <span className="truncate">
                    {animationFile ? animationFile.name : 'Choose animation file (optional)'}
                  </span>
                  <UploadCloud className="w-4 h-4 text-[#7138F5] shrink-0" />
                </button>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-bold text-slate-600 mb-1">
                    Item Name *
                  </label>
                  <input
                    type="text"
                    required
                    value={title}
                    onChange={(e) => setTitle(e.target.value)}
                    placeholder="e.g. Royal Golden Dragon"
                    className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm focus:outline-none focus:ring-2 focus:ring-[#7138F5]"
                  />
                </div>
                <div>
                  <label className="block text-xs font-bold text-slate-600 mb-1">
                    Sub-Category
                  </label>
                  <select
                    value={subCategory}
                    onChange={(e) => setSubCategory(e.target.value)}
                    className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm bg-white focus:outline-none focus:ring-2 focus:ring-[#7138F5]"
                  >
                    {currentTabConfig.subCategories.map((sc) => (
                      <option key={sc} value={sc}>
                        {sc}
                      </option>
                    ))}
                  </select>
                </div>
              </div>

              <div>
                <label className="block text-xs font-bold text-slate-600 mb-1">
                  Description / Unlock Requirement
                </label>
                <input
                  type="text"
                  value={description}
                  onChange={(e) => setDescription(e.target.value)}
                  placeholder="Short description shown in mobile app"
                  className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm focus:outline-none focus:ring-2 focus:ring-[#7138F5]"
                />
              </div>

              <div className="grid grid-cols-3 gap-3">
                <div>
                  <label className="block text-xs font-bold text-slate-600 mb-1">
                    {activeTab === 'level_badge' ? 'Req. EXP / 💎' : 'Price (💎)'}
                  </label>
                  <input
                    type="number"
                    min={0}
                    disabled={isFree}
                    value={isFree ? '0' : priceDiamonds}
                    onChange={(e) => setPriceDiamonds(e.target.value)}
                    className="w-full px-3 py-2.5 rounded-xl border border-slate-200 text-sm disabled:bg-slate-100"
                  />
                </div>
                <div>
                  <label className="block text-xs font-bold text-slate-600 mb-1">
                    Days (0=Perm)
                  </label>
                  <input
                    type="number"
                    min={0}
                    value={durationDays}
                    onChange={(e) => setDurationDays(e.target.value)}
                    className="w-full px-3 py-2.5 rounded-xl border border-slate-200 text-sm"
                  />
                </div>
                <div>
                  <label className="block text-xs font-bold text-slate-600 mb-1">
                    VIP Lock
                  </label>
                  <select
                    value={vipLevelRequired}
                    onChange={(e) => setVipLevelRequired(e.target.value)}
                    className="w-full px-2.5 py-2.5 rounded-xl border border-slate-200 text-sm bg-white"
                  >
                    {VIP_OPTIONS.map((v) => (
                      <option key={v} value={v}>
                        {v}
                      </option>
                    ))}
                  </select>
                </div>
              </div>

              {/* Quick Diamond Price Presets */}
              <div>
                <div className="text-[11px] font-bold text-slate-500 mb-1.5">
                  Quick Diamond Price (💎 দ্রুত মূল্য সেট করুন):
                </div>
                <div className="flex flex-wrap gap-1.5">
                  {[0, 100, 500, 1000, 2500, 5000, 10000, 50000].map((preset) => {
                    const selected =
                      preset === 0
                        ? isFree
                        : !isFree && Number(priceDiamonds) === preset;
                    return (
                      <button
                        key={preset}
                        type="button"
                        onClick={() => {
                          if (preset === 0) {
                            setIsFree(true);
                            setPriceDiamonds('0');
                          } else {
                            setIsFree(false);
                            setPriceDiamonds(String(preset));
                          }
                        }}
                        className={`px-2.5 py-1 rounded-lg text-[11px] font-bold cursor-pointer transition ${
                          selected
                            ? 'bg-[#7138F5] text-white'
                            : 'bg-slate-100 text-slate-600 hover:bg-purple-50 hover:text-[#7138F5]'
                        }`}
                      >
                        {preset === 0 ? 'FREE' : `💎 ${preset.toLocaleString()}`}
                      </button>
                    );
                  })}
                </div>
              </div>

              <label className="flex items-center gap-2.5 text-xs font-bold text-slate-700 cursor-pointer">
                <input
                  type="checkbox"
                  checked={isFree}
                  onChange={(e) => setIsFree(e.target.checked)}
                  className="rounded border-slate-300 text-[#7138F5]"
                />
                Make this item FREE for all users
              </label>

              <div className="flex items-center justify-end gap-2 pt-2">
                <button
                  type="button"
                  onClick={() => {
                    setShowUploadModal(false);
                    resetForm();
                  }}
                  className="px-4 py-2.5 rounded-xl bg-slate-100 text-slate-700 text-xs font-bold cursor-pointer"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={saving}
                  className="px-5 py-2.5 rounded-xl bg-gradient-to-r from-[#7138F5] to-[#2563EB] text-white text-xs font-extrabold shadow-md cursor-pointer disabled:opacity-60"
                >
                  {saving
                    ? 'Saving...'
                    : editingItem
                      ? 'Save Price & Changes'
                      : `Publish ${currentTabConfig.label}`}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
