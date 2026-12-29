import { useState } from 'react';
import {
  BarChart3,
  Edit3,
  Gem,
  Gift,
  Home,
  Megaphone,
  Plus,
  Save,
  Settings,
  Tag,
  Ticket,
  Trash2,
  TrendingUp,
  Trophy,
  Users,
  X,
} from 'lucide-react';
import {
  CartesianGrid,
  Line,
  LineChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';

interface GrowthMarketingModuleProps {
  isDemo: boolean;
}

interface PromoCodeRow {
  id: number;
  code: string;
  reward: string;
  validity: string;
  status: 'Active' | 'Paused';
}

interface CampaignRow {
  id: number;
  name: string;
  type: string;
  startDate: string;
  endDate: string;
  status: 'Active' | 'Scheduled';
}

const REFERRAL_CHART = [
  { date: 'Dec 1', referrals: 45, rewards: 24, growth: 72 },
  { date: 'Dec 7', referrals: 86, rewards: 56, growth: 118 },
  { date: 'Dec 14', referrals: 108, rewards: 64, growth: 146 },
  { date: 'Dec 21', referrals: 126, rewards: 76, growth: 170 },
  { date: 'Dec 30', referrals: 158, rewards: 98, growth: 204 },
];

const INITIAL_PROMOS: PromoCodeRow[] = [
  { id: 1, code: 'MYVOICE2026', reward: '500 Diamonds', validity: 'Dec 31, 2026', status: 'Active' },
  { id: 2, code: 'FRIEND100', reward: '100 Diamonds', validity: 'Dec 31, 2026', status: 'Active' },
  { id: 3, code: 'VIPBONUS', reward: '1,000 Diamonds', validity: 'Dec 31, 2026', status: 'Active' },
  { id: 4, code: 'NEWUSER50', reward: '50 Diamonds', validity: 'Dec 31, 2026', status: 'Active' },
];

const INITIAL_CAMPAIGNS: CampaignRow[] = [
  { id: 1, name: 'New Year Big Bonus', type: 'Event', startDate: 'Dec 01, 2026', endDate: 'Dec 31, 2026', status: 'Active' },
  { id: 2, name: 'Invite & Earn', type: 'Referral', startDate: 'Dec 01, 2026', endDate: 'Dec 31, 2026', status: 'Active' },
  { id: 3, name: 'Festival Offer', type: 'Promo', startDate: 'Dec 10, 2026', endDate: 'Dec 25, 2026', status: 'Active' },
  { id: 4, name: 'Super Referral', type: 'Referral', startDate: 'Dec 15, 2026', endDate: 'Dec 31, 2026', status: 'Scheduled' },
];

const INFLUENCERS = [
  { id: 1, name: 'Riya Queen', referrals: '12,450', rewards: '$1,245', status: 'Active' },
  { id: 2, name: 'Gaming_Boy', referrals: '10,870', rewards: '$1,087', status: 'Active' },
  { id: 3, name: 'Sweet_Dream', referrals: '8,760', rewards: '$876', status: 'Active' },
  { id: 4, name: 'Bangla_Boss', referrals: '7,320', rewards: '$732', status: 'Active' },
];

const COUNTRY_GROWTH = [
  { flag: '🇧🇩', name: 'Bangladesh', share: '42.6%' },
  { flag: '🇮🇳', name: 'India', share: '28.3%' },
  { flag: '🇺🇸', name: 'USA', share: '12.1%' },
  { flag: '🇬🇧', name: 'UK', share: '7.8%' },
  { flag: '🌍', name: 'Others', share: '9.2%' },
];

const TOP_REFERRERS = [
  { rank: 1, user: 'Riya_Queen', referrals: '24,580', rewards: '$2,458' },
  { rank: 2, user: 'Gaming_Boy', referrals: '20,320', rewards: '$2,032' },
  { rank: 3, user: 'Sweet_Dream', referrals: '18,760', rewards: '$1,876' },
];

export function GrowthMarketingModule({ isDemo }: GrowthMarketingModuleProps) {
  const [promos, setPromos] = useState<PromoCodeRow[]>(INITIAL_PROMOS);
  const [campaigns, setCampaigns] = useState<CampaignRow[]>(INITIAL_CAMPAIGNS);
  const [toast, setToast] = useState<string | null>(null);

  // Referral Program Settings
  const [refSettings, setRefSettings] = useState({
    enabled: true,
    rewardPerReferral: '100 Diamonds',
    bonusPercent: '10% of Top-up',
    validity: '365 Days',
  });

  // Modals
  const [showPromoModal, setShowPromoModal] = useState(false);
  const [promoForm, setPromoForm] = useState({ code: '', reward: '250 Diamonds', validity: 'Dec 31, 2026' });

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 4000);
  };

  const handleCreatePromo = (e: React.FormEvent) => {
    e.preventDefault();
    if (!promoForm.code.trim()) return;
    const created: PromoCodeRow = {
      id: Date.now(),
      code: promoForm.code.trim().toUpperCase(),
      reward: promoForm.reward,
      validity: promoForm.validity,
      status: 'Active',
    };
    setPromos((prev) => [created, ...prev]);
    setPromoForm({ code: '', reward: '250 Diamonds', validity: 'Dec 31, 2026' });
    setShowPromoModal(false);
    notify(`Created promo code "${created.code}" (${created.reward}).`);
  };

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#9333EA] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <Users className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Referral &amp; Growth Marketing
              </h1>
              {isDemo && (
                <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                  Demo Mode
                </span>
              )}
            </div>
            <p className="text-xs text-slate-500">
              Grow your community with powerful referral and marketing tools.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">Referral &amp; Growth Marketing</span>
        </div>
      </div>

      {/* Audit Toast */}
      {toast && (
        <div className="flex items-center justify-between px-4 py-2.5 rounded-xl bg-purple-50 border border-purple-200 text-xs font-semibold text-[#7138F5]">
          <span>✓ {toast}</span>
          <button onClick={() => setToast(null)} className="text-purple-400 cursor-pointer"><X className="w-4 h-4" /></button>
        </div>
      )}

      {/* 5 Vibrant Gradient KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#06B6D4] to-[#2563EB] shadow-md shadow-blue-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-cyan-100">Total Referrals</span>
            <Users className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">1,248,750</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +18.7%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Referral Rewards</span>
            <Gift className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$248,750</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +22.1%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#8B5CF6] to-[#6D28D9] shadow-md shadow-purple-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-purple-100">Promo Codes</span>
            <Ticket className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">{320 + promos.length}</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.5%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">Active Campaigns</span>
            <Megaphone className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">{8 + campaigns.length}</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +20.0%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] shadow-md shadow-pink-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-pink-100">Growth Rate</span>
            <TrendingUp className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">27.8%</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +6.4%
          </div>
        </div>
      </div>

      {/* Row 1: Referral Overview + Referral Program Settings + Promo Codes Management */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Referral Overview (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D]">Referral Overview</h2>
          <div className="flex items-center gap-3 text-[10px] font-bold text-slate-500">
            <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-[#2563EB]" /> Referrals</span>
            <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-[#8B5CF6]" /> Rewards</span>
            <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-[#22C55E]" /> Growth Rate</span>
          </div>
          <div className="h-44 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={REFERRAL_CHART} margin={{ top: 5, right: 8, left: -24, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
                <XAxis dataKey="date" tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <YAxis tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <Tooltip contentStyle={{ borderRadius: 10, fontSize: 11 }} />
                <Line type="monotone" dataKey="referrals" stroke="#2563EB" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="rewards" stroke="#8B5CF6" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="growth" stroke="#22C55E" strokeWidth={2.5} dot={{ r: 3 }} />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Referral Program Settings (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between space-y-3">
          <div className="space-y-3">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Settings className="w-4 h-4 text-[#7138F5]" />
              Referral Settings
            </h2>
            <div className="space-y-2.5 text-xs">
              <div className="flex items-center justify-between">
                <span className="font-semibold text-slate-700">Referral Program</span>
                <button
                  type="button"
                  onClick={() => setRefSettings((s) => ({ ...s, enabled: !s.enabled }))}
                  className={`w-10 h-5 rounded-full p-0.5 transition cursor-pointer ${refSettings.enabled ? 'bg-emerald-500' : 'bg-slate-300'}`}
                >
                  <div className={`w-4 h-4 rounded-full bg-white shadow transition-transform ${refSettings.enabled ? 'translate-x-5' : 'translate-x-0'}`} />
                </button>
              </div>
              <div className="flex items-center justify-between gap-2">
                <span className="font-semibold text-slate-600">Reward / Invite</span>
                <select value={refSettings.rewardPerReferral} onChange={(e) => setRefSettings((s) => ({ ...s, rewardPerReferral: e.target.value }))} className="px-2 py-1 rounded-lg border border-slate-200 bg-white font-bold">
                  <option>50 Diamonds</option>
                  <option>100 Diamonds</option>
                  <option>200 Diamonds</option>
                </select>
              </div>
              <div className="flex items-center justify-between gap-2">
                <span className="font-semibold text-slate-600">Referral Bonus</span>
                <select value={refSettings.bonusPercent} onChange={(e) => setRefSettings((s) => ({ ...s, bonusPercent: e.target.value }))} className="px-2 py-1 rounded-lg border border-slate-200 bg-white font-bold">
                  <option>5% of Top-up</option>
                  <option>10% of Top-up</option>
                  <option>15% of Top-up</option>
                </select>
              </div>
              <div className="flex items-center justify-between gap-2">
                <span className="font-semibold text-slate-600">Validity</span>
                <select value={refSettings.validity} onChange={(e) => setRefSettings((s) => ({ ...s, validity: e.target.value }))} className="px-2 py-1 rounded-lg border border-slate-200 bg-white font-bold">
                  <option>90 Days</option>
                  <option>180 Days</option>
                  <option>365 Days</option>
                </select>
              </div>
            </div>
          </div>
          <button
            onClick={() => notify('Saved Referral Program & Anti-Fraud Settings.')}
            className="w-full py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] flex items-center justify-center gap-1.5 cursor-pointer"
          >
            <Save className="w-3.5 h-3.5" /> Save Settings
          </button>
        </div>

        {/* Promo Codes Management (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between gap-2">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Tag className="w-4 h-4 text-[#7138F5]" />
              Promo Codes Management
            </h2>
            <button
              onClick={() => setShowPromoModal(true)}
              className="inline-flex items-center gap-1 px-3 py-1.5 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] cursor-pointer"
            >
              <Plus className="w-3.5 h-3.5" /> Create Promo Code
            </button>
          </div>
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">Code</th>
                  <th className="py-2">Reward</th>
                  <th className="py-2">Validity</th>
                  <th className="py-2">Status</th>
                  <th className="py-2 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {promos.map((p) => (
                  <tr key={p.id}>
                    <td className="py-2.5 font-mono font-extrabold text-[#17103D]">{p.code}</td>
                    <td className="py-2.5 font-semibold text-blue-600">{p.reward}</td>
                    <td className="py-2.5 text-slate-500">{p.validity}</td>
                    <td className="py-2.5">
                      <span className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${p.status === 'Active' ? 'bg-emerald-50 text-emerald-700' : 'bg-amber-50 text-amber-700'}`}>
                        ● {p.status}
                      </span>
                    </td>
                    <td className="py-2.5 text-right">
                      <div className="inline-flex items-center gap-1">
                        <button
                          onClick={() => setPromos((prev) => prev.map((x) => (x.id === p.id ? { ...x, status: x.status === 'Active' ? 'Paused' : 'Active' } : x)))}
                          className="p-1 rounded-md text-blue-600 hover:bg-blue-50 cursor-pointer"
                        >
                          <Edit3 className="w-3.5 h-3.5" />
                        </button>
                        <button
                          onClick={() => {
                            setPromos((prev) => prev.filter((x) => x.id !== p.id));
                            notify(`Deleted promo code ${p.code}.`);
                          }}
                          className="p-1 rounded-md text-rose-600 hover:bg-rose-50 cursor-pointer"
                        >
                          <Trash2 className="w-3.5 h-3.5" />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      {/* Row 2: Campaign Management + Influencer Tracking + Growth Analytics */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Campaign Management (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Megaphone className="w-4 h-4 text-[#7138F5]" />
              Campaign Management
            </h2>
            <button
              onClick={() => {
                setCampaigns((prev) => [
                  { id: Date.now(), name: 'Spring Growth Boost', type: 'Referral', startDate: 'Jan 01, 2027', endDate: 'Jan 31, 2027', status: 'Scheduled' },
                  ...prev,
                ]);
                notify('Scheduled new campaign "Spring Growth Boost".');
              }}
              className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
            >
              + Add →
            </button>
          </div>
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">Campaign</th>
                  <th className="py-2">Type</th>
                  <th className="py-2 text-right">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {campaigns.slice(0, 4).map((c) => (
                  <tr key={c.id}>
                    <td className="py-2.5 font-bold text-[#17103D]">{c.name}</td>
                    <td className="py-2.5 text-slate-500">{c.type}</td>
                    <td className="py-2.5 text-right">
                      <span className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${c.status === 'Active' ? 'bg-emerald-50 text-emerald-700' : 'bg-amber-50 text-amber-700'}`}>
                        {c.status}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Influencer Tracking (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <BarChart3 className="w-4 h-4 text-[#7138F5]" />
            Influencer Tracking
          </h2>
          <table className="w-full text-left border-collapse text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                <th className="py-2">Influencer</th>
                <th className="py-2">Referrals</th>
                <th className="py-2 text-right">Rewards</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {INFLUENCERS.map((inf) => (
                <tr key={inf.id}>
                  <td className="py-2.5 font-bold text-[#17103D]">{inf.name}</td>
                  <td className="py-2.5 font-semibold text-slate-600">{inf.referrals}</td>
                  <td className="py-2.5 text-right font-extrabold text-emerald-600">{inf.rewards}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* Growth Analytics (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <TrendingUp className="w-4 h-4 text-[#7138F5]" />
              Growth Analytics
            </h2>
            <span className="text-xs font-bold text-slate-500">Last 30 Days</span>
          </div>
          <div className="space-y-2 text-xs">
            {COUNTRY_GROWTH.map((c) => (
              <div key={c.name} className="flex items-center justify-between p-2 rounded-xl bg-slate-50/70">
                <span className="font-bold text-[#17103D]">{c.flag} {c.name}</span>
                <span className="font-extrabold text-[#7138F5]">{c.share}</span>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Row 3: Referral Rewards Statistics + Top Referral Users + Invite Friends Banner */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        <div className="xl:col-span-4 rounded-2xl p-5 text-white bg-gradient-to-br from-[#6D28D9] via-[#5B21B6] to-[#4338CA] shadow-lg flex items-center justify-between gap-4">
          <div className="w-14 h-14 rounded-2xl bg-cyan-400/20 flex items-center justify-center shrink-0">
            <Gem className="w-8 h-8 text-cyan-300" />
          </div>
          <div className="grid grid-cols-2 gap-3 flex-1">
            <div>
              <div className="text-[10px] text-purple-200">Total Rewards</div>
              <div className="text-lg font-black">$248,750</div>
              <div className="text-[10px] font-bold text-emerald-300">↑ +22.1%</div>
            </div>
            <div>
              <div className="text-[10px] text-purple-200">Avg. / User</div>
              <div className="text-lg font-black">$2.85</div>
              <div className="text-[10px] font-bold text-emerald-300">↑ +12.3%</div>
            </div>
          </div>
        </div>

        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-2.5">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Trophy className="w-4 h-4 text-amber-500" />
            Top Referral Users
          </h2>
          {TOP_REFERRERS.map((r) => (
            <div key={r.rank} className="flex items-center justify-between text-xs p-2 rounded-xl bg-slate-50/70">
              <span className="font-bold text-[#17103D]">#{r.rank} {r.user}</span>
              <span className="text-slate-500 font-semibold">{r.referrals}</span>
              <span className="font-extrabold text-emerald-600">{r.rewards}</span>
            </div>
          ))}
        </div>

        <div className="xl:col-span-4 rounded-2xl p-5 text-white bg-gradient-to-br from-[#7C3AED] via-[#6D28D9] to-[#4C1D95] shadow-lg flex items-center justify-between gap-4">
          <div className="flex-1">
            <div className="text-base font-black">Invite Friends &amp; Earn More!</div>
            <p className="text-[11px] text-purple-200 mt-1">Share Fun Star and earn diamonds together.</p>
            <button
              onClick={() => notify('Referral Program campaign link copied & activated!')}
              className="mt-3 px-4 py-1.5 rounded-xl bg-amber-400 text-[#17103D] text-xs font-extrabold hover:brightness-105 cursor-pointer"
            >
              Start Referral Program →
            </button>
          </div>
          <div className="text-4xl">🎁</div>
        </div>
      </div>

      {/* Create Promo Code Modal */}
      {showPromoModal && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <form onSubmit={handleCreatePromo} className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">Create Promo Code</h3>
              <button type="button" onClick={() => setShowPromoModal(false)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <div className="space-y-3 text-xs">
              <input required type="text" value={promoForm.code} onChange={(e) => setPromoForm((f) => ({ ...f, code: e.target.value }))} placeholder="Code (e.g. DHAKA500)" className="w-full px-3 py-2 rounded-xl border border-slate-200 uppercase font-mono" />
              <input required type="text" value={promoForm.reward} onChange={(e) => setPromoForm((f) => ({ ...f, reward: e.target.value }))} placeholder="Reward (e.g. 250 Diamonds)" className="w-full px-3 py-2 rounded-xl border border-slate-200" />
            </div>
            <div className="flex justify-end gap-2">
              <button type="button" onClick={() => setShowPromoModal(false)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Cancel</button>
              <button type="submit" className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer">Create Code</button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
}
