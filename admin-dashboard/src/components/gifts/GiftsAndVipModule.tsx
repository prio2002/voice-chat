import { useMemo, useState } from 'react';
import {
  BarChart3,
  CheckCircle2,
  Crown,
  Download,
  Edit3,
  Gem,
  Gift,
  Home,
  Plus,
  Settings,
  Sparkles,
  Star,
  Trash2,
  Trophy,
  X,
  Zap,
} from 'lucide-react';
import {
  Bar,
  BarChart,
  CartesianGrid,
  Line,
  LineChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';

type GiftCategory = 'All' | 'Popular' | 'Animated' | 'Premium' | 'Others';

interface GiftItem {
  id: string;
  name: string;
  emoji: string;
  price: number;
  category: Exclude<GiftCategory, 'All'>;
  animated: boolean;
  sentCount: number;
}

interface VipTierConfig {
  tier: 'VIP' | 'SVIP';
  levelName: string;
  priceDiamonds: number;
  durationDays: number;
  benefits: string[];
}

const INITIAL_GIFTS: GiftItem[] = [
  { id: 'GF-01', name: 'Rose', emoji: '🌹', price: 10, category: 'Popular', animated: false, sentCount: 842100 },
  { id: 'GF-02', name: 'Love', emoji: '💖', price: 50, category: 'Popular', animated: false, sentCount: 512400 },
  { id: 'GF-03', name: 'Cake', emoji: '🎂', price: 100, category: 'Popular', animated: false, sentCount: 318900 },
  { id: 'GF-04', name: 'Crown', emoji: '👑', price: 200, category: 'Premium', animated: true, sentCount: 245000 },
  { id: 'GF-05', name: 'Diamond', emoji: '💎', price: 500, category: 'Premium', animated: true, sentCount: 198400 },
  { id: 'GF-06', name: 'Car', emoji: '🏎️', price: 1000, category: 'Animated', animated: true, sentCount: 142300 },
  { id: 'GF-07', name: 'Flower', emoji: '💐', price: 1000, category: 'Popular', animated: false, sentCount: 112600 },
  { id: 'GF-08', name: 'Rocket', emoji: '🚀', price: 5000, category: 'Animated', animated: true, sentCount: 74200 },
  { id: 'GF-09', name: 'Panda', emoji: '🐼', price: 10000, category: 'Animated', animated: true, sentCount: 41800 },
  { id: 'GF-10', name: 'Guitar', emoji: '🎸', price: 20000, category: 'Animated', animated: true, sentCount: 28900 },
  { id: 'GF-11', name: 'Dragon', emoji: '🐉', price: 50000, category: 'Premium', animated: true, sentCount: 19400 },
  { id: 'GF-12', name: 'Big Heart', emoji: '❤️‍🔥', price: 100000, category: 'Premium', animated: true, sentCount: 12320 },
];

const ANALYTICS_30D = [
  { date: 'Dec 1', gifts: 58, revenue: 32 },
  { date: 'Dec 7', gifts: 105, revenue: 72 },
  { date: 'Dec 14', gifts: 84, revenue: 54 },
  { date: 'Dec 21', gifts: 138, revenue: 96 },
  { date: 'Dec 30', gifts: 162, revenue: 128 },
];

const ANALYTICS_7D = [
  { date: 'Mon', gifts: 92, revenue: 64 },
  { date: 'Tue', gifts: 110, revenue: 78 },
  { date: 'Wed', gifts: 104, revenue: 71 },
  { date: 'Thu', gifts: 128, revenue: 89 },
  { date: 'Fri', gifts: 149, revenue: 112 },
  { date: 'Sat', gifts: 165, revenue: 130 },
  { date: 'Sun', gifts: 158, revenue: 122 },
];

const GIFT_STATS_6M = [
  { month: 'Jan', gifts: 72, revenue: 48 },
  { month: 'Feb', gifts: 85, revenue: 60 },
  { month: 'Mar', gifts: 96, revenue: 68 },
  { month: 'Apr', gifts: 105, revenue: 78 },
  { month: 'May', gifts: 126, revenue: 98 },
  { month: 'Jun', gifts: 152, revenue: 114 },
];

const RECENT_GIFTS = [
  { rank: 1, sender: 'Riya_Queen', gift: 'Rose', time: '2 min ago', diamonds: 10, initials: 'RQ', color: 'bg-pink-100 text-pink-700' },
  { rank: 2, sender: 'Gaming_Boy', gift: 'Car', time: '3 min ago', diamonds: 1000, initials: 'GB', color: 'bg-blue-100 text-blue-700' },
  { rank: 3, sender: 'Sweet_Dream', gift: 'Love', time: '5 min ago', diamonds: 50, initials: 'SD', color: 'bg-purple-100 text-purple-700' },
  { rank: 4, sender: 'Bangla_Boss', gift: 'Crown', time: '7 min ago', diamonds: 200, initials: 'BB', color: 'bg-emerald-100 text-emerald-700' },
];

const TOP_SENDERS = [
  { rank: 1, name: 'Riya_Queen', gifts: '12,450 Gifts', amount: '$4,320', medal: '🥇', initials: 'RQ' },
  { rank: 2, name: 'Gaming_Boy', gifts: '8,320 Gifts', amount: '$3,210', medal: '🥈', initials: 'GB' },
  { rank: 3, name: 'Sweet_Dream', gifts: '6,780 Gifts', amount: '$2,860', medal: '🥉', initials: 'SD' },
  { rank: 4, name: 'Bangla_Boss', gifts: '5,420 Gifts', amount: '$2,190', medal: '4', initials: 'BB' },
  { rank: 5, name: 'Cute_Pakhi', gifts: '4,980 Gifts', amount: '$1,750', medal: '5', initials: 'CP' },
];

export function GiftsAndVipModule() {
  const [gifts, setGifts] = useState<GiftItem[]>(INITIAL_GIFTS);
  const [categoryFilter, setCategoryFilter] = useState<GiftCategory>('All');
  const [vipTab, setVipTab] = useState<'VIP' | 'SVIP'>('VIP');
  const [analyticsRange, setAnalyticsRange] = useState<'30d' | '7d'>('30d');
  const [toast, setToast] = useState<string | null>(null);

  // Modals
  const [showGiftModal, setShowGiftModal] = useState(false);
  const [editingGift, setEditingGift] = useState<GiftItem | null>(null);
  const [giftForm, setGiftForm] = useState({
    name: '',
    emoji: '🎁',
    price: 100,
    category: 'Popular' as Exclude<GiftCategory, 'All'>,
    animated: false,
  });

  const [vipConfigs, setVipConfigs] = useState<Record<'VIP' | 'SVIP', VipTierConfig>>({
    VIP: {
      tier: 'VIP',
      levelName: 'Premium Member (VIP 1–5)',
      priceDiamonds: 2500,
      durationDays: 30,
      benefits: ['Exclusive Gifts', 'Special Badge', 'More Rewards'],
    },
    SVIP: {
      tier: 'SVIP',
      levelName: 'Super VIP (SVIP 1–5)',
      priceDiamonds: 15000,
      durationDays: 30,
      benefits: ['Ultimate Benefits', 'Priority Support', 'Exclusive Events'],
    },
  });
  const [configModalTier, setConfigModalTier] = useState<'VIP' | 'SVIP' | null>(null);
  const [showReportModal, setShowReportModal] = useState(false);

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 4000);
  };

  const filteredGifts = useMemo(() => {
    if (categoryFilter === 'All') return gifts;
    return gifts.filter((g) => g.category === categoryFilter);
  }, [gifts, categoryFilter]);

  const openAddGift = () => {
    setEditingGift(null);
    setGiftForm({ name: '', emoji: '🎁', price: 100, category: 'Popular', animated: false });
    setShowGiftModal(true);
  };

  const openEditGift = (gift: GiftItem) => {
    setEditingGift(gift);
    setGiftForm({
      name: gift.name,
      emoji: gift.emoji,
      price: gift.price,
      category: gift.category,
      animated: gift.animated,
    });
    setShowGiftModal(true);
  };

  const handleSaveGift = (e: React.FormEvent) => {
    e.preventDefault();
    if (!giftForm.name.trim()) return;
    if (editingGift) {
      setGifts((prev) =>
        prev.map((g) => (g.id === editingGift.id ? { ...g, ...giftForm, name: giftForm.name.trim() } : g))
      );
      notify(`Updated gift "${giftForm.name.trim()}" (${giftForm.price.toLocaleString()} Diamonds).`);
    } else {
      const newGift: GiftItem = {
        id: `GF-${Math.floor(13 + Math.random() * 85)}`,
        name: giftForm.name.trim(),
        emoji: giftForm.emoji || '🎁',
        price: Number(giftForm.price) || 10,
        category: giftForm.category,
        animated: giftForm.animated,
        sentCount: 0,
      };
      setGifts((prev) => [newGift, ...prev]);
      notify(`Added new gift "${newGift.name}" to catalog.`);
    }
    setShowGiftModal(false);
  };

  const handleDeleteGift = (gift: GiftItem) => {
    setGifts((prev) => prev.filter((g) => g.id !== gift.id));
    notify(`Deleted gift "${gift.name}" (${gift.id}) from catalog.`);
  };

  const handleExportCsv = () => {
    const headers = ['Gift ID', 'Name', 'Category', 'Diamond Price', 'Animated', 'Total Sent'];
    const rows = gifts.map((g) => [
      g.id,
      `"${g.name}"`,
      g.category,
      g.price,
      g.animated ? 'Yes' : 'No',
      g.sentCount,
    ]);
    const csv = [headers.join(','), ...rows.map((r) => r.join(','))].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'myvoice-gifts-vip-report.csv';
    a.click();
    URL.revokeObjectURL(url);
    notify(`Exported ${gifts.length} gifts & revenue report to CSV.`);
  };

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#9333EA] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <Gift className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Gift &amp; VIP Management
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Manage gifts, VIP levels and monitor gift activities.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">Gift &amp; VIP Management</span>
        </div>
      </div>

      {/* Audit Toast */}
      {toast && (
        <div className="flex items-center justify-between px-4 py-2.5 rounded-xl bg-purple-50 border border-purple-200 text-xs font-semibold text-[#7138F5]">
          <span>✓ {toast}</span>
          <button onClick={() => setToast(null)} className="text-purple-400 hover:text-purple-700 cursor-pointer">
            <X className="w-4 h-4" />
          </button>
        </div>
      )}

      {/* 5 Vibrant Gradient KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#8B5CF6] to-[#6D28D9] shadow-md shadow-purple-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-purple-100">Total Gifts Sent</span>
            <Gift className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">2,548,320</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.5%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#06B6D4] to-[#2563EB] shadow-md shadow-blue-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-cyan-100">Total Diamond Revenue</span>
            <Gem className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$42,190</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +15.7%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">VIP Users</span>
            <Crown className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">482,720</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +18.2%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">SVIP Users</span>
            <Star className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">156,420</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +20.1%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] shadow-md shadow-pink-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-pink-100">Gift Revenue</span>
            <BarChart3 className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$67,820</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +16.3%
          </div>
        </div>
      </div>

      {/* Middle Section: Gift Catalog + VIP/SVIP Management + Analytics & Recent Gifts */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Gift Catalog (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-4">
          <div className="flex items-center justify-between gap-2 flex-wrap">
            <div>
              <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
                <Gift className="w-4 h-4 text-[#7138F5]" />
                Gift Catalog
              </h2>
              <p className="text-[11px] text-slate-400">Manage all gifts and their prices</p>
            </div>
            <div className="flex items-center gap-2">
              <button
                onClick={openAddGift}
                className="inline-flex items-center gap-1 px-3 py-1.5 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] shadow-sm cursor-pointer"
              >
                <Plus className="w-3.5 h-3.5" />
                Add Gift
              </button>
              <button
                onClick={() => setCategoryFilter('All')}
                className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
              >
                View All →
              </button>
            </div>
          </div>

          {/* Category Filter Pills */}
          <div className="flex items-center gap-1.5 flex-wrap">
            {(
              [
                { id: 'All', label: `All Gifts (${gifts.length})` },
                { id: 'Popular', label: 'Popular' },
                { id: 'Animated', label: 'Animated' },
                { id: 'Premium', label: 'Premium' },
                { id: 'Others', label: 'Others' },
              ] as const
            ).map((cat) => (
              <button
                key={cat.id}
                onClick={() => setCategoryFilter(cat.id)}
                className={`px-3 py-1 rounded-full text-[11px] font-bold transition cursor-pointer ${
                  categoryFilter === cat.id
                    ? 'bg-[#7138F5] text-white shadow-xs'
                    : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
                }`}
              >
                {cat.label}
              </button>
            ))}
          </div>

          {/* Gift Grid */}
          <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 xl:grid-cols-3 gap-2.5">
            {filteredGifts.map((gift) => (
              <div
                key={gift.id}
                className="rounded-xl border border-slate-200/80 bg-slate-50/50 hover:bg-white hover:shadow-sm transition p-2.5 flex flex-col items-center text-center relative"
              >
                {gift.animated && (
                  <span
                    title="Animated Gift"
                    className="absolute top-1.5 right-1.5 text-[9px] font-extrabold px-1.5 py-0.5 rounded-full bg-purple-100 text-[#7138F5]"
                  >
                    ⚡
                  </span>
                )}
                <div className="text-3xl mb-1 select-none">{gift.emoji}</div>
                <div className="text-xs font-extrabold text-[#17103D] truncate w-full">
                  {gift.name}
                </div>
                <div className="text-[11px] font-bold text-blue-600 flex items-center gap-0.5 mt-0.5">
                  💎 {gift.price.toLocaleString()}
                </div>
                <div className="flex items-center gap-1.5 mt-2 pt-1.5 border-t border-slate-200/70 w-full justify-center">
                  <button
                    onClick={() => openEditGift(gift)}
                    title="Edit Gift"
                    className="p-1 rounded-md text-slate-500 hover:text-blue-600 hover:bg-blue-50 cursor-pointer"
                  >
                    <Edit3 className="w-3 h-3" />
                  </button>
                  <button
                    onClick={() => handleDeleteGift(gift)}
                    title="Delete Gift"
                    className="p-1 rounded-md text-slate-500 hover:text-rose-600 hover:bg-rose-50 cursor-pointer"
                  >
                    <Trash2 className="w-3 h-3" />
                  </button>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* VIP & SVIP Management (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between space-y-4">
          <div>
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Crown className="w-4 h-4 text-amber-500" />
              VIP &amp; SVIP Management
            </h2>
            <p className="text-[11px] text-slate-400">Configure membership levels and benefits</p>

            {/* VIP / SVIP Tabs */}
            <div className="grid grid-cols-2 gap-2 mt-3 p-1 rounded-xl bg-slate-100">
              <button
                onClick={() => setVipTab('VIP')}
                className={`py-1.5 rounded-lg text-xs font-bold transition cursor-pointer ${
                  vipTab === 'VIP' ? 'bg-[#7138F5] text-white shadow-xs' : 'text-slate-600'
                }`}
              >
                VIP Levels
              </button>
              <button
                onClick={() => setVipTab('SVIP')}
                className={`py-1.5 rounded-lg text-xs font-bold transition cursor-pointer ${
                  vipTab === 'SVIP' ? 'bg-[#17103D] text-amber-300 shadow-xs' : 'text-slate-600'
                }`}
              >
                SVIP Levels
              </button>
            </div>
          </div>

          {/* Side-by-side VIP & SVIP Cards */}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 flex-1">
            {/* VIP Card */}
            <div
              className={`rounded-2xl p-4 text-white bg-gradient-to-b from-[#7C3AED] via-[#5B21B6] to-[#3B0764] flex flex-col justify-between shadow-lg ${
                vipTab === 'VIP' ? 'ring-2 ring-amber-400' : 'opacity-90'
              }`}
            >
              <div className="text-center">
                <div className="w-12 h-12 mx-auto rounded-2xl bg-white/15 flex items-center justify-center mb-2">
                  <Crown className="w-6 h-6 text-amber-300" />
                </div>
                <div className="text-lg font-black tracking-wide">VIP</div>
                <div className="text-[11px] text-purple-200">Premium Member</div>
                <div className="mt-1 text-[11px] font-bold text-amber-300">
                  💎 {vipConfigs.VIP.priceDiamonds.toLocaleString()} / {vipConfigs.VIP.durationDays}d
                </div>
              </div>

              <ul className="space-y-1.5 my-4 text-[11px]">
                {vipConfigs.VIP.benefits.map((b) => (
                  <li key={b} className="flex items-center gap-1.5 text-purple-100">
                    <CheckCircle2 className="w-3.5 h-3.5 text-amber-300 shrink-0" />
                    <span>{b}</span>
                  </li>
                ))}
              </ul>

              <button
                onClick={() => setConfigModalTier('VIP')}
                className="w-full py-2 rounded-xl bg-gradient-to-r from-amber-300 to-yellow-400 text-[#17103D] text-xs font-extrabold hover:brightness-105 transition cursor-pointer"
              >
                Configure VIP
              </button>
            </div>

            {/* SVIP Card */}
            <div
              className={`rounded-2xl p-4 text-white bg-gradient-to-b from-[#2A1B3D] via-[#1B1230] to-[#0F0A1F] border border-amber-400/30 flex flex-col justify-between shadow-lg ${
                vipTab === 'SVIP' ? 'ring-2 ring-amber-400' : 'opacity-90'
              }`}
            >
              <div className="text-center">
                <div className="w-12 h-12 mx-auto rounded-2xl bg-amber-400/15 flex items-center justify-center mb-2">
                  <Sparkles className="w-6 h-6 text-amber-400" />
                </div>
                <div className="text-lg font-black tracking-wide text-amber-300">SVIP</div>
                <div className="text-[11px] text-amber-100/80">Super VIP</div>
                <div className="mt-1 text-[11px] font-bold text-amber-300">
                  💎 {vipConfigs.SVIP.priceDiamonds.toLocaleString()} / {vipConfigs.SVIP.durationDays}d
                </div>
              </div>

              <ul className="space-y-1.5 my-4 text-[11px]">
                {vipConfigs.SVIP.benefits.map((b) => (
                  <li key={b} className="flex items-center gap-1.5 text-amber-100/90">
                    <CheckCircle2 className="w-3.5 h-3.5 text-amber-400 shrink-0" />
                    <span>{b}</span>
                  </li>
                ))}
              </ul>

              <button
                onClick={() => setConfigModalTier('SVIP')}
                className="w-full py-2 rounded-xl bg-gradient-to-r from-amber-400 to-orange-400 text-[#17103D] text-xs font-extrabold hover:brightness-105 transition cursor-pointer"
              >
                Configure SVIP
              </button>
            </div>
          </div>
        </div>

        {/* Right Stack: Gift Analytics + Recent Gifts (3 cols) */}
        <div className="xl:col-span-3 space-y-5">
          {/* Gift Analytics */}
          <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-4">
            <div className="flex items-center justify-between mb-2">
              <h2 className="text-sm font-extrabold text-[#17103D]">Gift Analytics</h2>
              <select
                value={analyticsRange}
                onChange={(e) => setAnalyticsRange(e.target.value as '30d' | '7d')}
                className="text-[11px] font-bold text-slate-600 bg-slate-100 rounded-lg px-2 py-1 focus:outline-none"
              >
                <option value="30d">Last 30 Days</option>
                <option value="7d">Last 7 Days</option>
              </select>
            </div>
            <div className="flex items-center gap-3 text-[10px] font-bold text-slate-500 mb-2">
              <span className="flex items-center gap-1">
                <span className="w-2 h-2 rounded-full bg-[#7138F5]" /> Gifts Sent
              </span>
              <span className="flex items-center gap-1">
                <span className="w-2 h-2 rounded-full bg-[#06B6D4]" /> Revenue
              </span>
            </div>
            <div className="h-36 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <LineChart
                  data={analyticsRange === '30d' ? ANALYTICS_30D : ANALYTICS_7D}
                  margin={{ top: 5, right: 6, left: -24, bottom: 0 }}
                >
                  <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
                  <XAxis dataKey="date" tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                  <YAxis tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                  <Tooltip contentStyle={{ borderRadius: 10, fontSize: 11 }} />
                  <Line type="monotone" dataKey="gifts" stroke="#7138F5" strokeWidth={2.5} dot={{ r: 3 }} />
                  <Line type="monotone" dataKey="revenue" stroke="#06B6D4" strokeWidth={2.5} dot={{ r: 3 }} />
                </LineChart>
              </ResponsiveContainer>
            </div>
          </div>

          {/* Recent Gifts */}
          <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-4">
            <div className="flex items-center justify-between mb-3">
              <h2 className="text-sm font-extrabold text-[#17103D]">Recent Gifts</h2>
              <button
                onClick={() => setShowReportModal(true)}
                className="text-[11px] font-bold text-[#7138F5] hover:underline cursor-pointer"
              >
                View All →
              </button>
            </div>
            <div className="space-y-2.5">
              {RECENT_GIFTS.map((item) => (
                <div key={item.rank} className="flex items-center justify-between gap-2 text-xs">
                  <div className="flex items-center gap-2 min-w-0">
                    <span
                      className={`w-7 h-7 rounded-full text-[10px] font-extrabold flex items-center justify-center shrink-0 ${item.color}`}
                    >
                      {item.initials}
                    </span>
                    <div className="min-w-0">
                      <div className="truncate text-slate-700">
                        <span className="font-bold text-[#17103D]">{item.sender}</span> sent{' '}
                        <span className="font-bold">{item.gift}</span>
                      </div>
                      <div className="text-[10px] text-slate-400">{item.time}</div>
                    </div>
                  </div>
                  <span className="text-[11px] font-extrabold text-purple-600 shrink-0">
                    💎 {item.diamonds.toLocaleString()}
                  </span>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>

      {/* Bottom 3-Column Section: Gift Statistics + Top Gift Senders + Quick Actions */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-5">
        {/* Gift Statistics (4 cols) */}
        <div className="lg:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5">
          <div className="flex items-center justify-between mb-3">
            <h2 className="text-base font-extrabold text-[#17103D]">Gift Statistics</h2>
            <span className="px-2.5 py-1 rounded-lg bg-slate-100 text-[11px] font-bold text-slate-600">
              6 Months
            </span>
          </div>
          <div className="h-48 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={GIFT_STATS_6M} margin={{ top: 5, right: 5, left: -20, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
                <XAxis dataKey="month" tick={{ fontSize: 11, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <YAxis tick={{ fontSize: 11, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <Tooltip contentStyle={{ borderRadius: 10, fontSize: 11 }} />
                <Bar dataKey="gifts" fill="#8B5CF6" radius={[6, 6, 0, 0]} />
                <Bar dataKey="revenue" fill="#06B6D4" radius={[6, 6, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Top Gift Senders (4 cols) */}
        <div className="lg:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5">
          <div className="flex items-center justify-between mb-3">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Trophy className="w-4 h-4 text-amber-500" />
              Top Gift Senders
            </h2>
            <button
              onClick={() => setShowReportModal(true)}
              className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
            >
              View All →
            </button>
          </div>
          <div className="space-y-2.5">
            {TOP_SENDERS.map((s) => (
              <div
                key={s.rank}
                className="flex items-center justify-between p-2 rounded-xl hover:bg-slate-50 transition text-xs"
              >
                <div className="flex items-center gap-2.5">
                  <span className="w-5 text-center font-extrabold text-slate-500">{s.medal}</span>
                  <span className="w-7 h-7 rounded-full bg-purple-100 text-[#7138F5] text-[10px] font-extrabold flex items-center justify-center">
                    {s.initials}
                  </span>
                  <span className="font-bold text-[#17103D]">{s.name}</span>
                </div>
                <div className="text-slate-500 font-semibold">{s.gifts}</div>
                <div className="font-extrabold text-[#17103D]">{s.amount}</div>
              </div>
            ))}
          </div>
        </div>

        {/* Quick Actions (4 cols) */}
        <div className="lg:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2 mb-3.5">
            <Zap className="w-4 h-4 text-[#7138F5]" />
            Quick Actions
          </h2>
          <div className="grid grid-cols-2 sm:grid-cols-3 gap-2.5">
            <button
              onClick={openAddGift}
              className="p-3.5 rounded-xl text-white bg-gradient-to-br from-[#8B5CF6] to-[#6D28D9] flex flex-col items-center gap-1.5 text-xs font-bold hover:opacity-95 shadow-sm cursor-pointer"
            >
              <Gift className="w-5 h-5" />
              Add Gift
            </button>
            <button
              onClick={() => setConfigModalTier('VIP')}
              className="p-3.5 rounded-xl text-white bg-gradient-to-br from-[#3B82F6] to-[#2563EB] flex flex-col items-center gap-1.5 text-xs font-bold hover:opacity-95 shadow-sm cursor-pointer"
            >
              <Crown className="w-5 h-5" />
              Manage VIP
            </button>
            <button
              onClick={() => setConfigModalTier('SVIP')}
              className="p-3.5 rounded-xl text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] flex flex-col items-center gap-1.5 text-xs font-bold hover:opacity-95 shadow-sm cursor-pointer"
            >
              <Gem className="w-5 h-5" />
              Manage SVIP
            </button>
            <button
              onClick={() => setShowReportModal(true)}
              className="p-3.5 rounded-xl text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] flex flex-col items-center gap-1.5 text-xs font-bold hover:opacity-95 shadow-sm cursor-pointer"
            >
              <BarChart3 className="w-5 h-5" />
              View Reports
            </button>
            <button
              onClick={() => notify('Opened Gift Animation & Pricing Rules settings.')}
              className="p-3.5 rounded-xl text-white bg-gradient-to-br from-[#14B8A6] to-[#0D9488] flex flex-col items-center gap-1.5 text-xs font-bold hover:opacity-95 shadow-sm cursor-pointer"
            >
              <Settings className="w-5 h-5" />
              Gift Settings
            </button>
            <button
              onClick={handleExportCsv}
              className="p-3.5 rounded-xl text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] flex flex-col items-center gap-1.5 text-xs font-bold hover:opacity-95 shadow-sm cursor-pointer"
            >
              <Download className="w-5 h-5" />
              Export Data
            </button>
          </div>
        </div>
      </div>

      {/* Add / Edit Gift Modal */}
      {showGiftModal && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <form
            onSubmit={handleSaveGift}
            className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4"
          >
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">
                {editingGift ? `Edit Gift (${editingGift.name})` : 'Add New Virtual Gift'}
              </h3>
              <button type="button" onClick={() => setShowGiftModal(false)} className="text-slate-400 hover:text-slate-700 cursor-pointer">
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Gift Name</label>
                <input
                  required
                  type="text"
                  value={giftForm.name}
                  onChange={(e) => setGiftForm((f) => ({ ...f, name: e.target.value }))}
                  placeholder="e.g. Royal Yacht"
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
                />
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Icon / Emoji</label>
                <input
                  required
                  type="text"
                  value={giftForm.emoji}
                  onChange={(e) => setGiftForm((f) => ({ ...f, emoji: e.target.value }))}
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
                />
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Diamond Price</label>
                <input
                  required
                  type="number"
                  min={1}
                  value={giftForm.price}
                  onChange={(e) => setGiftForm((f) => ({ ...f, price: Number(e.target.value) }))}
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
                />
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Category</label>
                <select
                  value={giftForm.category}
                  onChange={(e) =>
                    setGiftForm((f) => ({ ...f, category: e.target.value as Exclude<GiftCategory, 'All'> }))
                  }
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs bg-white"
                >
                  <option value="Popular">Popular</option>
                  <option value="Animated">Animated</option>
                  <option value="Premium">Premium</option>
                  <option value="Others">Others</option>
                </select>
              </div>
            </div>
            <label className="flex items-center gap-2 text-xs font-semibold text-slate-700 cursor-pointer">
              <input
                type="checkbox"
                checked={giftForm.animated}
                onChange={(e) => setGiftForm((f) => ({ ...f, animated: e.target.checked }))}
                className="accent-[#7138F5]"
              />
              Enable Full-Screen Gift Animation
            </label>
            <div className="flex justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setShowGiftModal(false)}
                className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold text-slate-600 cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] cursor-pointer"
              >
                {editingGift ? 'Save Changes' : 'Add Gift'}
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Configure VIP / SVIP Modal */}
      {configModalTier && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">
                Configure {configModalTier} Membership
              </h3>
              <button onClick={() => setConfigModalTier(null)} className="text-slate-400 hover:text-slate-700 cursor-pointer">
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="space-y-3">
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">
                  Price (Diamonds)
                </label>
                <input
                  type="number"
                  min={100}
                  value={vipConfigs[configModalTier].priceDiamonds}
                  onChange={(e) =>
                    setVipConfigs((prev) => ({
                      ...prev,
                      [configModalTier]: {
                        ...prev[configModalTier],
                        priceDiamonds: Number(e.target.value),
                      },
                    }))
                  }
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
                />
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">
                  Duration (Days)
                </label>
                <input
                  type="number"
                  min={7}
                  max={365}
                  value={vipConfigs[configModalTier].durationDays}
                  onChange={(e) =>
                    setVipConfigs((prev) => ({
                      ...prev,
                      [configModalTier]: {
                        ...prev[configModalTier],
                        durationDays: Number(e.target.value),
                      },
                    }))
                  }
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
                />
              </div>
            </div>
            <div className="flex justify-end gap-2 pt-2">
              <button
                onClick={() => setConfigModalTier(null)}
                className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold text-slate-600 cursor-pointer"
              >
                Close
              </button>
              <button
                onClick={() => {
                  notify(`Saved ${configModalTier} membership pricing & duration.`);
                  setConfigModalTier(null);
                }}
                className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] cursor-pointer"
              >
                Save {configModalTier} Config
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Gift Reports Modal */}
      {showReportModal && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-xl w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">
                Gift Revenue &amp; Activity Report
              </h3>
              <button onClick={() => setShowReportModal(false)} className="text-slate-400 hover:text-slate-700 cursor-pointer">
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="max-h-72 overflow-y-auto">
              <table className="w-full text-left border-collapse text-xs">
                <thead>
                  <tr className="border-b border-slate-100 text-[11px] font-bold uppercase text-slate-400">
                    <th className="py-2">Gift</th>
                    <th className="py-2">Category</th>
                    <th className="py-2">Price</th>
                    <th className="py-2 text-right">Total Sent</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {gifts.map((g) => (
                    <tr key={g.id}>
                      <td className="py-2 font-bold text-[#17103D]">
                        {g.emoji} {g.name}
                      </td>
                      <td className="py-2 text-slate-500">{g.category}</td>
                      <td className="py-2 font-semibold text-blue-600">💎 {g.price.toLocaleString()}</td>
                      <td className="py-2 text-right font-bold">{g.sentCount.toLocaleString()}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <div className="flex justify-end gap-2 pt-2 border-t border-slate-100">
              <button
                onClick={handleExportCsv}
                className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] cursor-pointer"
              >
                <Download className="w-3.5 h-3.5" /> Export CSV
              </button>
              <button
                onClick={() => setShowReportModal(false)}
                className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold text-slate-600 cursor-pointer"
              >
                Close
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
