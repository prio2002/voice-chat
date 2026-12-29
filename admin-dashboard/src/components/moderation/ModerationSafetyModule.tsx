import { useState } from 'react';
import {
  AlertTriangle,
  Ban,
  Check,
  CheckCircle2,
  FileText,
  Flag,
  Gavel,
  Home,
  Settings,
  Shield,
  ShieldAlert,
  ShieldCheck,
  Slash,
  Users,
  X,
  Zap,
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

interface PendingReport {
  id: string;
  user: string;
  initials: string;
  type: 'User' | 'Room' | 'Content';
  reason: string;
  time: string;
  status: 'Pending' | 'Resolved' | 'Banned' | 'Warned';
}

const REPORTS_OVERVIEW_30D = [
  { date: 'Dec 1', user: 720, room: 430, content: 190 },
  { date: 'Dec 7', user: 960, room: 620, content: 340 },
  { date: 'Dec 14', user: 1210, room: 830, content: 480 },
  { date: 'Dec 21', user: 1340, room: 950, content: 510 },
  { date: 'Dec 30', user: 1520, room: 1210, content: 660 },
];

const REPORTS_OVERVIEW_7D = [
  { date: 'Mon', user: 210, room: 140, content: 75 },
  { date: 'Tue', user: 245, room: 168, content: 92 },
  { date: 'Wed', user: 230, room: 152, content: 84 },
  { date: 'Thu', user: 280, room: 195, content: 110 },
  { date: 'Fri', user: 310, room: 220, content: 125 },
  { date: 'Sat', user: 340, room: 245, content: 138 },
  { date: 'Sun', user: 295, room: 205, content: 118 },
];

const REPORT_CATEGORIES = [
  { name: 'Inappropriate', value: 32.1, color: '#7C3AED' },
  { name: 'Spam & Fraud', value: 28.4, color: '#2563EB' },
  { name: 'Harassment', value: 20.3, color: '#22C55E' },
  { name: 'Others', value: 19.2, color: '#F59E0B' },
];

const INITIAL_REPORTS: PendingReport[] = [
  { id: 'REP-101', user: 'Riya_Queen', initials: 'RQ', type: 'User', reason: 'Inappropriate voice behavior', time: '2 min ago', status: 'Pending' },
  { id: 'REP-102', user: 'Gaming_Boy', initials: 'GB', type: 'Room', reason: 'Spam Room promotion', time: '3 min ago', status: 'Pending' },
  { id: 'REP-103', user: 'Sweet_Dream', initials: 'SD', type: 'Content', reason: 'Adult Content in Moments', time: '5 min ago', status: 'Pending' },
  { id: 'REP-104', user: 'Bangla_Boss', initials: 'BB', type: 'User', reason: 'Harassment in live chat', time: '7 min ago', status: 'Pending' },
  { id: 'REP-105', user: 'Cute_Pakhi', initials: 'CP', type: 'Room', reason: 'Fake Info / Impersonation', time: '9 min ago', status: 'Pending' },
];

const INITIAL_LIVE_FEED = [
  { id: 1, text: 'User Riya_Queen reported a room', time: '1 min ago', color: 'text-rose-500', icon: AlertTriangle },
  { id: 2, text: 'User Gaming_Boy was blocked', time: '2 min ago', color: 'text-red-500', icon: Ban },
  { id: 3, text: 'Room #8421 closed for violation', time: '3 min ago', color: 'text-blue-500', icon: ShieldAlert },
  { id: 4, text: 'User Sweet_Dream warned', time: '4 min ago', color: 'text-amber-500', icon: AlertTriangle },
  { id: 5, text: 'User Bangla_Boss reported', time: '6 min ago', color: 'text-rose-600', icon: Flag },
  { id: 6, text: 'User Cute_Pakhi banned (7 days)', time: '8 min ago', color: 'text-red-600', icon: Gavel },
];

export function ModerationSafetyModule() {
  const [reports, setReports] = useState<PendingReport[]>(INITIAL_REPORTS);
  const [liveFeed, setLiveFeed] = useState(INITIAL_LIVE_FEED);
  const [range, setRange] = useState<'30d' | '7d'>('30d');
  const [typeFilter, setTypeFilter] = useState<'All' | 'User' | 'Room' | 'Content'>('All');
  const [toast, setToast] = useState<string | null>(null);

  // Safety Settings toggles
  const [safetySettings, setSafetySettings] = useState({
    autoMod: true,
    keywordFilter: true,
    adultFilter: true,
    spamProtection: true,
    reportThreshold: true,
  });

  // Modals
  const [reviewReport, setReviewReport] = useState<PendingReport | null>(null);
  const [showKeywordModal, setShowKeywordModal] = useState(false);
  const [keywords, setKeywords] = useState<string[]>(['scam', 'free-diamonds', 'hack', 'spam-link', 'abuse']);
  const [newKeyword, setNewKeyword] = useState('');

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 4000);
  };

  const handleReportAction = (report: PendingReport, action: 'Resolved' | 'Warned' | 'Banned') => {
    setReports((prev) =>
      prev.map((r) => (r.id === report.id ? { ...r, status: action } : r))
    );
    setLiveFeed((prev) => [
      {
        id: Date.now(),
        text: `Moderator marked ${report.user} (${report.id}) as ${action}`,
        time: 'Just now',
        color: action === 'Banned' ? 'text-red-600' : action === 'Warned' ? 'text-amber-500' : 'text-emerald-600',
        icon: action === 'Banned' ? Gavel : ShieldCheck,
      },
      ...prev.slice(0, 5),
    ]);
    setReviewReport(null);
    notify(`Recorded moderation action "${action}" for ${report.user} (${report.id}).`);
  };

  const filteredReports = reports.filter(
    (r) => typeFilter === 'All' || r.type === typeFilter
  );

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#4F46E5] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <Shield className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Moderation &amp; Safety
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Keep Fun Star safe, friendly and compliant for all users.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">Moderation &amp; Safety</span>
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
            <span className="text-xs font-semibold text-purple-100">Total Reports</span>
            <Flag className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">2,548</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.5%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#06B6D4] to-[#2563EB] shadow-md shadow-blue-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-cyan-100">Pending Review</span>
            <Users className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">
            {477 + reports.filter((r) => r.status === 'Pending').length}
          </div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +8.2%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Resolved Today</span>
            <CheckCircle2 className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">1,240</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +15.3%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">Blocked Users</span>
            <Slash className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">12,480</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +10.1%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] shadow-md shadow-pink-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-pink-100">Ban Actions</span>
            <ShieldAlert className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">3,210</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +13.7%
          </div>
        </div>
      </div>

      {/* Row 1: Reports Overview + Report Categories + Quick Actions */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Reports Overview (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D]">Reports Overview</h2>
            <select
              value={range}
              onChange={(e) => setRange(e.target.value as '30d' | '7d')}
              className="text-[11px] font-bold text-slate-600 bg-slate-100 rounded-lg px-2.5 py-1"
            >
              <option value="30d">Last 30 Days</option>
              <option value="7d">Last 7 Days</option>
            </select>
          </div>
          <div className="flex items-center gap-3 text-[10px] font-bold text-slate-500">
            <span className="flex items-center gap-1">
              <span className="w-2 h-2 rounded-full bg-[#7C3AED]" /> User Reports
            </span>
            <span className="flex items-center gap-1">
              <span className="w-2 h-2 rounded-full bg-[#2563EB]" /> Room Reports
            </span>
            <span className="flex items-center gap-1">
              <span className="w-2 h-2 rounded-full bg-[#22C55E]" /> Content Reports
            </span>
          </div>
          <div className="h-44 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart
                data={range === '30d' ? REPORTS_OVERVIEW_30D : REPORTS_OVERVIEW_7D}
                margin={{ top: 5, right: 8, left: -20, bottom: 0 }}
              >
                <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
                <XAxis dataKey="date" tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <YAxis tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <Tooltip contentStyle={{ borderRadius: 10, fontSize: 11 }} />
                <Line type="monotone" dataKey="user" stroke="#7C3AED" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="room" stroke="#2563EB" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="content" stroke="#22C55E" strokeWidth={2.5} dot={{ r: 3 }} />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Report Categories Donut (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D]">Report Categories</h2>
          <div className="grid grid-cols-2 items-center gap-2">
            <div className="h-44 relative">
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie
                    data={REPORT_CATEGORIES}
                    dataKey="value"
                    innerRadius={44}
                    outerRadius={68}
                    paddingAngle={3}
                  >
                    {REPORT_CATEGORIES.map((c) => (
                      <Cell key={c.name} fill={c.color} />
                    ))}
                  </Pie>
                  <Tooltip />
                </PieChart>
              </ResponsiveContainer>
              <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none">
                <span className="text-lg font-black text-[#17103D]">2,548</span>
                <span className="text-[10px] text-slate-400 font-semibold">Total</span>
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

        {/* Quick Actions (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-1.5">
            <Settings className="w-4 h-4 text-[#7138F5]" />
            Quick Actions
          </h2>
          <div className="grid grid-cols-3 gap-2">
            <button
              onClick={() => setReviewReport(reports[0])}
              className="p-2.5 rounded-xl bg-purple-50 text-[#7138F5] hover:bg-purple-100 flex flex-col items-center gap-1 text-[10px] font-bold text-center cursor-pointer"
            >
              <Flag className="w-4 h-4" /> Review Reports
            </button>
            <button
              onClick={() => notify('Opened Block User quick lookup.')}
              className="p-2.5 rounded-xl bg-rose-50 text-rose-600 hover:bg-rose-100 flex flex-col items-center gap-1 text-[10px] font-bold text-center cursor-pointer"
            >
              <Ban className="w-4 h-4" /> Block User
            </button>
            <button
              onClick={() => notify('Opened Ban Management queue.')}
              className="p-2.5 rounded-xl bg-emerald-50 text-emerald-700 hover:bg-emerald-100 flex flex-col items-center gap-1 text-[10px] font-bold text-center cursor-pointer"
            >
              <Gavel className="w-4 h-4" /> Ban User
            </button>
            <button
              onClick={() => notify('Safety Rules synced across all voice rooms.')}
              className="p-2.5 rounded-xl bg-blue-50 text-blue-700 hover:bg-blue-100 flex flex-col items-center gap-1 text-[10px] font-bold text-center cursor-pointer"
            >
              <ShieldCheck className="w-4 h-4" /> Safety Rules
            </button>
            <button
              onClick={() => setShowKeywordModal(true)}
              className="p-2.5 rounded-xl bg-amber-50 text-amber-700 hover:bg-amber-100 flex flex-col items-center gap-1 text-[10px] font-bold text-center cursor-pointer"
            >
              <Settings className="w-4 h-4" /> Keywords
            </button>
            <button
              onClick={() => notify('Moderator Activity Logs are up to date.')}
              className="p-2.5 rounded-xl bg-indigo-50 text-indigo-700 hover:bg-indigo-100 flex flex-col items-center gap-1 text-[10px] font-bold text-center cursor-pointer"
            >
              <FileText className="w-4 h-4" /> View Logs
            </button>
          </div>
        </div>
      </div>

      {/* Row 2: Pending Reports + Live Monitoring + Safety Settings */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Pending Reports (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between gap-2 flex-wrap">
            <div className="flex items-center gap-2">
              <h2 className="text-base font-extrabold text-[#17103D]">Pending Reports</h2>
              <span className="px-2 py-0.5 rounded-full bg-rose-500 text-white text-[10px] font-extrabold">
                {reports.filter((r) => r.status === 'Pending').length}
              </span>
            </div>
            <div className="flex items-center gap-1">
              {(['All', 'User', 'Room', 'Content'] as const).map((t) => (
                <button
                  key={t}
                  onClick={() => setTypeFilter(t)}
                  className={`px-2 py-0.5 rounded-md text-[10px] font-bold cursor-pointer ${
                    typeFilter === t ? 'bg-[#7138F5] text-white' : 'bg-slate-100 text-slate-600'
                  }`}
                >
                  {t}
                </button>
              ))}
            </div>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">User</th>
                  <th className="py-2">Type</th>
                  <th className="py-2">Reason</th>
                  <th className="py-2 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {filteredReports.map((r) => (
                  <tr key={r.id} className="hover:bg-slate-50/70">
                    <td className="py-2.5 font-bold text-[#17103D]">{r.user}</td>
                    <td className="py-2.5">
                      <span
                        className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${
                          r.type === 'User'
                            ? 'bg-rose-50 text-rose-700'
                            : r.type === 'Room'
                            ? 'bg-blue-50 text-blue-700'
                            : 'bg-amber-50 text-amber-700'
                        }`}
                      >
                        {r.type}
                      </span>
                    </td>
                    <td className="py-2.5 text-slate-600 truncate max-w-[140px]">{r.reason}</td>
                    <td className="py-2.5 text-right">
                      <div className="inline-flex items-center gap-1">
                        <button
                          onClick={() => setReviewReport(r)}
                          className="px-2 py-1 rounded-lg bg-purple-50 text-[#7138F5] text-[10px] font-bold hover:bg-purple-100 cursor-pointer"
                        >
                          View
                        </button>
                        {r.status === 'Pending' ? (
                          <button
                            onClick={() => handleReportAction(r, 'Resolved')}
                            title="Quick Resolve"
                            className="p-1 rounded-lg bg-emerald-100 text-emerald-700 hover:bg-emerald-200 cursor-pointer"
                          >
                            <Check className="w-3 h-3" />
                          </button>
                        ) : (
                          <span className="text-[10px] font-bold text-emerald-600">{r.status}</span>
                        )}
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Live Monitoring (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <span className="w-2.5 h-2.5 rounded-full bg-emerald-500 animate-pulse" />
              Live Monitoring
            </h2>
            <span className="text-xs font-bold text-[#7138F5]">Real-time</span>
          </div>
          <div className="space-y-2.5">
            {liveFeed.map((item) => {
              const Icon = item.icon;
              return (
                <div key={item.id} className="flex items-center justify-between gap-2 text-xs p-2 rounded-xl bg-slate-50/70">
                  <div className="flex items-center gap-2 min-w-0">
                    <Icon className={`w-3.5 h-3.5 shrink-0 ${item.color}`} />
                    <span className="font-semibold text-slate-700 truncate">{item.text}</span>
                  </div>
                  <span className="text-[10px] text-slate-400 shrink-0">{item.time}</span>
                </div>
              );
            })}
          </div>
        </div>

        {/* Safety Settings (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D]">Safety Settings</h2>
            <button
              onClick={() => setShowKeywordModal(true)}
              className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
            >
              Manage →
            </button>
          </div>
          <div className="space-y-2.5">
            {(
              [
                { key: 'autoMod', label: 'Auto Moderation' },
                { key: 'keywordFilter', label: 'Keyword Filter' },
                { key: 'adultFilter', label: 'Adult Content Filter' },
                { key: 'spamProtection', label: 'Spam Protection' },
                { key: 'reportThreshold', label: 'Report Threshold' },
              ] as const
            ).map((s) => {
              const on = safetySettings[s.key];
              return (
                <div key={s.key} className="flex items-center justify-between text-xs">
                  <span className="font-semibold text-slate-700">{s.label}</span>
                  <button
                    type="button"
                    onClick={() => {
                      setSafetySettings((prev) => ({ ...prev, [s.key]: !prev[s.key] }));
                      notify(`${s.label} ${!on ? 'enabled' : 'disabled'}.`);
                    }}
                    className={`w-9 h-5 rounded-full p-0.5 transition cursor-pointer ${
                      on ? 'bg-emerald-500' : 'bg-slate-300'
                    }`}
                  >
                    <div
                      className={`w-4 h-4 rounded-full bg-white shadow transition-transform ${
                        on ? 'translate-x-4' : 'translate-x-0'
                      }`}
                    />
                  </button>
                </div>
              );
            })}
          </div>
          <div className="flex items-center justify-between pt-2 border-t border-slate-100 text-xs">
            <span className="font-bold text-slate-500">Current Status:</span>
            <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-emerald-50 text-emerald-700 font-extrabold">
              <ShieldCheck className="w-3.5 h-3.5" /> Active
            </span>
          </div>
        </div>
      </div>

      {/* Bottom 4-Card Strip */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        <div className="rounded-2xl p-4 bg-emerald-50 border border-emerald-200/80 flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-emerald-500 text-white flex items-center justify-center shrink-0">
            <ShieldCheck className="w-6 h-6" />
          </div>
          <div>
            <div className="text-xs font-semibold text-slate-600">Community Safety Score</div>
            <div className="text-xl font-black text-[#17103D]">
              98.7% <span className="text-xs font-bold text-emerald-600">↑ +0.3%</span>
            </div>
          </div>
        </div>

        <div className="rounded-2xl p-4 bg-purple-50 border border-purple-200/80 flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-[#7138F5] text-white flex items-center justify-center shrink-0">
            <Users className="w-6 h-6" />
          </div>
          <div>
            <div className="text-xs font-semibold text-slate-600">Active Moderators</div>
            <div className="text-xl font-black text-[#17103D]">
              24 <span className="text-xs font-bold text-purple-600">↑ +1.0%</span>
            </div>
          </div>
        </div>

        <div className="rounded-2xl p-4 bg-sky-50 border border-sky-200/80 flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-blue-500 text-white flex items-center justify-center shrink-0">
            <Zap className="w-6 h-6" />
          </div>
          <div>
            <div className="text-xs font-semibold text-slate-600">Safety Actions Today</div>
            <div className="text-xl font-black text-[#17103D]">
              8,420 <span className="text-xs font-bold text-blue-600">↑ +12.2%</span>
            </div>
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-r from-[#5B21B6] to-[#2563EB] flex items-center justify-between gap-3">
          <div className="min-w-0">
            <div className="text-xs font-extrabold">Together for a Safer Fun Star</div>
            <div className="text-[10px] text-purple-100 mt-0.5">
              Audit-logged moderation &amp; instant safety enforcement.
            </div>
          </div>
          <button
            onClick={() => setReviewReport(reports[0])}
            className="px-3 py-1.5 rounded-xl bg-amber-400 text-[#17103D] text-[11px] font-extrabold shrink-0 hover:brightness-105 cursor-pointer"
          >
            Review →
          </button>
        </div>
      </div>

      {/* Case Review Modal */}
      {reviewReport && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">
                Moderation Case ({reviewReport.id})
              </h3>
              <button onClick={() => setReviewReport(null)} className="text-slate-400 cursor-pointer">
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="space-y-2 text-xs">
              <div className="p-3 rounded-xl bg-slate-50">
                <span className="text-slate-400">Target: </span>
                <strong className="text-[#17103D]">{reviewReport.user}</strong> ({reviewReport.type})
              </div>
              <div className="p-3 rounded-xl bg-slate-50">
                <span className="text-slate-400">Reason: </span>
                <strong className="text-[#17103D]">{reviewReport.reason}</strong>
              </div>
            </div>
            <div className="flex items-center justify-end gap-2 pt-2">
              <button
                onClick={() => handleReportAction(reviewReport, 'Warned')}
                className="px-3 py-2 rounded-xl bg-amber-100 text-amber-800 text-xs font-bold cursor-pointer"
              >
                Send Warning
              </button>
              <button
                onClick={() => handleReportAction(reviewReport, 'Banned')}
                className="px-3 py-2 rounded-xl bg-rose-600 text-white text-xs font-bold cursor-pointer"
              >
                Ban User
              </button>
              <button
                onClick={() => handleReportAction(reviewReport, 'Resolved')}
                className="px-3 py-2 rounded-xl bg-emerald-600 text-white text-xs font-bold cursor-pointer"
              >
                Resolve
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Keyword & Spam Filter Modal */}
      {showKeywordModal && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">Blocked Keywords &amp; Spam Filter</h3>
              <button onClick={() => setShowKeywordModal(false)} className="text-slate-400 cursor-pointer">
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="flex gap-2">
              <input
                type="text"
                value={newKeyword}
                onChange={(e) => setNewKeyword(e.target.value)}
                placeholder="Add blocked keyword..."
                className="flex-1 px-3 py-2 rounded-xl border border-slate-200 text-xs"
              />
              <button
                onClick={() => {
                  if (!newKeyword.trim()) return;
                  setKeywords((prev) => [...prev, newKeyword.trim().toLowerCase()]);
                  setNewKeyword('');
                }}
                className="px-3.5 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer"
              >
                Add
              </button>
            </div>
            <div className="flex flex-wrap gap-1.5">
              {keywords.map((kw) => (
                <span
                  key={kw}
                  className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full bg-rose-50 text-rose-700 text-xs font-bold"
                >
                  {kw}
                  <button
                    onClick={() => setKeywords((prev) => prev.filter((k) => k !== kw))}
                    className="hover:text-rose-900 cursor-pointer"
                  >
                    <X className="w-3 h-3" />
                  </button>
                </span>
              ))}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
