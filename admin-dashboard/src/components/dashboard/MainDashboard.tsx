import { useMemo, useState } from 'react';
import {
  Activity,
  ArrowUpRight,
  Calendar,
  Coins,
  Crown,
  Download,
  FileText,
  Flag,
  Megaphone,
  Radio,
  ShoppingBag,
  UserCheck,
  UserPlus,
  Users,
  Video,
  Wallet,
} from 'lucide-react';
import {
  Area,
  AreaChart,
  CartesianGrid,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import { RECENT_ACTIVITIES } from '../../data/demoData';
import type { AdminSession, NavSectionId } from '../../types/admin';

interface MainDashboardProps {
  session: AdminSession;
  globalSearch: string;
  onNavigate: (section: NavSectionId) => void;
  onQuickAction: (
    action: 'add-user' | 'create-room' | 'send-notice' | 'settings'
  ) => void;
}

type ChartMetric = 'user' | 'revenue' | 'rooms' | 'gifts';
type DatePreset = 'all' | '30d' | '7d';

const CHART_DATA: Record<
  DatePreset,
  Array<{ date: string; user: number; revenue: number; rooms: number; gifts: number }>
> = {
  all: [
    { date: '02-03-2026', user: 3.0, revenue: 1420, rooms: 48, gifts: 640 },
    { date: '01-04-2026', user: 2.95, revenue: 1890, rooms: 62, gifts: 810 },
    { date: '02-04-2026', user: 6.0, revenue: 3650, rooms: 124, gifts: 1940 },
    { date: '03-04-2026', user: 1.05, revenue: 1280, rooms: 54, gifts: 720 },
    { date: '19-06-2026', user: 2.0, revenue: 2490, rooms: 89, gifts: 1320 },
    { date: '31-12-2026', user: 1.0, revenue: 2140, rooms: 76, gifts: 1180 },
  ],
  '30d': [
    { date: '01-12-2026', user: 2.4, revenue: 1650, rooms: 58, gifts: 790 },
    { date: '07-12-2026', user: 4.1, revenue: 2540, rooms: 92, gifts: 1280 },
    { date: '14-12-2026', user: 5.8, revenue: 3820, rooms: 136, gifts: 2150 },
    { date: '21-12-2026', user: 3.2, revenue: 2790, rooms: 98, gifts: 1520 },
    { date: '28-12-2026', user: 4.9, revenue: 3410, rooms: 118, gifts: 1890 },
    { date: '31-12-2026', user: 4.4, revenue: 3180, rooms: 110, gifts: 1740 },
  ],
  '7d': [
    { date: '25-12', user: 3.1, revenue: 1840, rooms: 64, gifts: 910 },
    { date: '26-12', user: 4.2, revenue: 2390, rooms: 82, gifts: 1240 },
    { date: '27-12', user: 5.5, revenue: 3120, rooms: 108, gifts: 1680 },
    { date: '28-12', user: 4.8, revenue: 2890, rooms: 96, gifts: 1510 },
    { date: '29-12', user: 6.0, revenue: 3740, rooms: 129, gifts: 2040 },
    { date: '30-12', user: 5.2, revenue: 3420, rooms: 116, gifts: 1860 },
    { date: '31-12', user: 5.7, revenue: 3680, rooms: 122, gifts: 1990 },
  ],
};

const LIVE_ROOMS_PREVIEW = [
  { id: 'rm-1', flag: '🇧🇩', title: '✨ ঢাকা রয়্যাল আড্ডা ঘর', host: 'Nadia Islam', seats: '8/8', listeners: 148, tag: 'HOT' },
  { id: 'rm-2', flag: '🇧🇩', title: '🎵 Midnight Acoustic Lounge', host: 'Rafi Ahmed', seats: '6/8', listeners: 96, tag: 'LIVE' },
  { id: 'rm-3', flag: '🇧🇩', title: '👑 SVIP Royal Crown Club', host: 'Tanvir Hasan', seats: '7/8', listeners: 112, tag: 'VIP' },
  { id: 'rm-4', flag: '🇧🇩', title: '🎮 Ludo Star Championship', host: 'Mehedi', seats: '4/8', listeners: 64, tag: 'GAME' },
];

export function MainDashboard({
  globalSearch,
  onNavigate,
}: MainDashboardProps) {
  const [metric, setMetric] = useState<ChartMetric>('user');
  const [datePreset, setDatePreset] = useState<DatePreset>('all');

  const kpiCards: Array<{
    label: string;
    value: string;
    trend: string;
    icon: typeof Users;
    badgeBg: string;
    badgeText: string;
    target: NavSectionId;
  }> = [
    {
      label: 'Total User',
      value: '25,842',
      trend: '+14.2%',
      icon: Users,
      badgeBg: 'bg-[#EC4899]/15 border-[#EC4899]/30',
      badgeText: 'text-[#EC4899]',
      target: 'users-all',
    },
    {
      label: 'Today New User',
      value: '348',
      trend: '+8.6%',
      icon: UserPlus,
      badgeBg: 'bg-emerald-500/15 border-emerald-500/30',
      badgeText: 'text-emerald-400',
      target: 'users-online',
    },
    {
      label: 'Total Active User',
      value: '4,912',
      trend: '+11.4%',
      icon: UserCheck,
      badgeBg: 'bg-cyan-500/15 border-cyan-500/30',
      badgeText: 'text-cyan-400',
      target: 'users-online',
    },
    {
      label: 'Total VIP User',
      value: '1,284',
      trend: '+6.1%',
      icon: Crown,
      badgeBg: 'bg-fuchsia-500/15 border-fuchsia-500/30',
      badgeText: 'text-fuchsia-400',
      target: 'vip-svip',
    },
    {
      label: 'Total Revenue',
      value: '18,450 $',
      trend: '+22.8%',
      icon: Wallet,
      badgeBg: 'bg-emerald-500/15 border-emerald-500/30',
      badgeText: 'text-emerald-400',
      target: 'finance-recharge',
    },
    {
      label: 'Total Post',
      value: '3,640',
      trend: '+9.3%',
      icon: FileText,
      badgeBg: 'bg-sky-500/15 border-sky-500/30',
      badgeText: 'text-sky-400',
      target: 'moments-all',
    },
    {
      label: 'Total Video',
      value: '1,128',
      trend: '+5.4%',
      icon: Video,
      badgeBg: 'bg-rose-500/15 border-rose-500/30',
      badgeText: 'text-rose-400',
      target: 'moments-all',
    },
    {
      label: 'Total Report User',
      value: '9',
      trend: '-18.0%',
      icon: Flag,
      badgeBg: 'bg-teal-500/15 border-teal-500/30',
      badgeText: 'text-teal-400',
      target: 'users-reports',
    },
  ];

  const chartSeries = CHART_DATA[datePreset];

  const filteredRooms = useMemo(() => {
    const q = globalSearch.trim().toLowerCase();
    if (!q) return LIVE_ROOMS_PREVIEW;
    return LIVE_ROOMS_PREVIEW.filter(
      (r) =>
        r.title.toLowerCase().includes(q) ||
        r.host.toLowerCase().includes(q) ||
        r.tag.toLowerCase().includes(q)
    );
  }, [globalSearch]);

  const metricLabel: Record<ChartMetric, string> = {
    user: 'USER',
    revenue: 'REVENUE ($)',
    rooms: 'LIVE ROOMS',
    gifts: 'GIFTS SENT',
  };

  const handleExportCsv = () => {
    const rows = [
      ['Date', 'Users', 'Revenue', 'LiveRooms', 'Gifts'],
      ...chartSeries.map((r) => [r.date, r.user, r.revenue, r.rooms, r.gifts]),
    ];
    const csv = rows.map((r) => r.join(',')).join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `funstar-analytics-${datePreset}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  };

  return (
    <div className="space-y-5">
      {/* Top Title & Breadcrumb Row (exact match to reference) */}
      <div className="flex items-center justify-between">
        <h1 className="text-base font-bold text-slate-100 tracking-tight">
          Dashboard
        </h1>
        <span className="text-xs font-medium text-slate-400">Dashboard</span>
      </div>

      {/* 8 KPI Cards Grid (2 rows x 4 columns matching reference) */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-3.5">
        {kpiCards.map((card) => {
          const Icon = card.icon;
          return (
            <button
              key={card.label}
              type="button"
              onClick={() => onNavigate(card.target)}
              className="group text-left bg-[#111827] hover:bg-[#141D30] border border-[#1E273B] hover:border-[#EC4899]/40 rounded-xl px-4 py-4 flex items-center justify-between transition cursor-pointer shadow-sm"
            >
              <div>
                <div className="flex items-center gap-2">
                  <span className="text-lg font-extrabold text-white tracking-tight">
                    {card.value}
                  </span>
                  <span
                    className={`text-[10px] font-bold px-1.5 py-0.5 rounded ${
                      card.trend.startsWith('-')
                        ? 'bg-emerald-500/10 text-emerald-400'
                        : 'bg-[#EC4899]/10 text-[#F472B6]'
                    }`}
                  >
                    {card.trend}
                  </span>
                </div>
                <div className="text-[11.5px] font-medium text-slate-400 mt-1">
                  {card.label}
                </div>
              </div>

              <div
                className={`w-9 h-9 rounded-lg border flex items-center justify-center transition group-hover:scale-105 ${card.badgeBg}`}
              >
                <Icon className={`w-4 h-4 ${card.badgeText}`} />
              </div>
            </button>
          );
        })}
      </div>

      {/* Hero Smooth Spline Area Chart Section (exact rose-magenta wave matching reference) */}
      <div className="bg-[#111827] border border-[#1E273B] rounded-xl p-5">
        <div className="flex flex-wrap items-center justify-between gap-3 mb-4">
          <div className="flex items-center gap-3">
            <h2 className="text-xs font-bold tracking-wider uppercase text-slate-200">
              {metricLabel[metric]}
            </h2>
            <div className="flex items-center gap-1 bg-[#0D111C] border border-[#1E273B] rounded-lg p-0.5">
              {(
                [
                  ['user', 'User'],
                  ['revenue', 'Revenue'],
                  ['rooms', 'Rooms'],
                  ['gifts', 'Gifts'],
                ] as const
              ).map(([key, label]) => (
                <button
                  key={key}
                  type="button"
                  onClick={() => setMetric(key)}
                  className={`px-2.5 py-1 rounded-md text-[11px] font-semibold transition cursor-pointer ${
                    metric === key
                      ? 'bg-[#EC4899]/20 text-[#F472B6]'
                      : 'text-slate-400 hover:text-slate-200'
                  }`}
                >
                  {label}
                </button>
              ))}
            </div>
          </div>

          <div className="flex items-center gap-2">
            {/* Select Date dropdown (matching right side of reference chart) */}
            <div className="relative flex items-center">
              <Calendar className="w-3.5 h-3.5 text-slate-400 absolute left-2.5 pointer-events-none" />
              <select
                value={datePreset}
                onChange={(e) => setDatePreset(e.target.value as DatePreset)}
                aria-label="Select Date"
                className="pl-8 pr-3 py-1.5 rounded-lg bg-[#0D111C] border border-[#24304A] text-xs text-slate-300 font-medium focus:outline-none focus:border-[#EC4899]/60 cursor-pointer"
              >
                <option value="all">Select Date</option>
                <option value="7d">Last 7 Days</option>
                <option value="30d">Last 30 Days</option>
              </select>
            </div>

            <button
              type="button"
              onClick={handleExportCsv}
              className="flex items-center gap-1.5 px-2.5 py-1.5 rounded-lg bg-[#0D111C] border border-[#24304A] hover:border-[#EC4899]/50 text-xs font-medium text-slate-300 hover:text-white transition cursor-pointer"
            >
              <Download className="w-3.5 h-3.5" />
              <span className="hidden sm:inline">CSV</span>
            </button>
          </div>
        </div>

        <div className="h-[320px] w-full">
          <ResponsiveContainer width="100%" height="100%">
            <AreaChart
              data={chartSeries}
              margin={{ top: 12, right: 16, left: -12, bottom: 4 }}
            >
              <defs>
                <linearGradient id="funStarRoseFill" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="0%" stopColor="#EC4899" stopOpacity={0.46} />
                  <stop offset="55%" stopColor="#9D174D" stopOpacity={0.18} />
                  <stop offset="100%" stopColor="#0D111C" stopOpacity={0.0} />
                </linearGradient>
              </defs>
              <CartesianGrid
                strokeDasharray="3 3"
                vertical={false}
                stroke="#1E273B"
                strokeOpacity={0.45}
              />
              <XAxis
                dataKey="date"
                tick={{ fill: '#64748B', fontSize: 10 }}
                axisLine={{ stroke: '#1E273B' }}
                tickLine={false}
              />
              <YAxis
                tick={{ fill: '#64748B', fontSize: 10 }}
                axisLine={false}
                tickLine={false}
              />
              <Tooltip
                contentStyle={{
                  backgroundColor: '#131B2E',
                  borderColor: '#EC4899',
                  borderRadius: '10px',
                  fontSize: '12px',
                  color: '#F8FAFC',
                }}
              />
              <Area
                type="monotone"
                dataKey={metric}
                stroke="#EC4899"
                strokeWidth={2.2}
                fill="url(#funStarRoseFill)"
                activeDot={{
                  r: 5,
                  fill: '#EC4899',
                  stroke: '#FDF2F8',
                  strokeWidth: 2,
                }}
              />
            </AreaChart>
          </ResponsiveContainer>
        </div>
      </div>

      {/* Advanced Operations Row: Live Rooms Monitor + Recent Activity + Quick Shortcuts */}
      <div className="grid grid-cols-1 xl:grid-cols-3 gap-4">
        {/* Live Voice Rooms Monitor */}
        <div className="xl:col-span-2 bg-[#111827] border border-[#1E273B] rounded-xl p-4">
          <div className="flex items-center justify-between mb-3">
            <div className="flex items-center gap-2">
              <Radio className="w-4 h-4 text-[#EC4899]" />
              <h3 className="text-sm font-bold text-slate-100">
                Live Voice Rooms Monitor
              </h3>
            </div>
            <button
              type="button"
              onClick={() => onNavigate('rooms-live')}
              className="text-xs font-semibold text-[#F472B6] hover:text-[#EC4899] flex items-center gap-1 cursor-pointer"
            >
              <span>Manage All</span>
              <ArrowUpRight className="w-3.5 h-3.5" />
            </button>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="border-b border-[#1E273B] text-[11px] uppercase text-slate-500">
                  <th className="py-2 pr-3 font-semibold">Room</th>
                  <th className="py-2 px-3 font-semibold">Host</th>
                  <th className="py-2 px-3 font-semibold">Mics</th>
                  <th className="py-2 px-3 font-semibold">Listeners</th>
                  <th className="py-2 pl-3 font-semibold text-right">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#1E273B]/70 text-xs">
                {filteredRooms.map((room) => (
                  <tr
                    key={room.id}
                    className="hover:bg-white/[0.02] transition"
                  >
                    <td className="py-2.5 pr-3 font-semibold text-slate-200">
                      <span className="mr-1.5">{room.flag}</span>
                      {room.title}
                    </td>
                    <td className="py-2.5 px-3 text-slate-400">{room.host}</td>
                    <td className="py-2.5 px-3 text-emerald-400 font-semibold">
                      {room.seats}
                    </td>
                    <td className="py-2.5 px-3 text-slate-200 font-semibold">
                      {room.listeners}
                    </td>
                    <td className="py-2.5 pl-3 text-right">
                      <span className="inline-flex px-2 py-0.5 rounded-full text-[10px] font-bold bg-[#EC4899]/15 text-[#F472B6] border border-[#EC4899]/30">
                        {room.tag}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Quick Control & Recent Activity */}
        <div className="bg-[#111827] border border-[#1E273B] rounded-xl p-4 flex flex-col justify-between gap-4">
          <div>
            <div className="flex items-center gap-2 mb-3">
              <Activity className="w-4 h-4 text-[#EC4899]" />
              <h3 className="text-sm font-bold text-slate-100">
                Quick Admin Controls
              </h3>
            </div>
            <div className="grid grid-cols-2 gap-2">
              <button
                type="button"
                onClick={() => onNavigate('vip-svip')}
                className="flex items-center gap-2 p-2.5 rounded-lg bg-[#0D111C] border border-[#1E273B] hover:border-[#EC4899]/40 text-xs font-semibold text-slate-200 cursor-pointer transition"
              >
                <Crown className="w-3.5 h-3.5 text-amber-400" />
                <span>SVIP 1–18</span>
              </button>
              <button
                type="button"
                onClick={() => onNavigate('cosmetics-studio')}
                className="flex items-center gap-2 p-2.5 rounded-lg bg-[#0D111C] border border-[#1E273B] hover:border-[#EC4899]/40 text-xs font-semibold text-slate-200 cursor-pointer transition"
              >
                <ShoppingBag className="w-3.5 h-3.5 text-cyan-400" />
                <span>Shop & Bag</span>
              </button>
              <button
                type="button"
                onClick={() => onNavigate('coin-resellers')}
                className="flex items-center gap-2 p-2.5 rounded-lg bg-[#0D111C] border border-[#1E273B] hover:border-[#EC4899]/40 text-xs font-semibold text-slate-200 cursor-pointer transition"
              >
                <Coins className="w-3.5 h-3.5 text-emerald-400" />
                <span>Coin Sellers</span>
              </button>
              <button
                type="button"
                onClick={() => onNavigate('comm-notices')}
                className="flex items-center gap-2 p-2.5 rounded-lg bg-[#0D111C] border border-[#1E273B] hover:border-[#EC4899]/40 text-xs font-semibold text-slate-200 cursor-pointer transition"
              >
                <Megaphone className="w-3.5 h-3.5 text-[#EC4899]" />
                <span>Broadcast</span>
              </button>
            </div>
          </div>

          <div className="border-t border-[#1E273B] pt-3">
            <div className="text-[11px] font-bold uppercase tracking-wider text-slate-500 mb-2">
              Recent Activity
            </div>
            <div className="space-y-2">
              {RECENT_ACTIVITIES.slice(0, 3).map((act) => (
                <div
                  key={act.id}
                  className="flex items-start justify-between gap-2 text-xs"
                >
                  <span className="text-slate-300 truncate">{act.title}</span>
                  <span className="text-[10px] text-slate-500 shrink-0">
                    {act.timeAgo}
                  </span>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
