import { useMemo, useState } from 'react';
import {
  Activity,
  ArrowRight,
  Ban,
  Calendar,
  CheckCircle2,
  Coins,
  Crown,
  Edit3,
  Eye,
  Gift,
  Megaphone,
  PlusCircle,
  Radio,
  Server,
  Settings,
  Star,
  TrendingDown,
  TrendingUp,
  UserPlus,
  Users,
  Wallet,
} from 'lucide-react';
import {
  Area,
  AreaChart,
  Cell,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import {
  COUNTRY_PERFORMANCE,
  DEMO_USERS,
  GROWTH_SERIES,
  RECENT_ACTIVITIES,
  REGIONAL_NETWORK,
  SERVER_HEALTH,
} from '../../data/demoData';
import type {
  AdminSession,
  DateRangeKey,
  ManagedUser,
  NavSectionId,
} from '../../types/admin';

interface MainDashboardProps {
  session: AdminSession;
  globalSearch: string;
  onNavigate: (section: NavSectionId) => void;
  onQuickAction: (action: 'add-user' | 'create-room' | 'send-notice' | 'settings') => void;
}

const DONUT_DATA = [
  { name: 'Online', value: 98.2, color: '#10B981' },
  { name: 'Offline', value: 1.8, color: '#CBD5E1' },
];

export function MainDashboard({
  session,
  globalSearch,
  onNavigate,
  onQuickAction,
}: MainDashboardProps) {
  const [dateRange, setDateRange] = useState<DateRangeKey>('7d');
  const [chartWindow, setChartWindow] = useState<'7D' | '30D' | '90D' | '1Y'>('7D');
  const [userFilter, setUserFilter] = useState<'all' | 'online' | 'vip' | 'banned'>('all');
  const [users, setUsers] = useState<ManagedUser[]>(DEMO_USERS);
  const [selectedUser, setSelectedUser] = useState<ManagedUser | null>(null);

  const filteredUsers = useMemo(() => {
    const q = globalSearch.trim().toLowerCase();
    return users.filter((u) => {
      if (userFilter === 'online' && u.status !== 'Online') return false;
      if (userFilter === 'vip' && u.vipLevel === '-') return false;
      if (userFilter === 'banned' && u.status !== 'Banned') return false;
      if (
        q &&
        !u.username.toLowerCase().includes(q) &&
        !u.userId.toLowerCase().includes(q) &&
        !u.country.toLowerCase().includes(q)
      ) {
        return false;
      }
      return true;
    });
  }, [users, userFilter, globalSearch]);

  const toggleBanUser = (id: string) => {
    setUsers((prev) =>
      prev.map((u) =>
        u.id === id
          ? { ...u, status: u.status === 'Banned' ? 'Online' : 'Banned' }
          : u
      )
    );
  };

  return (
    <div className="space-y-6">
      {/* Header + Date Filter */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
        <div>
          <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
            Dashboard
          </h1>
          <p className="text-sm text-slate-500">
            Welcome back, <span className="font-semibold text-[#7138F5]">{session.name}</span>! Here&apos;s what&apos;s happening across MyVoice today.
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
            <option value="yesterday">Yesterday</option>
            <option value="7d">Last 7 Days</option>
            <option value="30d">Last 30 Days</option>
            <option value="90d">Last 90 Days</option>
            <option value="custom">Custom Date Range</option>
          </select>
        </div>
      </div>

      {/* 4 Primary Vibrant Gradient KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        <GradientKpiCard
          title="Total Users"
          value="125,480"
          delta="+12.5%"
          gradient="from-[#2563EB] to-[#06B6D4]"
          icon={<Users className="w-6 h-6" />}
          onClick={() => onNavigate('users-all')}
        />
        <GradientKpiCard
          title="Active Rooms"
          value="248"
          delta="+8.2%"
          gradient="from-[#10B981] to-[#059669]"
          icon={<Radio className="w-6 h-6" />}
          onClick={() => onNavigate('rooms-live')}
        />
        <GradientKpiCard
          title="Total Online"
          value="25,842"
          delta="+15.7%"
          gradient="from-[#7138F5] to-[#A855F7]"
          icon={<Star className="w-6 h-6" />}
          onClick={() => onNavigate('users-online')}
        />
        <GradientKpiCard
          title="Total Coins"
          value="5,240,500"
          delta="+20.1%"
          gradient="from-[#F59E0B] to-[#EA580C]"
          icon={<Coins className="w-6 h-6" />}
          onClick={() => onNavigate('finance-recharge')}
        />
      </div>

      {/* 4 Financial & VIP Secondary KPI Cards */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <MiniStatCard
          label="Total Recharge"
          value="$168,420"
          sub="+18.4% this month"
          icon={<Wallet className="w-4 h-4 text-[#2563EB]" />}
          positive
        />
        <MiniStatCard
          label="Total Withdrawal"
          value="$42,190"
          sub="3 pending requests"
          icon={<TrendingDown className="w-4 h-4 text-[#F59E0B]" />}
        />
        <MiniStatCard
          label="VIP / SVIP Users"
          value="5,210 / 486"
          sub="+9.6% conversion"
          icon={<Crown className="w-4 h-4 text-[#7138F5]" />}
          positive
        />
        <MiniStatCard
          label="Total Gifts Sent"
          value="361,254"
          sub="+22.3% vs last week"
          icon={<Gift className="w-4 h-4 text-[#EC4899]" />}
          positive
        />
      </div>

      {/* Main Analytics Grid: Growth Chart + App Overview + Quick Actions */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* User Growth Analytics (6 cols) */}
        <div className="xl:col-span-6 bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs">
          <div className="flex items-center justify-between gap-2 mb-4">
            <h2 className="text-base font-extrabold text-[#17103D]">
              User Growth Analytics
            </h2>
            <div className="flex items-center gap-1 bg-[#F4F6FC] p-1 rounded-xl">
              {(['7D', '30D', '90D', '1Y'] as const).map((w) => (
                <button
                  key={w}
                  type="button"
                  onClick={() => setChartWindow(w)}
                  className={`px-2.5 py-1 rounded-lg text-xs font-bold transition cursor-pointer ${
                    chartWindow === w
                      ? 'bg-[#7138F5] text-white shadow-xs'
                      : 'text-slate-500 hover:text-[#17103D]'
                  }`}
                >
                  {w}
                </button>
              ))}
            </div>
          </div>

          <div className="h-60 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <AreaChart data={GROWTH_SERIES[chartWindow]}>
                <defs>
                  <linearGradient id="growthFill" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#7138F5" stopOpacity={0.35} />
                    <stop offset="95%" stopColor="#7138F5" stopOpacity={0.02} />
                  </linearGradient>
                </defs>
                <XAxis
                  dataKey="label"
                  axisLine={false}
                  tickLine={false}
                  tick={{ fill: '#64748B', fontSize: 12 }}
                />
                <YAxis
                  axisLine={false}
                  tickLine={false}
                  tick={{ fill: '#64748B', fontSize: 11 }}
                  tickFormatter={(v) => `${Math.round(v / 1000)}K`}
                />
                <Tooltip
                  contentStyle={{
                    backgroundColor: '#17103D',
                    borderRadius: 12,
                    border: 'none',
                    color: '#fff',
                    fontSize: 12,
                  }}
                />
                <Area
                  type="monotone"
                  dataKey="users"
                  stroke="#7138F5"
                  strokeWidth={3}
                  fill="url(#growthFill)"
                />
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* App Overview Donut (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs flex flex-col justify-between">
          <h2 className="text-base font-extrabold text-[#17103D] mb-2">
            App Overview
          </h2>

          <div className="relative h-40 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <PieChart>
                <Pie
                  data={DONUT_DATA}
                  dataKey="value"
                  innerRadius={48}
                  outerRadius={66}
                  startAngle={90}
                  endAngle={-270}
                  stroke="none"
                >
                  {DONUT_DATA.map((entry) => (
                    <Cell key={entry.name} fill={entry.color} />
                  ))}
                </Pie>
              </PieChart>
            </ResponsiveContainer>
            <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none">
              <span className="text-xl font-extrabold text-[#17103D]">98.2%</span>
              <span className="text-[11px] font-semibold text-slate-500">
                Online
              </span>
            </div>
          </div>

          <div className="grid grid-cols-2 gap-2.5 mt-3">
            <div className="rounded-xl bg-[#F4F6FC] p-2.5">
              <div className="text-[11px] text-slate-500 font-semibold">Rooms</div>
              <div className="text-base font-extrabold text-[#17103D]">248</div>
              <div className="text-[10px] font-bold text-[#10B981]">↑ 8.2%</div>
            </div>
            <div className="rounded-xl bg-[#F4F6FC] p-2.5">
              <div className="text-[11px] text-slate-500 font-semibold">Gifts</div>
              <div className="text-base font-extrabold text-[#17103D]">361K</div>
              <div className="text-[10px] font-bold text-[#10B981]">↑ 22.3%</div>
            </div>
          </div>
        </div>

        {/* Quick Actions (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs flex flex-col justify-between">
          <h2 className="text-base font-extrabold text-[#17103D] mb-3">
            Quick Actions
          </h2>
          <div className="space-y-2.5">
            <QuickActionButton
              label="Add User"
              icon={<UserPlus className="w-4 h-4" />}
              gradient="from-[#7138F5] to-[#6366F1]"
              onClick={() => onQuickAction('add-user')}
            />
            <QuickActionButton
              label="Create Room"
              icon={<PlusCircle className="w-4 h-4" />}
              gradient="from-[#2563EB] to-[#06B6D4]"
              onClick={() => onQuickAction('create-room')}
            />
            <QuickActionButton
              label="Send Notice"
              icon={<Megaphone className="w-4 h-4" />}
              gradient="from-[#F59E0B] to-[#EA580C]"
              onClick={() => onQuickAction('send-notice')}
            />
            <QuickActionButton
              label="System Settings"
              icon={<Settings className="w-4 h-4" />}
              gradient="from-[#10B981] to-[#0D9488]"
              onClick={() => onQuickAction('settings')}
            />
          </div>
        </div>
      </div>

      {/* Bottom Grid: User Table + Country Performance + Activity & Server Health */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Left 8 cols: User Management Table + Regional Network + Country Finance */}
        <div className="xl:col-span-8 space-y-5">
          {/* User Management Table */}
          <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs">
            <div className="flex flex-wrap items-center justify-between gap-3 mb-4">
              <div className="flex items-center gap-2">
                <Users className="w-5 h-5 text-[#7138F5]" />
                <h2 className="text-base font-extrabold text-[#17103D]">
                  User Management
                </h2>
              </div>
              <button
                type="button"
                onClick={() => onNavigate('users-all')}
                className="text-xs font-bold text-[#7138F5] hover:underline flex items-center gap-1 cursor-pointer"
              >
                View All <ArrowRight className="w-3.5 h-3.5" />
              </button>
            </div>

            <div className="flex flex-wrap gap-2 mb-4">
              {(
                [
                  ['all', `All Users (${users.length})`],
                  ['online', 'Online'],
                  ['vip', 'VIP / SVIP'],
                  ['banned', 'Banned'],
                ] as const
              ).map(([key, label]) => (
                <button
                  key={key}
                  type="button"
                  onClick={() => setUserFilter(key)}
                  className={`px-3 py-1.5 rounded-xl text-xs font-bold transition cursor-pointer ${
                    userFilter === key
                      ? 'bg-[#7138F5]/12 text-[#7138F5] border border-[#7138F5]/30'
                      : 'bg-[#F4F6FC] text-slate-600 hover:bg-slate-200/70'
                  }`}
                >
                  {label}
                </button>
              ))}
            </div>

            <div className="overflow-x-auto">
              <table className="w-full text-left border-collapse min-w-[600px]">
                <thead>
                  <tr className="border-b border-slate-100 text-[11px] font-bold uppercase text-slate-400">
                    <th className="py-2.5 pr-3">User</th>
                    <th className="py-2.5 px-2">User ID</th>
                    <th className="py-2.5 px-2">Status</th>
                    <th className="py-2.5 px-2">VIP</th>
                    <th className="py-2.5 px-2">Coins</th>
                    <th className="py-2.5 pl-2 text-right">Action</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100 text-xs">
                  {filteredUsers.map((u) => (
                    <tr key={u.id} className="hover:bg-[#F4F6FC]/60 transition">
                      <td className="py-3 pr-3">
                        <div className="flex items-center gap-2.5">
                          <div
                            className="w-8 h-8 rounded-full text-white font-extrabold text-xs flex items-center justify-center shrink-0"
                            style={{ backgroundColor: u.avatarColor }}
                          >
                            {u.username.slice(0, 2).toUpperCase()}
                          </div>
                          <div>
                            <div className="font-bold text-[#17103D]">
                              {u.username}
                            </div>
                            <div className="text-[11px] text-slate-400">
                              {u.country}
                            </div>
                          </div>
                        </div>
                      </td>
                      <td className="py-3 px-2 font-mono font-semibold text-slate-600">
                        {u.userId}
                      </td>
                      <td className="py-3 px-2">
                        <span
                          className={`inline-flex items-center gap-1.5 font-bold ${
                            u.status === 'Online'
                              ? 'text-[#10B981]'
                              : u.status === 'Banned'
                                ? 'text-[#EF4444]'
                                : 'text-slate-400'
                          }`}
                        >
                          <span
                            className={`w-2 h-2 rounded-full ${
                              u.status === 'Online'
                                ? 'bg-[#10B981]'
                                : u.status === 'Banned'
                                  ? 'bg-[#EF4444]'
                                  : 'bg-slate-300'
                            }`}
                          />
                          {u.status}
                        </span>
                      </td>
                      <td className="py-3 px-2">
                        {u.vipLevel === '-' ? (
                          <span className="text-slate-400">-</span>
                        ) : (
                          <span className="px-2 py-0.5 rounded-full bg-amber-100 text-amber-800 font-extrabold text-[10px]">
                            {u.vipLevel}
                          </span>
                        )}
                      </td>
                      <td className="py-3 px-2 font-bold text-[#17103D]">
                        {u.coins.toLocaleString()}
                      </td>
                      <td className="py-3 pl-2 text-right">
                        <div className="inline-flex items-center gap-1.5">
                          <button
                            type="button"
                            onClick={() => setSelectedUser(u)}
                            className="p-1.5 rounded-lg bg-blue-50 text-[#2563EB] hover:bg-blue-100 cursor-pointer"
                            title="View Details"
                          >
                            <Eye className="w-3.5 h-3.5" />
                          </button>
                          <button
                            type="button"
                            onClick={() => setSelectedUser(u)}
                            className="p-1.5 rounded-lg bg-purple-50 text-[#7138F5] hover:bg-purple-100 cursor-pointer"
                            title="Edit User"
                          >
                            <Edit3 className="w-3.5 h-3.5" />
                          </button>
                          <button
                            type="button"
                            onClick={() => toggleBanUser(u.id)}
                            className="p-1.5 rounded-lg bg-red-50 text-[#EF4444] hover:bg-red-100 cursor-pointer"
                            title={u.status === 'Banned' ? 'Unban User' : 'Ban User'}
                          >
                            <Ban className="w-3.5 h-3.5" />
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>

          {/* Regional Administration Network + Active Countries Financial Performance */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
            <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs">
              <h2 className="text-sm font-extrabold text-[#17103D] mb-3.5">
                Regional Administration Network
              </h2>
              <div className="grid grid-cols-3 gap-2.5">
                {REGIONAL_NETWORK.map((item) => (
                  <div
                    key={item.label}
                    className="rounded-xl bg-[#F4F6FC] p-3 text-center"
                  >
                    <div className="text-lg font-extrabold text-[#17103D]">
                      {item.count}
                    </div>
                    <div className={`text-[10px] font-extrabold mt-0.5 ${item.color}`}>
                      {item.label}
                    </div>
                  </div>
                ))}
              </div>
            </div>

            <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs">
              <h2 className="text-sm font-extrabold text-[#17103D] mb-3">
                Active Countries Financial Performance
              </h2>
              <div className="space-y-2.5">
                {COUNTRY_PERFORMANCE.map((c) => (
                  <div
                    key={c.country}
                    className="flex items-center justify-between text-xs py-1 border-b border-slate-100 last:border-0"
                  >
                    <div className="flex items-center gap-2 font-bold text-[#17103D]">
                      <span>{c.flag}</span>
                      <span>{c.country}</span>
                    </div>
                    <div className="flex items-center gap-3">
                      <span className="font-bold text-slate-700">
                        ${c.currentMonth.toLocaleString()}
                      </span>
                      <span
                        className={`font-extrabold inline-flex items-center gap-0.5 ${
                          c.trendPercent >= 0 ? 'text-[#10B981]' : 'text-[#EF4444]'
                        }`}
                      >
                        {c.trendPercent >= 0 ? (
                          <TrendingUp className="w-3 h-3" />
                        ) : (
                          <TrendingDown className="w-3 h-3" />
                        )}
                        {Math.abs(c.trendPercent)}%
                      </span>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </div>

        {/* Right 4 cols: Recent Activity + Server Health */}
        <div className="xl:col-span-4 space-y-5">
          <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs">
            <div className="flex items-center justify-between mb-3.5">
              <div className="flex items-center gap-2">
                <Activity className="w-4 h-4 text-[#7138F5]" />
                <h2 className="text-base font-extrabold text-[#17103D]">
                  Recent Activity
                </h2>
              </div>
              <button
                type="button"
                onClick={() => onNavigate('system-logs')}
                className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
              >
                View All →
              </button>
            </div>
            <div className="space-y-3">
              {RECENT_ACTIVITIES.map((ev) => (
                <div
                  key={ev.id}
                  className="flex items-start gap-3 p-2.5 rounded-xl bg-[#F4F6FC]/70"
                >
                  <div className="w-2.5 h-2.5 rounded-full bg-[#7138F5] mt-1.5 shrink-0" />
                  <div className="min-w-0 flex-1">
                    <div className="text-xs font-bold text-[#17103D]">
                      {ev.title}
                    </div>
                    <div className="text-[11px] text-slate-500 truncate">
                      {ev.detail}
                    </div>
                    <div className="text-[10px] text-slate-400 mt-0.5">
                      {ev.timeAgo}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </div>

          <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs">
            <div className="flex items-center justify-between mb-3.5">
              <div className="flex items-center gap-2">
                <Server className="w-4 h-4 text-[#2563EB]" />
                <h2 className="text-base font-extrabold text-[#17103D]">
                  Server Health
                </h2>
              </div>
              <span className="px-2.5 py-0.5 rounded-full bg-emerald-50 text-[#10B981] text-[10px] font-extrabold">
                All Systems Online
              </span>
            </div>
            <div className="space-y-2.5">
              {SERVER_HEALTH.map((svc) => (
                <div
                  key={svc.name}
                  className="flex items-center justify-between text-xs py-1.5 border-b border-slate-100 last:border-0"
                >
                  <div>
                    <div className="font-bold text-[#17103D]">{svc.name}</div>
                    <div className="text-[10px] text-slate-400">
                      {svc.provider} • {svc.latencyMs}ms
                    </div>
                  </div>
                  <span className="inline-flex items-center gap-1 font-bold text-[#10B981]">
                    <CheckCircle2 className="w-3.5 h-3.5" />
                    {svc.status}
                  </span>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>

      {/* User Profile Quick Modal */}
      {selectedUser && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-lg font-extrabold text-[#17103D]">
                {selectedUser.username} ({selectedUser.userId})
              </h3>
              <button
                type="button"
                onClick={() => setSelectedUser(null)}
                className="text-xs font-bold text-slate-400 hover:text-slate-700 cursor-pointer"
              >
                Close
              </button>
            </div>
            <div className="grid grid-cols-2 gap-3 text-xs">
              <div className="p-3 rounded-xl bg-[#F4F6FC]">
                <div className="text-slate-400">Country</div>
                <div className="font-bold text-[#17103D]">{selectedUser.country}</div>
              </div>
              <div className="p-3 rounded-xl bg-[#F4F6FC]">
                <div className="text-slate-400">Status / VIP</div>
                <div className="font-bold text-[#17103D]">
                  {selectedUser.status} • {selectedUser.vipLevel}
                </div>
              </div>
              <div className="p-3 rounded-xl bg-[#F4F6FC]">
                <div className="text-slate-400">Coins</div>
                <div className="font-bold text-[#17103D]">
                  {selectedUser.coins.toLocaleString()}
                </div>
              </div>
              <div className="p-3 rounded-xl bg-[#F4F6FC]">
                <div className="text-slate-400">Diamonds</div>
                <div className="font-bold text-[#17103D]">
                  {selectedUser.diamonds.toLocaleString()}
                </div>
              </div>
            </div>
            <button
              type="button"
              onClick={() => {
                toggleBanUser(selectedUser.id);
                setSelectedUser(null);
              }}
              className="w-full py-2.5 rounded-xl bg-[#17103D] text-white text-xs font-bold hover:opacity-90 cursor-pointer"
            >
              {selectedUser.status === 'Banned' ? 'Unban User' : 'Ban User'}
            </button>
          </div>
        </div>
      )}
    </div>
  );
}

function GradientKpiCard({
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
      className={`text-left rounded-2xl p-5 bg-gradient-to-br ${gradient} text-white shadow-md hover:shadow-lg transition transform hover:-translate-y-0.5 cursor-pointer`}
    >
      <div className="flex items-start justify-between">
        <div className="w-11 h-11 rounded-xl bg-white/20 flex items-center justify-center">
          {icon}
        </div>
        <span className="w-7 h-7 rounded-full bg-white/20 flex items-center justify-center">
          <ArrowRight className="w-4 h-4" />
        </span>
      </div>
      <div className="mt-3 text-xs font-semibold text-white/85">{title}</div>
      <div className="text-2xl font-extrabold tracking-tight mt-0.5">{value}</div>
      <div className="text-xs font-bold text-white/90 mt-1">↑ {delta}</div>
    </button>
  );
}

function MiniStatCard({
  label,
  value,
  sub,
  icon,
  positive,
}: {
  label: string;
  value: string;
  sub: string;
  icon: React.ReactNode;
  positive?: boolean;
}) {
  return (
    <div className="bg-white rounded-2xl p-4 border border-slate-200/70 shadow-xs">
      <div className="flex items-center justify-between mb-1.5">
        <span className="text-xs font-bold text-slate-500">{label}</span>
        <span className="p-1.5 rounded-lg bg-[#F4F6FC]">{icon}</span>
      </div>
      <div className="text-lg font-extrabold text-[#17103D]">{value}</div>
      <div
        className={`text-[11px] font-semibold mt-0.5 ${
          positive ? 'text-[#10B981]' : 'text-slate-500'
        }`}
      >
        {sub}
      </div>
    </div>
  );
}

function QuickActionButton({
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
      className={`w-full flex items-center gap-3 px-4 py-3 rounded-xl bg-gradient-to-r ${gradient} text-white font-bold text-xs shadow-sm hover:opacity-95 transition cursor-pointer`}
    >
      <span className="w-7 h-7 rounded-lg bg-white/20 flex items-center justify-center">
        {icon}
      </span>
      <span>{label}</span>
    </button>
  );
}
