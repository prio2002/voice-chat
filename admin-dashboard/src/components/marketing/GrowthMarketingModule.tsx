import { useState, type FormEvent } from 'react';
import {
  AlertTriangle,
  BarChart3,
  CheckCircle2,
  Download,
  Globe2,
  Megaphone,
  Plus,
  Share2,
  TrendingUp,
  UserCheck,
  Users,
  XCircle,
} from 'lucide-react';
import {
  Bar,
  BarChart,
  Cell,
  Line,
  LineChart,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';

interface CampaignRow {
  id: string;
  name: string;
  country: string;
  language: string;
  budgetBdt: number;
  startDate: string;
  endDate: string;
  installs: number;
  conversionPct: number;
  status: 'Active' | 'Paused' | 'Scheduled';
}

interface ReferralRow {
  id: string;
  user: string;
  code: string;
  invites: number;
  rewardDiamonds: number;
  fraudRisk: 'Low' | 'High';
  status: 'Pending' | 'Approved' | 'Rejected';
}

interface HostAppRow {
  id: string;
  applicant: string;
  country: string;
  agency: string;
  hoursPerWeek: number;
  status: 'Pending' | 'Approved' | 'Rejected';
}

const COUNTRY_DOWNLOADS = [
  { country: 'BD', installs: 54200, revenue: 61890 },
  { country: 'IN', installs: 38400, revenue: 42910 },
  { country: 'SA', installs: 14100, revenue: 35420 },
  { country: 'PH', installs: 9800, revenue: 11850 },
  { country: 'SG', installs: 8980, revenue: 17940 },
];

const INSTALL_SOURCE_DATA = [
  { name: 'Organic', value: 64, color: '#10B981' },
  { name: 'Paid Ads', value: 24, color: '#7138F5' },
  { name: 'Referral / Influencer', value: 12, color: '#2563EB' },
];

const RETENTION_DATA = [
  { day: 'Day 1', retention: 48.5, uninstalls: 120 },
  { day: 'Day 3', retention: 36.2, uninstalls: 94 },
  { day: 'Day 7', retention: 27.8, uninstalls: 78 },
  { day: 'Day 14', retention: 21.4, uninstalls: 61 },
  { day: 'Day 30', retention: 16.9, uninstalls: 45 },
];

const INFLUENCERS = [
  { name: 'Nadia Vlogs BD', platform: 'YouTube', country: 'Bangladesh (bn)', promo: 'NADIA50', installs: 4820, roi: '3.4x' },
  { name: 'Rafi Gaming Live', platform: 'Facebook', country: 'Bangladesh (bn)', promo: 'RAFI100', installs: 3190, roi: '2.8x' },
  { name: 'Priya Sings', platform: 'Instagram', country: 'India (hi)', promo: 'PRIYA25', installs: 2640, roi: '2.5x' },
  { name: 'Omar Voice KSA', platform: 'TikTok', country: 'Saudi Arabia (ar)', promo: 'OMAR99', installs: 1980, roi: '4.1x' },
];

const NINE_MARKETS_INITIAL = [
  { code: 'BD', name: 'Bangladesh', flag: '🇧🇩', dau: 11200, mau: 54200, d7Pct: 31.4, revenueUsd: 61890, enabled: true },
  { code: 'IN', name: 'India', flag: '🇮🇳', dau: 7850, mau: 38400, d7Pct: 28.2, revenueUsd: 42910, enabled: true },
  { code: 'PK', name: 'Pakistan', flag: '🇵🇰', dau: 3120, mau: 15800, d7Pct: 26.5, revenueUsd: 18420, enabled: true },
  { code: 'ID', name: 'Indonesia', flag: '🇮🇩', dau: 2640, mau: 12900, d7Pct: 25.1, revenueUsd: 14300, enabled: true },
  { code: 'MY', name: 'Malaysia', flag: '🇲🇾', dau: 1480, mau: 7200, d7Pct: 29.0, revenueUsd: 12650, enabled: true },
  { code: 'SA', name: 'Saudi Arabia', flag: '🇸🇦', dau: 2950, mau: 14100, d7Pct: 34.8, revenueUsd: 35420, enabled: true },
  { code: 'NG', name: 'Nigeria', flag: '🇳🇬', dau: 1920, mau: 9400, d7Pct: 24.3, revenueUsd: 7840, enabled: true },
  { code: 'KE', name: 'Kenya', flag: '🇰🇪', dau: 840, mau: 4100, d7Pct: 22.9, revenueUsd: 3120, enabled: false },
  { code: 'GH', name: 'Ghana', flag: '🇬🇭', dau: 620, mau: 3050, d7Pct: 21.8, revenueUsd: 2410, enabled: false },
];

export function GrowthMarketingModule({ isDemo }: { isDemo: boolean }) {
  const [activeTab, setActiveTab] = useState<
    | 'downloads'
    | 'markets'
    | 'referrals'
    | 'hosts'
    | 'campaigns'
    | 'influencers'
    | 'content'
    | 'retention'
    | 'monetization'
    | 'automation'
  >('downloads');

  const [markets, setMarkets] = useState(NINE_MARKETS_INITIAL);
  const [referralRewardDiamonds, setReferralRewardDiamonds] = useState(50);
  const [dailyReportEnabled, setDailyReportEnabled] = useState(true);
  const [fraudAlertsEnabled, setFraudAlertsEnabled] = useState(true);
  const [inactivePushEnabled, setInactivePushEnabled] = useState(true);
  const [pushMessage, setPushMessage] = useState('');
  const [pushLog, setPushLog] = useState<string[]>([
    'Global Event Banner: Eid Voice & Ludo Championship scheduled.',
    'Bangladesh Promo Push sent to 11,200 active Android users (Demo).',
  ]);

  const [campaigns, setCampaigns] = useState<CampaignRow[]>([
    { id: 'CMP-1', name: 'Bangladesh Winter Voice Fest', country: 'Bangladesh', language: 'Bengali', budgetBdt: 150000, startDate: '2026-12-01', endDate: '2026-12-31', installs: 18420, conversionPct: 6.4, status: 'Active' },
    { id: 'CMP-2', name: 'India Ludo & Voice Launch', country: 'India', language: 'Hindi', budgetBdt: 220000, startDate: '2026-12-10', endDate: '2027-01-15', installs: 12950, conversionPct: 5.1, status: 'Active' },
    { id: 'CMP-3', name: 'Gulf VIP Club Promo', country: 'Saudi Arabia', language: 'Arabic', budgetBdt: 180000, startDate: '2026-12-25', endDate: '2027-01-25', installs: 0, conversionPct: 0, status: 'Scheduled' },
  ]);

  const [referrals, setReferrals] = useState<ReferralRow[]>([
    { id: 'REF-101', user: 'Riya_Queen', code: 'MYV-RIYA88', invites: 142, rewardDiamonds: 7100, fraudRisk: 'Low', status: 'Approved' },
    { id: 'REF-102', user: 'Gaming_Boy', code: 'MYV-GAME22', invites: 89, rewardDiamonds: 4450, fraudRisk: 'Low', status: 'Pending' },
    { id: 'REF-103', user: 'Fast_Bot09', code: 'MYV-BOT09', invites: 64, rewardDiamonds: 3200, fraudRisk: 'High', status: 'Pending' },
  ]);

  const [hostApps, setHostApps] = useState<HostAppRow[]>([
    { id: 'HST-01', applicant: 'Sadia_Rahman', country: 'Bangladesh', agency: 'Dhaka Voice Hub', hoursPerWeek: 24, status: 'Pending' },
    { id: 'HST-02', applicant: 'Aarav_Music', country: 'India', agency: 'Mumbai Live Agency', hoursPerWeek: 18, status: 'Approved' },
    { id: 'HST-03', applicant: 'Khalid_Talks', country: 'Saudi Arabia', agency: 'Riyadh Stars', hoursPerWeek: 20, status: 'Pending' },
  ]);

  // Create Campaign form state
  const [newName, setNewName] = useState('');
  const [newCountry, setNewCountry] = useState('Bangladesh');
  const newLanguage =
    newCountry === 'India'
      ? 'Hindi'
      : newCountry === 'Saudi Arabia'
        ? 'Arabic'
        : newCountry === 'Philippines'
          ? 'Filipino'
          : 'Bengali';
  const [newBudget, setNewBudget] = useState('100000');

  const handleCreateCampaign = (e: FormEvent) => {
    e.preventDefault();
    if (!newName.trim()) return;
    setCampaigns((prev) => [
      {
        id: `CMP-${prev.length + 1}`,
        name: newName.trim(),
        country: newCountry,
        language: newLanguage,
        budgetBdt: Number(newBudget) || 0,
        startDate: '2026-12-21',
        endDate: '2027-01-21',
        installs: 0,
        conversionPct: 0,
        status: 'Scheduled',
      },
      ...prev,
    ]);
    setNewName('');
  };

  const exportCsvReport = () => {
    const headers = ['Country,Installs,Revenue_USD'];
    const rows = COUNTRY_DOWNLOADS.map(
      (c) => `${c.country},${c.installs},${c.revenue}`
    );
    const blob = new Blob([[...headers, ...rows].join('\n')], {
      type: 'text/csv;charset=utf-8;',
    });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.download = 'myvoice-growth-report.csv';
    link.click();
    URL.revokeObjectURL(url);
  };

  return (
    <div className="space-y-6">
      {/* Header + CSV Export */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
        <div>
          <h1 className="text-2xl font-extrabold text-[#17103D]">
            Global Growth &amp; Marketing
          </h1>
          <p className="text-sm text-slate-500">
            Installs, Referrals, Host Recruitment, Campaigns, Influencers &amp; Retention
          </p>
        </div>
        <div className="flex items-center gap-2.5">
          {isDemo && (
            <span className="px-3 py-1.5 rounded-full bg-amber-50 border border-amber-200 text-amber-800 text-xs font-extrabold">
              Demo Mode Analytics
            </span>
          )}
          <button
            type="button"
            onClick={exportCsvReport}
            className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-[#17103D] text-white text-xs font-bold hover:opacity-90 cursor-pointer"
          >
            <Download className="w-4 h-4" />
            Export CSV Report
          </button>
        </div>
      </div>

      {/* Navigation Tabs */}
      <div className="flex flex-wrap gap-2">
        {(
          [
            ['downloads', 'Download Analytics'],
            ['markets', '9 Markets & Controls'],
            ['referrals', 'Referrals'],
            ['hosts', 'Host Recruitment'],
            ['campaigns', 'Social Campaigns'],
            ['influencers', 'Influencers'],
            ['content', 'Content & Push'],
            ['retention', 'Retention'],
            ['monetization', 'Monetization & ROI'],
            ['automation', 'Automation & Alerts'],
          ] as const
        ).map(([id, label]) => (
          <button
            key={id}
            type="button"
            onClick={() => setActiveTab(id)}
            className={`px-3.5 py-2 rounded-xl text-xs font-extrabold transition cursor-pointer ${
              activeTab === id
                ? 'bg-[#7138F5] text-white shadow-sm'
                : 'bg-white text-slate-600 border border-slate-200 hover:bg-slate-50'
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      {/* 1. GLOBAL DOWNLOAD ANALYTICS */}
      {activeTab === 'downloads' && (
        <div className="space-y-5">
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
            <MetricBox label="Total Installs" value="125,480" sub="+14.2% MoM" icon={<Globe2 className="w-4 h-4 text-[#2563EB]" />} />
            <MetricBox label="Daily Installs" value="1,842" sub="Today (Android)" icon={<TrendingUp className="w-4 h-4 text-[#10B981]" />} />
            <MetricBox label="Monthly Installs" value="34,910" sub="Last 30 days" icon={<BarChart3 className="w-4 h-4 text-[#7138F5]" />} />
            <MetricBox label="Organic Share" value="64.0%" sub="36% Paid + Referral" icon={<Share2 className="w-4 h-4 text-amber-500" />} />
          </div>

          <div className="grid grid-cols-1 lg:grid-cols-12 gap-5">
            <div className="lg:col-span-8 bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs">
              <h2 className="text-sm font-extrabold text-[#17103D] mb-4">
                Country-wise Downloads
              </h2>
              <div className="h-60">
                <ResponsiveContainer width="100%" height="100%">
                  <BarChart data={COUNTRY_DOWNLOADS}>
                    <XAxis dataKey="country" axisLine={false} tickLine={false} />
                    <YAxis axisLine={false} tickLine={false} tickFormatter={(v) => `${Math.round(v / 1000)}K`} />
                    <Tooltip />
                    <Bar dataKey="installs" fill="#7138F5" radius={[8, 8, 0, 0]} />
                  </BarChart>
                </ResponsiveContainer>
              </div>
            </div>

            <div className="lg:col-span-4 bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs">
              <h2 className="text-sm font-extrabold text-[#17103D] mb-4">
                Organic vs Paid Installs
              </h2>
              <div className="h-44">
                <ResponsiveContainer width="100%" height="100%">
                  <PieChart>
                    <Pie data={INSTALL_SOURCE_DATA} dataKey="value" innerRadius={42} outerRadius={64} stroke="none">
                      {INSTALL_SOURCE_DATA.map((d) => (
                        <Cell key={d.name} fill={d.color} />
                      ))}
                    </Pie>
                    <Tooltip />
                  </PieChart>
                </ResponsiveContainer>
              </div>
              <div className="space-y-1.5 mt-2 text-xs">
                {INSTALL_SOURCE_DATA.map((d) => (
                  <div key={d.name} className="flex items-center justify-between font-bold">
                    <span className="flex items-center gap-2 text-slate-600">
                      <span className="w-2.5 h-2.5 rounded-full" style={{ backgroundColor: d.color }} />
                      {d.name}
                    </span>
                    <span className="text-[#17103D]">{d.value}%</span>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </div>
      )}

      {/* 2. REFERRAL MANAGEMENT */}
      {activeTab === 'referrals' && (
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
          <h2 className="text-sm font-extrabold text-[#17103D] mb-4">
            Referral Leaderboard &amp; Fraud Review
          </h2>
          <table className="w-full text-left border-collapse min-w-[640px] text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-slate-400 uppercase text-[11px]">
                <th className="py-2">User</th>
                <th className="py-2">Code</th>
                <th className="py-2">Invites</th>
                <th className="py-2">Reward</th>
                <th className="py-2">Fraud Risk</th>
                <th className="py-2 text-right">Action</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {referrals.map((r) => (
                <tr key={r.id}>
                  <td className="py-3 font-bold text-[#17103D]">{r.user}</td>
                  <td className="py-3 font-mono text-[#7138F5] font-bold">{r.code}</td>
                  <td className="py-3 font-bold">{r.invites}</td>
                  <td className="py-3 font-bold">{r.rewardDiamonds} 💎</td>
                  <td className="py-3">
                    <span className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-full font-bold text-[10px] ${r.fraudRisk === 'High' ? 'bg-red-100 text-red-700' : 'bg-emerald-50 text-emerald-700'}`}>
                      {r.fraudRisk === 'High' && <AlertTriangle className="w-3 h-3" />}
                      {r.fraudRisk}
                    </span>
                  </td>
                  <td className="py-3 text-right">
                    {r.status === 'Pending' ? (
                      <div className="inline-flex gap-1.5">
                        <button
                          type="button"
                          onClick={() => setReferrals((prev) => prev.map((x) => (x.id === r.id ? { ...x, status: 'Approved' } : x)))}
                          className="px-2.5 py-1 rounded-lg bg-emerald-50 text-[#10B981] font-bold cursor-pointer"
                        >
                          Approve
                        </button>
                        <button
                          type="button"
                          onClick={() => setReferrals((prev) => prev.map((x) => (x.id === r.id ? { ...x, status: 'Rejected' } : x)))}
                          className="px-2.5 py-1 rounded-lg bg-red-50 text-[#EF4444] font-bold cursor-pointer"
                        >
                          Reject
                        </button>
                      </div>
                    ) : (
                      <span className="font-bold text-slate-500">{r.status}</span>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* 3. HOST RECRUITMENT */}
      {activeTab === 'hosts' && (
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
          <h2 className="text-sm font-extrabold text-[#17103D] mb-4">
            Country-wise Host &amp; Agency Applications
          </h2>
          <table className="w-full text-left border-collapse min-w-[600px] text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-slate-400 uppercase text-[11px]">
                <th className="py-2">Applicant</th>
                <th className="py-2">Country</th>
                <th className="py-2">Agency</th>
                <th className="py-2">Hrs/Wk</th>
                <th className="py-2 text-right">Status / Action</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {hostApps.map((h) => (
                <tr key={h.id}>
                  <td className="py-3 font-bold text-[#17103D]">{h.applicant}</td>
                  <td className="py-3 text-slate-600">{h.country}</td>
                  <td className="py-3 text-slate-600">{h.agency}</td>
                  <td className="py-3 font-bold">{h.hoursPerWeek}h</td>
                  <td className="py-3 text-right">
                    {h.status === 'Pending' ? (
                      <div className="inline-flex gap-1.5">
                        <button
                          type="button"
                          onClick={() => setHostApps((prev) => prev.map((x) => (x.id === h.id ? { ...x, status: 'Approved' } : x)))}
                          className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-emerald-50 text-[#10B981] font-bold cursor-pointer"
                        >
                          <CheckCircle2 className="w-3.5 h-3.5" /> Approve
                        </button>
                        <button
                          type="button"
                          onClick={() => setHostApps((prev) => prev.map((x) => (x.id === h.id ? { ...x, status: 'Rejected' } : x)))}
                          className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-red-50 text-[#EF4444] font-bold cursor-pointer"
                        >
                          <XCircle className="w-3.5 h-3.5" /> Reject
                        </button>
                      </div>
                    ) : (
                      <span className="font-bold text-[#10B981]">{h.status}</span>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* 4. CAMPAIGN MANAGEMENT */}
      {activeTab === 'campaigns' && (
        <div className="space-y-5">
          <form onSubmit={handleCreateCampaign} className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs grid grid-cols-1 sm:grid-cols-5 gap-3 items-end">
            <div className="sm:col-span-2">
              <label className="block text-[11px] font-bold text-slate-500 mb-1">Campaign Name</label>
              <input
                value={newName}
                onChange={(e) => setNewName(e.target.value)}
                placeholder="e.g. Eid Voice Festival"
                className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold"
              />
            </div>
            <div>
              <label className="block text-[11px] font-bold text-slate-500 mb-1">Country</label>
              <select value={newCountry} onChange={(e) => setNewCountry(e.target.value)} className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold">
                <option>Bangladesh</option>
                <option>India</option>
                <option>Saudi Arabia</option>
                <option>Philippines</option>
                <option>Nigeria</option>
              </select>
            </div>
            <div>
              <label className="block text-[11px] font-bold text-slate-500 mb-1">Budget (BDT)</label>
              <input
                type="number"
                value={newBudget}
                onChange={(e) => setNewBudget(e.target.value)}
                className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold"
              />
            </div>
            <button type="submit" className="inline-flex items-center justify-center gap-1.5 py-2.5 px-4 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer">
              <Plus className="w-4 h-4" /> Create
            </button>
          </form>

          <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
            <table className="w-full text-left border-collapse min-w-[640px] text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-slate-400 uppercase text-[11px]">
                  <th className="py-2">Campaign</th>
                  <th className="py-2">Target</th>
                  <th className="py-2">Budget</th>
                  <th className="py-2">Installs</th>
                  <th className="py-2">Conv.</th>
                  <th className="py-2 text-right">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {campaigns.map((c) => (
                  <tr key={c.id}>
                    <td className="py-3 font-bold text-[#17103D]">{c.name}</td>
                    <td className="py-3 text-slate-600">{c.country} ({c.language})</td>
                    <td className="py-3 font-bold">৳ {c.budgetBdt.toLocaleString()}</td>
                    <td className="py-3 font-bold">{c.installs.toLocaleString()}</td>
                    <td className="py-3 font-bold text-[#10B981]">{c.conversionPct}%</td>
                    <td className="py-3 text-right">
                      <span className="px-2.5 py-0.5 rounded-full bg-purple-50 text-[#7138F5] font-bold text-[10px]">{c.status}</span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}

      {/* 5. INFLUENCER MANAGEMENT */}
      {activeTab === 'influencers' && (
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
          <h2 className="text-sm font-extrabold text-[#17103D] mb-4">Influencer Promo Codes &amp; Attributed Installs</h2>
          <table className="w-full text-left border-collapse min-w-[600px] text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-slate-400 uppercase text-[11px]">
                <th className="py-2">Influencer</th>
                <th className="py-2">Platform</th>
                <th className="py-2">Region</th>
                <th className="py-2">Promo Code</th>
                <th className="py-2">Installs</th>
                <th className="py-2 text-right">ROI</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {INFLUENCERS.map((inf) => (
                <tr key={inf.promo}>
                  <td className="py-3 font-bold text-[#17103D]">{inf.name}</td>
                  <td className="py-3 text-slate-600">{inf.platform}</td>
                  <td className="py-3 text-slate-600">{inf.country}</td>
                  <td className="py-3 font-mono font-bold text-[#7138F5]">{inf.promo}</td>
                  <td className="py-3 font-bold">{inf.installs.toLocaleString()}</td>
                  <td className="py-3 text-right font-extrabold text-[#10B981]">{inf.roi}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* 6. USER RETENTION ANALYTICS */}
      {activeTab === 'retention' && (
        <div className="space-y-5">
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
            <MetricBox label="DAU" value="25,842" sub="Daily Active Users" icon={<Users className="w-4 h-4 text-[#7138F5]" />} />
            <MetricBox label="WAU" value="68,410" sub="Weekly Active Users" icon={<UserCheck className="w-4 h-4 text-[#2563EB]" />} />
            <MetricBox label="MAU" value="112,900" sub="Monthly Active Users" icon={<Globe2 className="w-4 h-4 text-[#10B981]" />} />
            <MetricBox label="D1 / D7 / D30" value="48% / 28% / 17%" sub="Cohort Retention" icon={<TrendingUp className="w-4 h-4 text-amber-500" />} />
          </div>
          <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs">
            <h2 className="text-sm font-extrabold text-[#17103D] mb-4">Retention Curve (%)</h2>
            <div className="h-60">
              <ResponsiveContainer width="100%" height="100%">
                <LineChart data={RETENTION_DATA}>
                  <XAxis dataKey="day" axisLine={false} tickLine={false} />
                  <YAxis axisLine={false} tickLine={false} unit="%" />
                  <Tooltip />
                  <Line type="monotone" dataKey="retention" stroke="#7138F5" strokeWidth={3} dot={{ r: 4 }} />
                </LineChart>
              </ResponsiveContainer>
            </div>
          </div>
        </div>
      )}

      {/* 7. MONETIZATION ANALYTICS */}
      {activeTab === 'monetization' && (
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
          <MetricBox label="Diamond Sales" value="$168,420" sub="Demo Mode" icon={<Megaphone className="w-4 h-4 text-[#7138F5]" />} />
          <MetricBox label="Paying Users" value="8,420" sub="6.7% of total" icon={<Users className="w-4 h-4 text-[#2563EB]" />} />
          <MetricBox label="ARPPU" value="$20.00" sub="Avg Revenue / Paying User" icon={<TrendingUp className="w-4 h-4 text-[#10B981]" />} />
          <MetricBox label="Campaign ROI" value="3.1x" sub="Blended Return" icon={<BarChart3 className="w-4 h-4 text-amber-500" />} />
        </div>
      )}

      {/* 8. 9 TARGET MARKETS & ADMIN COUNTRY CONTROLS */}
      {activeTab === 'markets' && (
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
          <div className="flex flex-wrap items-center justify-between gap-2 mb-4">
            <div>
              <h2 className="text-sm font-extrabold text-[#17103D]">
                9 Target Markets (BD, IN, PK, ID, MY, SA, NG, KE, GH)
              </h2>
              <p className="text-[11px] text-slate-500">
                Connect Google Play Console &amp; Firebase Analytics for live attribution. Currently showing Demo Mode figures.
              </p>
            </div>
          </div>
          <table className="w-full text-left border-collapse min-w-[640px] text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-slate-400 uppercase text-[11px]">
                <th className="py-2">Country</th>
                <th className="py-2">DAU</th>
                <th className="py-2">MAU</th>
                <th className="py-2">D7 Retention</th>
                <th className="py-2">Revenue (USD)</th>
                <th className="py-2 text-right">Market Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {markets.map((m) => (
                <tr key={m.code}>
                  <td className="py-3 font-bold text-[#17103D]">{m.flag} {m.name}</td>
                  <td className="py-3 font-semibold">{m.dau.toLocaleString()}</td>
                  <td className="py-3 font-semibold">{m.mau.toLocaleString()}</td>
                  <td className="py-3 font-bold text-[#7138F5]">{m.d7Pct}%</td>
                  <td className="py-3 font-extrabold text-[#17103D]">${m.revenueUsd.toLocaleString()}</td>
                  <td className="py-3 text-right">
                    <button
                      type="button"
                      onClick={() =>
                        setMarkets((prev) =>
                          prev.map((x) => (x.code === m.code ? { ...x, enabled: !x.enabled } : x))
                        )
                      }
                      className={`px-3 py-1 rounded-full text-[11px] font-bold cursor-pointer ${
                        m.enabled ? 'bg-emerald-50 text-[#10B981]' : 'bg-slate-100 text-slate-500'
                      }`}
                    >
                      {m.enabled ? 'Enabled' : 'Disabled'}
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* 9. CONTENT, BANNERS & PUSH NOTIFICATIONS */}
      {activeTab === 'content' && (
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs space-y-4">
          <h2 className="text-sm font-extrabold text-[#17103D]">
            Promotional Banners, Daily Video Campaigns &amp; Push Notifications
          </h2>
          <div className="flex flex-col sm:flex-row gap-2.5">
            <input
              value={pushMessage}
              onChange={(e) => setPushMessage(e.target.value)}
              placeholder="Write a country-specific push announcement or event alert..."
              className="flex-1 px-3.5 py-2.5 rounded-xl border border-slate-200 text-xs font-semibold"
            />
            <button
              type="button"
              onClick={() => {
                if (!pushMessage.trim()) return;
                setPushLog((prev) => [`Scheduled Push: "${pushMessage.trim()}"`, ...prev]);
                setPushMessage('');
              }}
              className="px-4 py-2.5 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer"
            >
              Schedule Push
            </button>
          </div>
          <div className="space-y-2">
            {pushLog.map((item, i) => (
              <div key={i} className="p-3 rounded-xl bg-[#F4F6FC] text-xs font-medium text-slate-700">
                {item}
              </div>
            ))}
          </div>
        </div>
      )}

      {/* 10. AUTOMATION, ALERTS & GROWTH SETTINGS */}
      {activeTab === 'automation' && (
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs space-y-4">
          <h2 className="text-sm font-extrabold text-[#17103D]">
            Growth Automation, Fraud Alerts &amp; Reward Controls
          </h2>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-3 text-xs">
            <label className="flex items-center justify-between p-3.5 rounded-xl bg-[#F4F6FC] font-bold text-[#17103D]">
              <span>Daily &amp; Weekly Automated Growth Reports</span>
              <input type="checkbox" checked={dailyReportEnabled} onChange={(e) => setDailyReportEnabled(e.target.checked)} />
            </label>
            <label className="flex items-center justify-between p-3.5 rounded-xl bg-[#F4F6FC] font-bold text-[#17103D]">
              <span>Referral Fraud Detection Alerts</span>
              <input type="checkbox" checked={fraudAlertsEnabled} onChange={(e) => setFraudAlertsEnabled(e.target.checked)} />
            </label>
            <label className="flex items-center justify-between p-3.5 rounded-xl bg-[#F4F6FC] font-bold text-[#17103D]">
              <span>Inactive User Win-Back Push Notifications</span>
              <input type="checkbox" checked={inactivePushEnabled} onChange={(e) => setInactivePushEnabled(e.target.checked)} />
            </label>
            <div className="flex items-center justify-between p-3.5 rounded-xl bg-[#F4F6FC] font-bold text-[#17103D]">
              <span>Referral Reward (Diamonds / Invite)</span>
              <input
                type="number"
                value={referralRewardDiamonds}
                onChange={(e) => setReferralRewardDiamonds(Number(e.target.value) || 0)}
                className="w-20 px-2 py-1 rounded-lg border border-slate-300 bg-white text-right"
              />
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

function MetricBox({
  label,
  value,
  sub,
  icon,
}: {
  label: string;
  value: string;
  sub: string;
  icon: React.ReactNode;
}) {
  return (
    <div className="bg-white rounded-2xl p-4 border border-slate-200/70 shadow-xs">
      <div className="flex items-center justify-between mb-1">
        <span className="text-xs font-bold text-slate-500">{label}</span>
        {icon}
      </div>
      <div className="text-xl font-extrabold text-[#17103D]">{value}</div>
      <div className="text-[11px] font-semibold text-slate-400 mt-0.5">{sub}</div>
    </div>
  );
}
