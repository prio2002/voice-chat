import { useState } from 'react';
import {
  Activity,
  ArrowRight,
  BarChart3,
  Calendar,
  Crown,
  Diamond,
  Download,
  Gift,
  Globe2,
  PlusCircle,
  Settings,
  UserPlus,
  Users,
  Wallet,
  Wifi,
} from 'lucide-react';
import {
  Area,
  AreaChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import { GROWTH_SERIES, RECENT_ACTIVITIES } from '../../data/demoData';
import type { AdminSession, DateRangeKey, NavSectionId } from '../../types/admin';

interface MainDashboardProps {
  session: AdminSession;
  globalSearch: string;
  onNavigate: (section: NavSectionId) => void;
  onQuickAction: (
    action: 'add-user' | 'create-room' | 'send-notice' | 'settings'
  ) => void;
}

const TOP_COUNTRIES = [
  { rank: 1, flag: '🇧🇩', name: 'Bangladesh', pct: 32.4, bar: 'bg-[#2563EB]' },
  { rank: 2, flag: '🇮🇳', name: 'India', pct: 24.8, bar: 'bg-[#3B82F6]' },
  { rank: 3, flag: '🇵🇰', name: 'Pakistan', pct: 18.6, bar: 'bg-[#6366F1]' },
  { rank: 4, flag: '🇮🇩', name: 'Indonesia', pct: 10.2, bar: 'bg-[#7138F5]' },
  { rank: 5, flag: '🇲🇾', name: 'Malaysia', pct: 7.1, bar: 'bg-[#8B5CF6]' },
  { rank: 6, flag: '🇸🇦', name: 'Saudi Arabia', pct: 4.9, bar: 'bg-[#A855F7]' },
  { rank: 7, flag: '🌍', name: 'Others', pct: 1.9, bar: 'bg-slate-400' },
];

const RECENT_TXNS = [
  { id: 1, user: 'Riya_Queen', type: 'Diamond Purchase', amount: '৳500', status: 'Success', time: '2 min ago' },
  { id: 2, user: 'Gaming_Boy', type: 'Gift Sent', amount: '৳120', status: 'Pending', time: '3 min ago' },
  { id: 3, user: 'Sweet_Dream', type: 'VIP Purchase', amount: '৳1,000', status: 'Success', time: '5 min ago' },
  { id: 4, user: 'Bangla_Boss', type: 'Recharge', amount: '৳1,000', status: 'Success', time: '7 min ago' },
  { id: 5, user: 'Cute_Pakhi', type: 'Gift Sent', amount: '৳200', status: 'Failed', time: '8 min ago' },
];

const PERFORMERS = {
  Users: [
    { rank: 2, name: 'Gaming_Boy', score: '98,320', unit: 'Points', color: 'from-slate-300 to-slate-400', h: 'h-16' },
    { rank: 1, name: 'Riya_Queen', score: '128,450', unit: 'Points', color: 'from-amber-300 to-amber-500', h: 'h-24' },
    { rank: 3, name: 'Sweet_Dream', score: '85,210', unit: 'Points', color: 'from-orange-300 to-orange-500', h: 'h-14' },
  ],
  Hosts: [
    { rank: 2, name: 'Nadia_Live', score: '৳ 94,200', unit: 'Earned', color: 'from-slate-300 to-slate-400', h: 'h-16' },
    { rank: 1, name: 'Riya_Queen', score: '৳ 125,450', unit: 'Earned', color: 'from-amber-300 to-amber-500', h: 'h-24' },
    { rank: 3, name: 'Rafi_Host', score: '৳ 71,800', unit: 'Earned', color: 'from-orange-300 to-orange-500', h: 'h-14' },
  ],
  Revenue: [
    { rank: 2, name: 'India', score: '$42,910', unit: 'Monthly', color: 'from-slate-300 to-slate-400', h: 'h-16' },
    { rank: 1, name: 'Bangladesh', score: '$61,890', unit: 'Monthly', color: 'from-amber-300 to-amber-500', h: 'h-24' },
    { rank: 3, name: 'Saudi Arabia', score: '$35,420', unit: 'Monthly', color: 'from-orange-300 to-orange-500', h: 'h-14' },
  ],
};

export function MainDashboard({
  session,
  globalSearch,
  onNavigate,
  onQuickAction,
}: MainDashboardProps) {
  const [dateRange, setDateRange] = useState<DateRangeKey>('30d');
  const [chartWindow, setChartWindow] = useState<'7D' | '30D' | '90D' | '1Y'>('30D');
  const [performerTab, setPerformerTab] = useState<'Users' | 'Hosts' | 'Revenue'>('Users');

  const filteredTxns = RECENT_TXNS.filter((t) => {
    const q = globalSearch.trim().toLowerCase();
    if (!q) return true;
    return t.user.toLowerCase().includes(q) || t.type.toLowerCase().includes(q);
  });

  return (
    <div className="space-y-5">
      {/* Header + Date Range */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
        <div>
          <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
            Dashboard
          </h1>
          <p className="text-sm text-slate-500">
            Welcome back, <span className="font-semibold text-[#7138F5]">{session.name}</span>! Here&apos;s what&apos;s happening with Fun Star today.
          </p>
        </div>

        <div className="flex items-center gap-2 bg-white px-3.5 py-2 rounded-xl border border-slate-200 shadow-xs self-start sm:self-auto">
          <Calendar className="w-4 h-4 text-[#7138F5]" />
          <select
            value={dateRange}
            onChange={(e) => setDateRange(e.target.value as DateRangeKey)}
            className="text-xs font-bold text-slate-700 bg-transparent focus:outline-none cursor-pointer"
          >
            <option value="today">Today</option>
            <option value="7d">Last 7 Days</option>
            <option value="30d">Last 30 Days</option>
            <option value="90d">Last 90 Days</option>
          </select>
        </div>
      </div>

      {/* 5 Vibrant Gradient KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-3.5">
        <GradientKpi
          title="Total Downloads"
          value="2,548,320"
          delta="+12.5%"
          gradient="from-[#7138F5] to-[#6366F1]"
          icon={<Download className="w-5 h-5" />}
          onClick={() => onNavigate('growth-marketing')}
        />
        <GradientKpi
          title="Active Users"
          value="1,856,720"
          delta="+15.3%"
          gradient="from-[#0284C7] to-[#06B6D4]"
          icon={<Wifi className="w-5 h-5" />}
          onClick={() => onNavigate('users-all')}
        />
        <GradientKpi
          title="Online Now"
          value="248,650"
          delta="+8.2%"
          gradient="from-[#10B981] to-[#22C55E]"
          icon={<Users className="w-5 h-5" />}
          onClick={() => onNavigate('users-online')}
        />
        <GradientKpi
          title="Total Diamonds"
          value="5,240,500"
          delta="+15.7%"
          gradient="from-[#F59E0B] to-[#EA580C]"
          icon={<Diamond className="w-5 h-5" />}
          onClick={() => onNavigate('finance-recharge')}
        />
        <GradientKpi
          title="Total Revenue"
          value="$42,190"
          delta="+18.7%"
          gradient="from-[#EC4899] to-[#F43F5E]"
          icon={<Wallet className="w-5 h-5" />}
          onClick={() => onNavigate('reports-audit')}
        />
      </div>

      {/* Middle Row: User Growth Trend (5) + Top Countries (4) + Quick Actions (3) */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-4">
        <div className="xl:col-span-5 bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs">
          <div className="flex items-center justify-between gap-2 mb-4">
            <h2 className="text-sm font-extrabold text-[#17103D]">
              User Growth Trend
            </h2>
            <div className="flex items-center gap-1 bg-[#F4F6FC] p-1 rounded-xl">
              {(['7D', '30D', '90D', '1Y'] as const).map((w) => (
                <button
                  key={w}
                  type="button"
                  onClick={() => setChartWindow(w)}
                  className={`px-2 py-1 rounded-lg text-[11px] font-bold transition cursor-pointer ${
                    chartWindow === w
                      ? 'bg-[#7138F5] text-white'
                      : 'text-slate-500 hover:text-[#17103D]'
                  }`}
                >
                  {w}
                </button>
              ))}
            </div>
          </div>
          <div className="h-56 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <AreaChart data={GROWTH_SERIES[chartWindow]}>
                <defs>
                  <linearGradient id="growthFill" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#7138F5" stopOpacity={0.35} />
                    <stop offset="95%" stopColor="#7138F5" stopOpacity={0.02} />
                  </linearGradient>
                </defs>
                <XAxis dataKey="label" axisLine={false} tickLine={false} tick={{ fill: '#64748B', fontSize: 11 }} />
                <YAxis axisLine={false} tickLine={false} tick={{ fill: '#64748B', fontSize: 11 }} tickFormatter={(v) => `${Math.round(v / 1000)}K`} />
                <Tooltip contentStyle={{ backgroundColor: '#17103D', borderRadius: 12, border: 'none', color: '#fff', fontSize: 12 }} />
                <Area type="monotone" dataKey="users" stroke="#7138F5" strokeWidth={3} fill="url(#growthFill)" />
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Top Countries */}
        <div className="xl:col-span-4 bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs">
          <div className="flex items-center justify-between mb-3.5">
            <div className="flex items-center gap-2">
              <Globe2 className="w-4 h-4 text-[#7138F5]" />
              <h2 className="text-sm font-extrabold text-[#17103D]">Top Countries</h2>
            </div>
            <button type="button" onClick={() => onNavigate('country-localization')} className="text-[11px] font-bold text-[#7138F5] hover:underline cursor-pointer">
              Manage →
            </button>
          </div>
          <div className="space-y-2.5">
            {TOP_COUNTRIES.map((c) => (
              <div key={c.name} className="flex items-center gap-2.5 text-xs">
                <span className="w-4 font-bold text-slate-400">{c.rank}</span>
                <span className="w-28 font-bold text-[#17103D] truncate">
                  {c.flag} {c.name}
                </span>
                <div className="flex-1 h-2 rounded-full bg-slate-100 overflow-hidden">
                  <div className={`h-full rounded-full ${c.bar}`} style={{ width: `${Math.min(100, c.pct * 2.5)}%` }} />
                </div>
                <span className="w-11 text-right font-extrabold text-[#17103D]">{c.pct}%</span>
              </div>
            ))}
          </div>
        </div>

        {/* Quick Actions 2x3 Grid */}
        <div className="xl:col-span-3 bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs">
          <div className="flex items-center justify-between mb-3.5">
            <h2 className="text-sm font-extrabold text-[#17103D]">Quick Actions</h2>
            <button type="button" onClick={() => onNavigate('enterprise-control')} className="text-[11px] font-bold text-[#7138F5] hover:underline cursor-pointer">
              View All →
            </button>
          </div>
          <div className="grid grid-cols-2 gap-2.5">
            <QuickTile label="Add User" icon={<UserPlus className="w-4 h-4" />} gradient="from-[#7138F5] to-[#6366F1]" onClick={() => onQuickAction('add-user')} />
            <QuickTile label="Create Room" icon={<PlusCircle className="w-4 h-4" />} gradient="from-[#0284C7] to-[#06B6D4]" onClick={() => onQuickAction('create-room')} />
            <QuickTile label="Upload Studio" icon={<Gift className="w-4 h-4" />} gradient="from-[#10B981] to-[#22C55E]" onClick={() => onNavigate('cosmetics-studio')} />
            <QuickTile label="Add Package" icon={<Diamond className="w-4 h-4" />} gradient="from-[#F59E0B] to-[#EA580C]" onClick={() => onNavigate('finance-recharge')} />
            <QuickTile label="View Reports" icon={<BarChart3 className="w-4 h-4" />} gradient="from-[#EC4899] to-[#F43F5E]" onClick={() => onNavigate('reports-audit')} />
            <QuickTile label="System Settings" icon={<Settings className="w-4 h-4" />} gradient="from-[#6D28D9] to-[#4F46E5]" onClick={() => onQuickAction('settings')} />
          </div>
        </div>
      </div>

      {/* Bottom Row: Recent Transactions (5) + Top Performers Podium (4) + Live Activity (3) */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-4">
        {/* Recent Transactions */}
        <div className="xl:col-span-5 bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
          <div className="flex items-center justify-between mb-3.5">
            <h2 className="text-sm font-extrabold text-[#17103D]">Recent Transactions</h2>
            <button type="button" onClick={() => onNavigate('finance-recharge')} className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer">
              View All →
            </button>
          </div>
          <table className="w-full text-left border-collapse min-w-[440px] text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-slate-400 text-[11px]">
                <th className="py-2">#</th>
                <th className="py-2">User</th>
                <th className="py-2">Type</th>
                <th className="py-2">Amount</th>
                <th className="py-2">Status</th>
                <th className="py-2 text-right">Time</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {filteredTxns.map((t) => (
                <tr key={t.id} className="hover:bg-[#F4F6FC]/60">
                  <td className="py-2.5 text-slate-400 font-bold">{t.id}</td>
                  <td className="py-2.5 font-bold text-[#17103D]">{t.user}</td>
                  <td className="py-2.5 text-slate-600">{t.type}</td>
                  <td className="py-2.5 font-extrabold text-[#17103D]">{t.amount}</td>
                  <td className="py-2.5">
                    <span className={`px-2 py-0.5 rounded-full font-bold text-[10px] ${t.status === 'Success' ? 'bg-emerald-50 text-[#10B981]' : t.status === 'Pending' ? 'bg-blue-50 text-[#2563EB]' : 'bg-red-50 text-[#EF4444]'}`}>
                      {t.status}
                    </span>
                  </td>
                  <td className="py-2.5 text-right text-slate-400">{t.time}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* Top Performers Podium */}
        <div className="xl:col-span-4 bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs flex flex-col justify-between">
          <div className="flex items-center justify-between gap-2 mb-4">
            <div className="flex items-center gap-1.5">
              <Crown className="w-4 h-4 text-amber-500" />
              <h2 className="text-sm font-extrabold text-[#17103D]">Top Performers</h2>
            </div>
            <div className="flex gap-1 bg-[#F4F6FC] p-1 rounded-xl">
              {(['Users', 'Hosts', 'Revenue'] as const).map((tab) => (
                <button
                  key={tab}
                  type="button"
                  onClick={() => setPerformerTab(tab)}
                  className={`px-2.5 py-1 rounded-lg text-[11px] font-bold cursor-pointer ${performerTab === tab ? 'bg-[#7138F5] text-white' : 'text-slate-500'}`}
                >
                  {tab}
                </button>
              ))}
            </div>
          </div>

          <div className="grid grid-cols-3 gap-2 items-end pt-4">
            {PERFORMERS[performerTab].map((p) => (
              <div key={p.name} className="flex flex-col items-center text-center">
                <div className="text-lg">{p.rank === 1 ? '👑' : '⭐'}</div>
                <div className="w-11 h-11 rounded-full bg-gradient-to-br from-[#7138F5] to-[#2563EB] text-white font-extrabold text-xs flex items-center justify-center shadow-md mb-1.5">
                  {p.name.slice(0, 2).toUpperCase()}
                </div>
                <div className="text-xs font-extrabold text-[#17103D] truncate w-full">{p.name}</div>
                <div className="text-xs font-extrabold text-[#7138F5]">{p.score}</div>
                <div className="text-[10px] text-slate-400 mb-2">{p.unit}</div>
                <div className={`w-full ${p.h} rounded-t-xl bg-gradient-to-b ${p.color} flex items-center justify-center text-white font-extrabold text-sm shadow-inner`}>
                  {p.rank}
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Live Activity */}
        <div className="xl:col-span-3 bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs">
          <div className="flex items-center justify-between mb-3.5">
            <div className="flex items-center gap-1.5">
              <Activity className="w-4 h-4 text-[#7138F5]" />
              <h2 className="text-sm font-extrabold text-[#17103D]">Live Activity</h2>
            </div>
            <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-emerald-50 text-[#10B981] text-[10px] font-extrabold">
              <span className="w-1.5 h-1.5 rounded-full bg-[#10B981] animate-pulse" />
              Live
            </span>
          </div>
          <div className="space-y-2.5">
            {RECENT_ACTIVITIES.map((ev) => (
              <div key={ev.id} className="flex items-start gap-2.5 p-2 rounded-xl bg-[#F4F6FC]/80">
                <span className="w-2 h-2 rounded-full bg-[#7138F5] mt-1.5 shrink-0" />
                <div className="min-w-0">
                  <div className="text-xs font-bold text-[#17103D] truncate">{ev.title}</div>
                  <div className="text-[11px] text-slate-500 truncate">{ev.detail}</div>
                  <div className="text-[10px] text-slate-400">{ev.timeAgo}</div>
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}

function GradientKpi({
  title,
  value,
  delta,
  gradient,
  icon,
  onClick,
}: {
  title: string;
  value: string;
  delta: string;
  gradient: string;
  icon: React.ReactNode;
  onClick: () => void;
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      className={`text-left rounded-2xl p-4 bg-gradient-to-br ${gradient} text-white shadow-md hover:shadow-lg transition transform hover:-translate-y-0.5 cursor-pointer`}
    >
      <div className="flex items-center justify-between mb-2">
        <span className="w-9 h-9 rounded-xl bg-white/20 flex items-center justify-center">{icon}</span>
        <ArrowRight className="w-4 h-4 text-white/80" />
      </div>
      <div className="text-[11px] font-semibold text-white/85">{title}</div>
      <div className="text-xl font-extrabold tracking-tight mt-0.5">{value}</div>
      <div className="text-[11px] font-bold text-white/90 mt-0.5">↑ {delta}</div>
    </button>
  );
}

function QuickTile({
  label,
  icon,
  gradient,
  onClick,
}: {
  label: string;
  icon: React.ReactNode;
  gradient: string;
  onClick: () => void;
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      className={`rounded-xl p-3 bg-gradient-to-br ${gradient} text-white flex flex-col items-center justify-center gap-1.5 shadow-sm hover:opacity-95 transition cursor-pointer min-h-[72px]`}
    >
      {icon}
      <span className="text-[11px] font-extrabold text-center leading-tight">{label}</span>
    </button>
  );
}
