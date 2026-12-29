import { useState } from 'react';
import {
  BarChart3,
  Clock,
  DollarSign,
  Download,
  FileSpreadsheet,
  FileText,
  Filter,
  Gem,
  Gift,
  Globe,
  Home,
  PieChart as PieIcon,
  TrendingUp,
  Trophy,
  Users,
  X,
} from 'lucide-react';
import {
  CartesianGrid,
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

type ReportTab = 'User Reports' | 'Revenue Reports' | 'Recharge Reports' | 'Withdrawal Reports' | 'Diamond Reports' | 'Gift Reports';

interface DetailedReportRow {
  id: number;
  type: string;
  period: string;
  total: string;
  growth: string;
  positive: boolean;
}

const GROWTH_DATA = {
  '7D': [
    { date: 'Mon', revenue: 210, users: 145, diamonds: 78 },
    { date: 'Tue', revenue: 245, users: 172, diamonds: 96 },
    { date: 'Wed', revenue: 238, users: 168, diamonds: 92 },
    { date: 'Thu', revenue: 290, users: 215, diamonds: 124 },
    { date: 'Fri', revenue: 340, users: 258, diamonds: 152 },
    { date: 'Sat', revenue: 392, users: 305, diamonds: 184 },
    { date: 'Sun', revenue: 376, users: 294, diamonds: 175 },
  ],
  '30D': [
    { date: 'Dec 1', revenue: 195, users: 128, diamonds: 55 },
    { date: 'Dec 7', revenue: 272, users: 198, diamonds: 112 },
    { date: 'Dec 14', revenue: 338, users: 262, diamonds: 164 },
    { date: 'Dec 21', revenue: 365, users: 288, diamonds: 182 },
    { date: 'Dec 30', revenue: 408, users: 325, diamonds: 196 },
  ],
  '90D': [
    { date: 'Oct', revenue: 260, users: 185, diamonds: 98 },
    { date: 'Nov', revenue: 342, users: 265, diamonds: 148 },
    { date: 'Dec', revenue: 408, users: 325, diamonds: 196 },
  ],
  '1Y': [
    { date: 'Q1', revenue: 180, users: 120, diamonds: 64 },
    { date: 'Q2', revenue: 255, users: 190, diamonds: 108 },
    { date: 'Q3', revenue: 330, users: 255, diamonds: 154 },
    { date: 'Q4', revenue: 408, users: 325, diamonds: 196 },
  ],
};

const REPORT_CATEGORIES = [
  { name: 'In-App Purchase', value: 42.6, color: '#7C3AED' },
  { name: 'Gifts', value: 28.4, color: '#0EA5E9' },
  { name: 'Games', value: 18.7, color: '#22C55E' },
  { name: 'Others', value: 10.3, color: '#F59E0B' },
];

const TOP_COUNTRIES = [
  { rank: 1, flag: '🇧🇩', name: 'Bangladesh', share: '38.5%' },
  { rank: 2, flag: '🇮🇳', name: 'India', share: '24.2%' },
  { rank: 3, flag: '🇮🇩', name: 'Indonesia', share: '12.7%' },
  { rank: 4, flag: '🇵🇰', name: 'Pakistan', share: '8.9%' },
  { rank: 5, flag: '🇺🇸', name: 'USA', share: '6.1%' },
];

const DETAILED_REPORTS_BY_TAB: Record<ReportTab, DetailedReportRow[]> = {
  'User Reports': [
    { id: 1, type: 'New Users', period: 'Dec 2026', total: '248,720', growth: '+12.5%', positive: true },
    { id: 2, type: 'Active Users', period: 'Dec 2026', total: '1,842,300', growth: '+14.8%', positive: true },
    { id: 3, type: 'Premium Users', period: 'Dec 2026', total: '682,410', growth: '+16.1%', positive: true },
    { id: 4, type: 'Banned Users', period: 'Dec 2026', total: '12,450', growth: '-3.2%', positive: false },
  ],
  'Revenue Reports': [
    { id: 1, type: 'Google Play Billing', period: 'Dec 2026', total: '$284,200', growth: '+18.4%', positive: true },
    { id: 2, type: 'VIP Subscriptions', period: 'Dec 2026', total: '$112,450', growth: '+15.2%', positive: true },
    { id: 3, type: 'Game Entry Fees', period: 'Dec 2026', total: '$86,100', growth: '+14.1%', positive: true },
    { id: 4, type: 'Refunds Issued', period: 'Dec 2026', total: '$14,320', growth: '-2.1%', positive: false },
  ],
  'Recharge Reports': [
    { id: 1, type: '100 Diamonds Pack', period: 'Dec 2026', total: '142,300 orders', growth: '+11.2%', positive: true },
    { id: 2, type: '550 Diamonds Pack', period: 'Dec 2026', total: '84,120 orders', growth: '+16.8%', positive: true },
    { id: 3, type: '1,200 Diamonds Pack', period: 'Dec 2026', total: '41,850 orders', growth: '+19.4%', positive: true },
    { id: 4, type: 'Failed Payments', period: 'Dec 2026', total: '1,240 orders', growth: '-4.5%', positive: false },
  ],
  'Withdrawal Reports': [
    { id: 1, type: 'Approved Host Payouts', period: 'Dec 2026', total: '$156,870', growth: '+12.1%', positive: true },
    { id: 2, type: 'Pending Host Requests', period: 'Dec 2026', total: '$30,300', growth: '+5.4%', positive: true },
    { id: 3, type: 'Agency Commissions', period: 'Dec 2026', total: '$48,720', growth: '+16.5%', positive: true },
    { id: 4, type: 'Rejected Requests', period: 'Dec 2026', total: '$2,150', growth: '-1.8%', positive: false },
  ],
  'Diamond Reports': [
    { id: 1, type: 'Diamonds Minted (Verified)', period: 'Dec 2026', total: '12.5M 💎', growth: '+14.2%', positive: true },
    { id: 2, type: 'Diamonds Spent on Gifts', period: 'Dec 2026', total: '8.7M 💎', growth: '+13.6%', positive: true },
    { id: 3, type: 'Diamonds Spent on VIP', period: 'Dec 2026', total: '2.1M 💎', growth: '+17.9%', positive: true },
    { id: 4, type: 'Circulating Balance', period: 'Dec 2026', total: '1.7M 💎', growth: '+6.3%', positive: true },
  ],
  'Gift Reports': [
    { id: 1, type: 'Rose & Popular Gifts', period: 'Dec 2026', total: '5.2M sent', growth: '+14.5%', positive: true },
    { id: 2, type: 'Animated Car & Rocket', period: 'Dec 2026', total: '1.9M sent', growth: '+21.3%', positive: true },
    { id: 3, type: 'Premium Dragon & Heart', period: 'Dec 2026', total: '420K sent', growth: '+24.8%', positive: true },
    { id: 4, type: 'Host Gift Commission', period: 'Dec 2026', total: '$320,540', growth: '+14.8%', positive: true },
  ],
};

const DAU_SPARK = [
  { day: 'Mon', v: 1.05 },
  { day: 'Tue', v: 1.52 },
  { day: 'Wed', v: 1.44 },
  { day: 'Thu', v: 1.82 },
  { day: 'Fri', v: 2.08 },
  { day: 'Sat', v: 2.15 },
];

export function ReportsAuditModule() {
  const [range, setRange] = useState<'7D' | '30D' | '90D' | '1Y'>('30D');
  const [reportTab, setReportTab] = useState<ReportTab>('User Reports');
  const [filterPeriod, setFilterPeriod] = useState('Last 30 Days');
  const [filterCountry, setFilterCountry] = useState('All Countries');
  const [filterPlatform, setFilterPlatform] = useState('All Platforms');
  const [inspectRow, setInspectRow] = useState<DetailedReportRow | null>(null);
  const [toast, setToast] = useState<string | null>(null);

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 4000);
  };

  const handleExport = (format: 'PDF' | 'Excel' | 'CSV' | 'All') => {
    const rows = DETAILED_REPORTS_BY_TAB[reportTab];
    const headers = ['Type', 'Period', 'Total', 'Growth'];
    const csv = [headers.join(','), ...rows.map((r) => [`"${r.type}"`, r.period, `"${r.total}"`, r.growth].join(','))].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `myvoice-${reportTab.toLowerCase().replace(/\s+/g, '-')}.${format === 'CSV' ? 'csv' : format === 'Excel' ? 'xls' : 'txt'}`;
    a.click();
    URL.revokeObjectURL(url);
    notify(`Exported ${reportTab} (${format}) for ${filterCountry} · ${filterPeriod}.`);
  };

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#4F46E5] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <BarChart3 className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Reports &amp; Analytics
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Track performance, analyze growth, and generate detailed reports.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">Reports &amp; Analytics</span>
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
        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#7C3AED] to-[#5B21B6] shadow-md shadow-purple-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-purple-100">Total Users</span>
            <Users className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">2,548,320</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.5%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#06B6D4] to-[#2563EB] shadow-md shadow-blue-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-cyan-100">Total Revenue</span>
            <DollarSign className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$482,750</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +16.8%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Total Diamonds</span>
            <Gem className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">12.5M</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +14.2%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">Total Gifts</span>
            <Gift className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">8.7M</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +13.6%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] shadow-md shadow-pink-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-pink-100">Total Matches</span>
            <Trophy className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">245,860</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +11.9%
          </div>
        </div>
      </div>

      {/* Row 1: Revenue & User Growth + Report Categories + Top Countries */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Revenue & User Growth (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between gap-2 flex-wrap">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <TrendingUp className="w-4 h-4 text-[#7138F5]" />
              Revenue &amp; User Growth
            </h2>
            <div className="flex items-center gap-1 bg-slate-100 p-0.5 rounded-lg">
              {(['7D', '30D', '90D', '1Y'] as const).map((r) => (
                <button
                  key={r}
                  onClick={() => setRange(r)}
                  className={`px-2.5 py-1 rounded-md text-[11px] font-bold cursor-pointer ${
                    range === r ? 'bg-[#7138F5] text-white' : 'text-slate-600'
                  }`}
                >
                  {r}
                </button>
              ))}
            </div>
          </div>

          <div className="flex items-center gap-3 text-[10px] font-bold text-slate-500">
            <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-[#7C3AED]" /> Revenue</span>
            <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-[#0EA5E9]" /> Users</span>
            <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-[#22C55E]" /> Diamonds</span>
          </div>

          <div className="h-44 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={GROWTH_DATA[range]} margin={{ top: 5, right: 8, left: -20, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
                <XAxis dataKey="date" tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <YAxis tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <Tooltip contentStyle={{ borderRadius: 10, fontSize: 11 }} />
                <Line type="monotone" dataKey="revenue" stroke="#7C3AED" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="users" stroke="#0EA5E9" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="diamonds" stroke="#22C55E" strokeWidth={2.5} dot={{ r: 3 }} />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Report Categories Donut (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <PieIcon className="w-4 h-4 text-[#7138F5]" />
              Report Categories
            </h2>
            <span className="text-xs font-bold text-[#7138F5]">Breakdown</span>
          </div>
          <div className="grid grid-cols-2 items-center gap-2">
            <div className="h-44 relative">
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie data={REPORT_CATEGORIES} dataKey="value" innerRadius={44} outerRadius={68} paddingAngle={3}>
                    {REPORT_CATEGORIES.map((c) => (
                      <Cell key={c.name} fill={c.color} />
                    ))}
                  </Pie>
                  <Tooltip />
                </PieChart>
              </ResponsiveContainer>
              <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none text-center">
                <span className="text-[10px] text-slate-400">Total</span>
                <span className="text-sm font-black text-[#17103D]">$482,750</span>
                <span className="text-[9px] text-slate-400">Revenue</span>
              </div>
            </div>
            <div className="space-y-2.5 text-xs">
              {REPORT_CATEGORIES.map((c) => (
                <div key={c.name} className="flex items-center justify-between">
                  <span className="flex items-center gap-1.5 text-slate-600 font-semibold">
                    <span className="w-2.5 h-2.5 rounded-full" style={{ backgroundColor: c.color }} />
                    {c.name}
                  </span>
                  <span className="font-extrabold text-[#17103D]">{c.value}%</span>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* Top Countries (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Globe className="w-4 h-4 text-[#7138F5]" />
              Top Countries
            </h2>
            <span className="text-xs font-bold text-[#7138F5]">Share</span>
          </div>
          <div className="space-y-2.5">
            {TOP_COUNTRIES.map((c) => (
              <div key={c.rank} className="flex items-center justify-between p-2 rounded-xl bg-slate-50/70 text-xs">
                <div className="flex items-center gap-2">
                  <span className="w-4 font-extrabold text-slate-400">{c.rank}</span>
                  <span>{c.flag}</span>
                  <span className="font-bold text-[#17103D]">{c.name}</span>
                </div>
                <span className="font-extrabold text-[#17103D]">{c.share}</span>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Row 2: Detailed Reports (7 cols) + Analytics Overview (5 cols) */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Detailed Reports (7 cols) */}
        <div className="xl:col-span-7 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3.5">
          <h2 className="text-base font-extrabold text-[#17103D]">Detailed Reports</h2>
          <div className="flex items-center gap-1.5 flex-wrap">
            {(Object.keys(DETAILED_REPORTS_BY_TAB) as ReportTab[]).map((t) => (
              <button
                key={t}
                onClick={() => setReportTab(t)}
                className={`px-3 py-1.5 rounded-xl text-[11px] font-bold transition cursor-pointer ${
                  reportTab === t
                    ? 'bg-[#7138F5] text-white shadow-xs'
                    : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
                }`}
              >
                {t}
              </button>
            ))}
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">#</th>
                  <th className="py-2">Type</th>
                  <th className="py-2">Period</th>
                  <th className="py-2">Total</th>
                  <th className="py-2">Growth</th>
                  <th className="py-2 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {DETAILED_REPORTS_BY_TAB[reportTab].map((row) => (
                  <tr key={row.id} className="hover:bg-slate-50/70">
                    <td className="py-2.5 font-bold text-slate-400">{row.id}</td>
                    <td className="py-2.5 font-bold text-[#17103D]">{row.type}</td>
                    <td className="py-2.5 text-slate-500">{row.period}</td>
                    <td className="py-2.5 font-extrabold text-[#17103D]">{row.total}</td>
                    <td className={`py-2.5 font-extrabold ${row.positive ? 'text-emerald-600' : 'text-rose-600'}`}>
                      {row.positive ? '↑' : '↓'} {row.growth}
                    </td>
                    <td className="py-2.5 text-right">
                      <button
                        onClick={() => setInspectRow(row)}
                        className="px-3 py-1 rounded-lg bg-purple-50 text-[#7138F5] text-[11px] font-bold hover:bg-purple-100 cursor-pointer"
                      >
                        View
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Analytics Overview (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-4">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D]">Analytics Overview</h2>
            <span className="text-xs font-bold text-[#7138F5]">Live Metrics</span>
          </div>

          <div className="grid grid-cols-2 sm:grid-cols-4 gap-2">
            <div className="p-2.5 rounded-xl bg-purple-50 border border-purple-100 text-center">
              <Users className="w-4 h-4 mx-auto text-[#7138F5] mb-1" />
              <div className="text-[10px] text-slate-500">Daily Active</div>
              <div className="text-xs font-black text-[#17103D]">1,842,300</div>
              <div className="text-[10px] font-bold text-emerald-600">↑ +14.8%</div>
            </div>
            <div className="p-2.5 rounded-xl bg-sky-50 border border-sky-100 text-center">
              <Gem className="w-4 h-4 mx-auto text-blue-600 mb-1" />
              <div className="text-[10px] text-slate-500">Daily Revenue</div>
              <div className="text-xs font-black text-[#17103D]">$98,750</div>
              <div className="text-[10px] font-bold text-emerald-600">↑ +17.2%</div>
            </div>
            <div className="p-2.5 rounded-xl bg-emerald-50 border border-emerald-100 text-center">
              <Gift className="w-4 h-4 mx-auto text-emerald-600 mb-1" />
              <div className="text-[10px] text-slate-500">Daily Gifts</div>
              <div className="text-xs font-black text-[#17103D]">2.5M</div>
              <div className="text-[10px] font-bold text-emerald-600">↑ +15.6%</div>
            </div>
            <div className="p-2.5 rounded-xl bg-amber-50 border border-amber-100 text-center">
              <Clock className="w-4 h-4 mx-auto text-amber-600 mb-1" />
              <div className="text-[10px] text-slate-500">Avg. Session</div>
              <div className="text-xs font-black text-[#17103D]">32 min</div>
              <div className="text-[10px] font-bold text-emerald-600">↑ +8.3%</div>
            </div>
          </div>

          <div className="h-32 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={DAU_SPARK} margin={{ top: 5, right: 8, left: -24, bottom: 0 }}>
                <XAxis dataKey="day" tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <YAxis tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <Tooltip contentStyle={{ borderRadius: 10, fontSize: 11 }} />
                <Line type="monotone" dataKey="v" stroke="#7138F5" strokeWidth={2.5} dot={{ r: 3 }} />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </div>
      </div>

      {/* Row 3: Export Center + Quick Filters + Promo Banner */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Export Center (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div>
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Download className="w-4 h-4 text-[#7138F5]" />
              Export Center
            </h2>
            <p className="text-[11px] text-slate-400">Download reports in multiple formats</p>
          </div>
          <div className="grid grid-cols-2 sm:grid-cols-4 xl:grid-cols-2 gap-2">
            <button onClick={() => handleExport('PDF')} className="py-2 px-3 rounded-xl bg-emerald-500 text-white text-xs font-bold hover:bg-emerald-600 flex items-center justify-center gap-1.5 cursor-pointer">
              <FileText className="w-3.5 h-3.5" /> Export PDF
            </button>
            <button onClick={() => handleExport('Excel')} className="py-2 px-3 rounded-xl bg-blue-500 text-white text-xs font-bold hover:bg-blue-600 flex items-center justify-center gap-1.5 cursor-pointer">
              <FileSpreadsheet className="w-3.5 h-3.5" /> Export Excel
            </button>
            <button onClick={() => handleExport('CSV')} className="py-2 px-3 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] flex items-center justify-center gap-1.5 cursor-pointer">
              <Download className="w-3.5 h-3.5" /> Export CSV
            </button>
            <button onClick={() => handleExport('All')} className="py-2 px-3 rounded-xl bg-amber-500 text-white text-xs font-bold hover:bg-amber-600 flex items-center justify-center gap-1.5 cursor-pointer">
              <Download className="w-3.5 h-3.5" /> Export All
            </button>
          </div>
        </div>

        {/* Quick Filters (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Filter className="w-4 h-4 text-[#7138F5]" />
            Quick Filters
          </h2>
          <div className="flex flex-wrap items-center gap-2">
            <select value={filterPeriod} onChange={(e) => setFilterPeriod(e.target.value)} className="px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold bg-white">
              <option>Last 30 Days</option>
              <option>Last 7 Days</option>
              <option>Last 90 Days</option>
              <option>This Year</option>
            </select>
            <select value={filterCountry} onChange={(e) => setFilterCountry(e.target.value)} className="px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold bg-white">
              <option>All Countries</option>
              <option>Bangladesh</option>
              <option>India</option>
              <option>Indonesia</option>
              <option>Pakistan</option>
            </select>
            <select value={filterPlatform} onChange={(e) => setFilterPlatform(e.target.value)} className="px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold bg-white">
              <option>All Platforms</option>
              <option>Android (Flutter)</option>
              <option>Web</option>
            </select>
            <button
              onClick={() => notify(`Applied filters: ${filterPeriod} · ${filterCountry} · ${filterPlatform}.`)}
              className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] cursor-pointer"
            >
              Apply Filter
            </button>
          </div>
        </div>

        {/* Fun Star Analytics Banner (3 cols) */}
        <div className="xl:col-span-3 rounded-2xl p-5 text-white bg-gradient-to-br from-[#6D28D9] via-[#5B21B6] to-[#2563EB] flex flex-col justify-between">
          <div>
            <div className="text-base font-black">Fun Star Analytics</div>
            <p className="text-[11px] text-purple-100 mt-1">Smart Insights for a Bigger Growth</p>
          </div>
          <button
            onClick={() => handleExport('All')}
            className="mt-3 w-full py-2 rounded-xl bg-amber-400 text-[#17103D] text-xs font-extrabold hover:brightness-105 cursor-pointer"
          >
            View Full Analytics →
          </button>
        </div>
      </div>

      {/* Detailed Row Inspect Modal */}
      {inspectRow && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">{inspectRow.type}</h3>
              <button onClick={() => setInspectRow(null)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <div className="grid grid-cols-2 gap-3 text-xs">
              <div className="p-3 rounded-xl bg-slate-50"><div className="text-slate-400">Category</div><div className="font-bold">{reportTab}</div></div>
              <div className="p-3 rounded-xl bg-slate-50"><div className="text-slate-400">Period</div><div className="font-bold">{inspectRow.period}</div></div>
              <div className="p-3 rounded-xl bg-slate-50"><div className="text-slate-400">Total</div><div className="font-extrabold text-[#17103D]">{inspectRow.total}</div></div>
              <div className="p-3 rounded-xl bg-slate-50"><div className="text-slate-400">Growth</div><div className={`font-extrabold ${inspectRow.positive ? 'text-emerald-600' : 'text-rose-600'}`}>{inspectRow.growth}</div></div>
            </div>
            <div className="flex justify-end gap-2">
              <button onClick={() => handleExport('CSV')} className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer">Export CSV</button>
              <button onClick={() => setInspectRow(null)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Close</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
