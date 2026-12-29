import { useState } from 'react';
import {
  AlertTriangle,
  Ban,
  CheckCircle2,
  Eye,
  FileText,
  Gauge,
  Globe,
  Home,
  Search,
  Settings,
  Shield,
  ShieldAlert,
  ShieldCheck,
  UserCheck,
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

interface SuspiciousRow {
  id: number;
  userId: string;
  activityType: string;
  riskScore: number;
  status: 'High' | 'Medium' | 'Low';
  ip: string;
  device: string;
}

interface BlockedRow {
  id: number;
  userId: string;
  reason: string;
  blockedAt: string;
  status: 'Blocked' | 'Unblocked';
}

const RISK_PIE = [
  { name: 'Safe Users', value: 97.2, detail: '2,473,740', color: '#22C55E' },
  { name: 'Suspicious', value: 1.5, detail: '38,125', color: '#F59E0B' },
  { name: 'High Risk', value: 1.3, detail: '32,455', color: '#EF4444' },
];

const FRAUD_TRENDS = [
  { date: 'Dec 1', suspicious: 11, fraudulent: 19, blocked: 4.5 },
  { date: 'Dec 7', suspicious: 16.5, fraudulent: 26, blocked: 7.8 },
  { date: 'Dec 14', suspicious: 19, fraudulent: 31, blocked: 10.2 },
  { date: 'Dec 21', suspicious: 22, fraudulent: 34, blocked: 13.4 },
  { date: 'Dec 30', suspicious: 26, fraudulent: 41, blocked: 16.2 },
];

const INITIAL_SUSPICIOUS: SuspiciousRow[] = [
  { id: 1, userId: 'U12345', activityType: 'Multiple Login', riskScore: 95.2, status: 'High', ip: '192.168.1.10', device: 'Android 14 · 4 devices' },
  { id: 2, userId: 'U67890', activityType: 'Large Purchase', riskScore: 87.6, status: 'High', ip: '103.42.19.8', device: 'Android 13 · Emulator' },
  { id: 3, userId: 'U54321', activityType: 'Rapid Recharge', riskScore: 72.3, status: 'Medium', ip: '118.179.44.2', device: 'Android 14 · Pixel' },
  { id: 4, userId: 'U98765', activityType: 'Repeated Gift', riskScore: 61.8, status: 'Medium', ip: '45.120.11.5', device: 'Android 12 · Redmi' },
  { id: 5, userId: 'U13579', activityType: 'Unusual Location', riskScore: 48.5, status: 'Low', ip: '185.220.101.4', device: 'VPN Detected' },
];

const INITIAL_BLOCKED: BlockedRow[] = [
  { id: 1, userId: 'U12345', reason: 'Fraud Activity', blockedAt: 'Dec 30, 10:24', status: 'Blocked' },
  { id: 2, userId: 'U67890', reason: 'Multi Account', blockedAt: 'Dec 30, 09:50', status: 'Blocked' },
  { id: 3, userId: 'U54321', reason: 'Payment Fraud', blockedAt: 'Dec 29, 18:12', status: 'Blocked' },
  { id: 4, userId: 'U98765', reason: 'Abnormal Behavior', blockedAt: 'Dec 29, 16:20', status: 'Blocked' },
  { id: 5, userId: 'U13579', reason: 'Policy Violation', blockedAt: 'Dec 29, 14:17', status: 'Blocked' },
];

const RISK_ALERTS = [
  { id: 1, title: 'High Risk Activity Detected', detail: 'User ID: U12345 · 2 min ago', level: 'High' },
  { id: 2, title: 'Multiple Accounts Detected', detail: 'IP: 192.168.1.10 · 5 min ago', level: 'Medium' },
  { id: 3, title: 'Suspicious Payment', detail: 'Txn ID: TXN789456 · 8 min ago', level: 'Medium' },
  { id: 4, title: 'Abnormal Behavior', detail: 'User ID: U67890 · 12 min ago', level: 'Low' },
];

const TOP_RISK_COUNTRIES = [
  { flag: '🇧🇩', name: 'Bangladesh', share: '24.8%' },
  { flag: '🇮🇳', name: 'India', share: '22.1%' },
  { flag: '🇺🇸', name: 'USA', share: '18.6%' },
  { flag: '🇵🇰', name: 'Pakistan', share: '12.4%' },
  { flag: '🇮🇩', name: 'Indonesia', share: '8.9%' },
];

export function FraudRiskCenterModule() {
  const [suspicious] = useState<SuspiciousRow[]>(INITIAL_SUSPICIOUS);
  const [blocked, setBlocked] = useState<BlockedRow[]>(INITIAL_BLOCKED);
  const [inspectCase, setInspectCase] = useState<SuspiciousRow | null>(null);
  const [toast, setToast] = useState<string | null>(null);

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 4000);
  };

  const handleBlockUser = (row: SuspiciousRow) => {
    setBlocked((prev) => [
      { id: Date.now(), userId: row.userId, reason: row.activityType, blockedAt: 'Just now', status: 'Blocked' },
      ...prev,
    ]);
    setInspectCase(null);
    notify(`Blocked user ${row.userId} and revoked active sessions (Audit Logged).`);
  };

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#4F46E5] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <ShieldAlert className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Fraud Detection &amp; Risk Center
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Detect fraud, prevent abuse and keep Fun Star platform safe.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">Fraud Detection &amp; Risk Center</span>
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
            <span className="text-xs font-semibold text-cyan-100">Total Checks</span>
            <ShieldCheck className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">2,548,320</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +18.7%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Suspicious Activity</span>
            <AlertTriangle className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">24,580</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.3%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#8B5CF6] to-[#6D28D9] shadow-md shadow-purple-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-purple-100">Blocked Accounts</span>
            <Users className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">{8715 + blocked.length}</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +16.1%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">Fraud Loss Prevented</span>
            <Shield className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$428,750</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +24.8%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] shadow-md shadow-pink-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-pink-100">Risk Score</span>
            <Gauge className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">2.8%</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↓ -0.5%
          </div>
        </div>
      </div>

      {/* Row 1: Risk Overview + Fraud Trends + Risk Alerts */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Risk Overview Donut (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D]">Risk Overview</h2>
            <span className="text-xs font-bold text-[#7138F5]">Last 30 Days</span>
          </div>
          <div className="grid grid-cols-2 items-center gap-2">
            <div className="h-40 relative">
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie data={RISK_PIE} dataKey="value" innerRadius={42} outerRadius={64} paddingAngle={2}>
                    {RISK_PIE.map((p) => (
                      <Cell key={p.name} fill={p.color} />
                    ))}
                  </Pie>
                  <Tooltip />
                </PieChart>
              </ResponsiveContainer>
              <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none">
                <span className="text-base font-black text-[#17103D]">2.8%</span>
                <span className="text-[10px] text-slate-400">Risk Rate</span>
              </div>
            </div>
            <div className="space-y-2 text-xs">
              {RISK_PIE.map((p) => (
                <div key={p.name}>
                  <div className="flex items-center gap-1.5 font-bold text-[#17103D]">
                    <span className="w-2.5 h-2.5 rounded-full" style={{ backgroundColor: p.color }} />
                    {p.name}
                  </div>
                  <div className="pl-4 text-[11px] text-slate-500">
                    <strong>{p.value}%</strong> ({p.detail})
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* Fraud Trends (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D]">Fraud Trends</h2>
          <div className="flex items-center gap-3 text-[10px] font-bold text-slate-500">
            <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-[#F59E0B]" /> Suspicious</span>
            <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-[#EF4444]" /> Fraudulent</span>
            <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-[#2563EB]" /> Blocked</span>
          </div>
          <div className="h-40 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={FRAUD_TRENDS} margin={{ top: 5, right: 8, left: -24, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
                <XAxis dataKey="date" tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <YAxis tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <Tooltip contentStyle={{ borderRadius: 10, fontSize: 11 }} />
                <Line type="monotone" dataKey="suspicious" stroke="#F59E0B" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="fraudulent" stroke="#EF4444" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="blocked" stroke="#2563EB" strokeWidth={2.5} dot={{ r: 3 }} />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Risk Alerts (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <ShieldAlert className="w-4 h-4 text-[#7138F5]" />
            Risk Alerts
          </h2>
          <div className="space-y-2">
            {RISK_ALERTS.map((a) => (
              <div key={a.id} className="flex items-center justify-between gap-2 p-2 rounded-xl bg-slate-50/70 text-xs">
                <div className="min-w-0">
                  <div className="font-bold text-[#17103D] truncate">{a.title}</div>
                  <div className="text-[10px] text-slate-400 truncate">{a.detail}</div>
                </div>
                <span
                  className={`px-2 py-0.5 rounded-full text-[10px] font-bold shrink-0 ${
                    a.level === 'High'
                      ? 'bg-rose-100 text-rose-700'
                      : a.level === 'Medium'
                      ? 'bg-amber-100 text-amber-700'
                      : 'bg-blue-100 text-blue-700'
                  }`}
                >
                  {a.level}
                </span>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Row 2: Suspicious Activities + Blocked Accounts + Risk Control Tools */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Suspicious Activities (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <AlertTriangle className="w-4 h-4 text-rose-500" />
            Suspicious Activities
          </h2>
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">User</th>
                  <th className="py-2">Activity</th>
                  <th className="py-2">Risk</th>
                  <th className="py-2 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {suspicious.map((s) => (
                  <tr key={s.id}>
                    <td className="py-2.5 font-bold text-[#17103D]">{s.userId}</td>
                    <td className="py-2.5 text-slate-600">{s.activityType}</td>
                    <td className="py-2.5 font-extrabold text-rose-600">{s.riskScore}%</td>
                    <td className="py-2.5 text-right">
                      <button
                        onClick={() => setInspectCase(s)}
                        className="p-1.5 rounded-lg bg-purple-50 text-[#7138F5] hover:bg-purple-100 cursor-pointer"
                      >
                        <Eye className="w-3.5 h-3.5" />
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Blocked Accounts (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Ban className="w-4 h-4 text-rose-500" />
            Blocked Accounts
          </h2>
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">User</th>
                  <th className="py-2">Reason</th>
                  <th className="py-2">Blocked At</th>
                  <th className="py-2 text-right">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {blocked.slice(0, 5).map((b) => (
                  <tr key={b.id}>
                    <td className="py-2.5 font-bold text-[#17103D]">{b.userId}</td>
                    <td className="py-2.5 text-slate-600">{b.reason}</td>
                    <td className="py-2.5 text-slate-400">{b.blockedAt}</td>
                    <td className="py-2.5 text-right">
                      <button
                        onClick={() => {
                          setBlocked((prev) =>
                            prev.map((x) =>
                              x.id === b.id ? { ...x, status: x.status === 'Blocked' ? 'Unblocked' : 'Blocked' } : x
                            )
                          );
                          notify(`Updated block status for ${b.userId}.`);
                        }}
                        className={`px-2 py-0.5 rounded-full text-[10px] font-bold cursor-pointer ${
                          b.status === 'Blocked' ? 'bg-rose-50 text-rose-700' : 'bg-emerald-50 text-emerald-700'
                        }`}
                      >
                        {b.status}
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Risk Control Tools (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D]">Risk Control Tools</h2>
          <div className="grid grid-cols-3 gap-2">
            <button onClick={() => notify('Deep Fraud Scan completed: 0 critical wallet anomalies.')} className="p-2.5 rounded-xl bg-purple-50 text-[#7138F5] hover:bg-purple-100 flex flex-col items-center gap-1 text-[10px] font-bold text-center cursor-pointer">
              <Search className="w-4 h-4" /> Scan Now
            </button>
            <button onClick={() => notify('Fraud Rules Engine: 14 active automated rules.')} className="p-2.5 rounded-xl bg-emerald-50 text-emerald-700 hover:bg-emerald-100 flex flex-col items-center gap-1 text-[10px] font-bold text-center cursor-pointer">
              <ShieldCheck className="w-4 h-4" /> Rules
            </button>
            <button onClick={() => notify('Fraud Activity Logs synced.')} className="p-2.5 rounded-xl bg-blue-50 text-blue-700 hover:bg-blue-100 flex flex-col items-center gap-1 text-[10px] font-bold text-center cursor-pointer">
              <FileText className="w-4 h-4" /> Logs
            </button>
            <button onClick={() => setInspectCase(suspicious[0])} className="p-2.5 rounded-xl bg-rose-50 text-rose-700 hover:bg-rose-100 flex flex-col items-center gap-1 text-[10px] font-bold text-center cursor-pointer">
              <Ban className="w-4 h-4" /> Block User
            </button>
            <button onClick={() => notify('Whitelist updated for verified VIP/Host accounts.')} className="p-2.5 rounded-xl bg-indigo-50 text-indigo-700 hover:bg-indigo-100 flex flex-col items-center gap-1 text-[10px] font-bold text-center cursor-pointer">
              <UserCheck className="w-4 h-4" /> Whitelist
            </button>
            <button onClick={() => notify('Risk threshold set to 85% auto-block.')} className="p-2.5 rounded-xl bg-teal-50 text-teal-700 hover:bg-teal-100 flex flex-col items-center gap-1 text-[10px] font-bold text-center cursor-pointer">
              <Settings className="w-4 h-4" /> Settings
            </button>
          </div>
        </div>
      </div>

      {/* Row 3: Risk Score Distribution + Top Risk Countries + Security Center */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-2">
          <h2 className="text-base font-extrabold text-[#17103D]">Risk Score Distribution</h2>
          <div className="flex items-center gap-4">
            <div className="w-20 h-20 rounded-full border-4 border-emerald-500 flex flex-col items-center justify-center shrink-0">
              <span className="text-sm font-black text-[#17103D]">2.8%</span>
              <span className="text-[9px] text-rose-600 font-bold">High Risk</span>
            </div>
            <div className="space-y-1.5 text-xs flex-1">
              <div className="flex justify-between font-bold"><span>🟢 Low Risk</span> <span>97.2%</span></div>
              <div className="flex justify-between font-bold text-amber-600"><span>🟠 Medium Risk</span> <span>1.5%</span></div>
              <div className="flex justify-between font-bold text-rose-600"><span>🔴 High Risk</span> <span>1.3%</span></div>
            </div>
          </div>
        </div>

        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-2.5">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Globe className="w-4 h-4 text-[#7138F5]" />
            Top Risk Countries
          </h2>
          <div className="space-y-1.5 text-xs">
            {TOP_RISK_COUNTRIES.map((c) => (
              <div key={c.name} className="flex items-center justify-between">
                <span className="font-bold text-[#17103D]">{c.flag} {c.name}</span>
                <span className="font-extrabold text-slate-700">{c.share}</span>
              </div>
            ))}
          </div>
        </div>

        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex items-center justify-between gap-4">
          <div className="space-y-1.5 text-xs">
            <h2 className="text-base font-extrabold text-[#17103D] mb-2">Security Center</h2>
            <div className="flex items-center gap-1.5 font-semibold text-emerald-700"><CheckCircle2 className="w-3.5 h-3.5" /> Real-time Fraud Detection: Active</div>
            <div className="flex items-center gap-1.5 font-semibold text-emerald-700"><CheckCircle2 className="w-3.5 h-3.5" /> AI Risk Analysis: Enabled</div>
            <div className="flex items-center gap-1.5 font-semibold text-emerald-700"><CheckCircle2 className="w-3.5 h-3.5" /> Behavior Monitoring: Active</div>
            <div className="flex items-center gap-1.5 font-semibold text-emerald-700"><CheckCircle2 className="w-3.5 h-3.5" /> Auto Block: Enabled</div>
          </div>
          <div className="rounded-2xl p-4 text-white bg-gradient-to-b from-[#7138F5] to-[#3B0764] text-center shrink-0">
            <ShieldCheck className="w-8 h-8 mx-auto text-emerald-300 mb-1" />
            <div className="text-[11px] font-extrabold">Platform Secure</div>
          </div>
        </div>
      </div>

      {/* Inspect Suspicious Case Modal */}
      {inspectCase && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">
                Risk Case — {inspectCase.userId}
              </h3>
              <button onClick={() => setInspectCase(null)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <div className="grid grid-cols-2 gap-3 text-xs">
              <div className="p-3 rounded-xl bg-slate-50"><div className="text-slate-400">Activity</div><div className="font-bold">{inspectCase.activityType}</div></div>
              <div className="p-3 rounded-xl bg-slate-50"><div className="text-slate-400">Risk Score</div><div className="font-extrabold text-rose-600">{inspectCase.riskScore}%</div></div>
              <div className="p-3 rounded-xl bg-slate-50"><div className="text-slate-400">IP Address</div><div className="font-mono font-bold">{inspectCase.ip}</div></div>
              <div className="p-3 rounded-xl bg-slate-50"><div className="text-slate-400">Device</div><div className="font-bold">{inspectCase.device}</div></div>
            </div>
            <div className="flex justify-end gap-2">
              <button onClick={() => setInspectCase(null)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Dismiss</button>
              <button onClick={() => handleBlockUser(inspectCase)} className="px-4 py-2 rounded-xl bg-rose-600 text-white text-xs font-bold cursor-pointer">
                Block Account
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
