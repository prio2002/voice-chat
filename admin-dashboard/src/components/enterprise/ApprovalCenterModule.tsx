import { useState } from 'react';
import {
  Check,
  CheckCircle2,
  Clock,
  Download,
  FileText,
  Home,
  Hourglass,
  MessageSquare,
  Scale,
  ShieldCheck,
  Sparkles,
  ThumbsUp,
  UserCheck,
  Wrench,
  X,
  XCircle,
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

interface ApprovalRow {
  id: number;
  type: string;
  emoji: string;
  user: string;
  details: string;
  submitted: string;
  status: 'Pending' | 'Approved' | 'Rejected';
}

interface DisputeRow {
  id: number;
  type: string;
  user: string;
  issue: string;
  status: 'In Review' | 'Pending' | 'Resolved';
}

const INITIAL_APPROVALS: ApprovalRow[] = [
  { id: 1, type: 'Payment Approval', emoji: '💳', user: 'Riya_Queen', details: '$50.00 via bKash', submitted: 'Dec 30, 10:24', status: 'Pending' },
  { id: 2, type: 'Withdrawal Approval', emoji: '🏦', user: 'Gaming_Boy', details: '$120.00 to Bank', submitted: 'Dec 30, 09:50', status: 'Pending' },
  { id: 3, type: 'Refund Approval', emoji: '↩️', user: 'Sweet_Dream', details: '$25.00 (Service)', submitted: 'Dec 30, 09:32', status: 'Pending' },
  { id: 4, type: 'Host KYC Approval', emoji: '✅', user: 'Bangla_Boss', details: 'KYC Document', submitted: 'Dec 30, 08:45', status: 'Pending' },
  { id: 5, type: 'Agency Verification', emoji: '🏢', user: 'Voice Star Agency', details: 'Agency Request', submitted: 'Dec 30, 08:20', status: 'Pending' },
];

const INITIAL_DISPUTES: DisputeRow[] = [
  { id: 1, type: 'Payment Dispute', user: 'Riya_Queen', issue: 'Payment Failed', status: 'In Review' },
  { id: 2, type: 'Diamond Dispute', user: 'Gaming_Boy', issue: 'Missing Diamonds', status: 'In Review' },
  { id: 3, type: 'Withdrawal Dispute', user: 'Sweet_Dream', issue: 'Delay in Payment', status: 'Pending' },
  { id: 4, type: 'Account Dispute', user: 'Bangla_Boss', issue: 'Account Blocked', status: 'Pending' },
  { id: 5, type: 'Content Dispute', user: 'Cute_Pakhi', issue: 'Inappropriate', status: 'Resolved' },
];

const APPROVAL_PIE = [
  { name: 'Approved', value: 98.7, display: '4,862 (98.7%)', color: '#22C55E' },
  { name: 'Rejected', value: 1.3, display: '62 (1.3%)', color: '#F59E0B' },
  { name: 'Pending', value: 2.6, display: '128 (2.6%)', color: '#2563EB' },
];

const PERFORMANCE_CHART = [
  { date: 'Dec 1', approvals: 1650, rejections: 480, pending: 1020 },
  { date: 'Dec 7', approvals: 2040, rejections: 510, pending: 1280 },
  { date: 'Dec 14', approvals: 2350, rejections: 520, pending: 1460 },
  { date: 'Dec 21', approvals: 2560, rejections: 540, pending: 1680 },
  { date: 'Dec 30', approvals: 2980, rejections: 560, pending: 1990 },
];

const INITIAL_ACTIVITY = [
  { id: 1, time: '2 min ago', text: 'Payment approved for Riya_Queen ($50.00)', badge: 'Approved', color: 'bg-emerald-50 text-emerald-700' },
  { id: 2, time: '5 min ago', text: 'Dispute updated for Gaming_Boy (In Review)', badge: 'In Review', color: 'bg-amber-50 text-amber-700' },
  { id: 3, time: '7 min ago', text: 'Withdrawal approved for Sweet_Dream ($120.00)', badge: 'Approved', color: 'bg-emerald-50 text-emerald-700' },
  { id: 4, time: '10 min ago', text: 'KYC approved for Bangla_Boss', badge: 'Approved', color: 'bg-emerald-50 text-emerald-700' },
];

export function ApprovalCenterModule() {
  const [approvals, setApprovals] = useState<ApprovalRow[]>(INITIAL_APPROVALS);
  const [disputes, setDisputes] = useState<DisputeRow[]>(INITIAL_DISPUTES);
  const [activity, setActivity] = useState(INITIAL_ACTIVITY);
  const [activeTab, setActiveTab] = useState<'queue' | 'disputes' | 'history' | 'reports'>('queue');
  const [inspectDispute, setInspectDispute] = useState<DisputeRow | null>(null);
  const [toast, setToast] = useState<string | null>(null);

  const notify = (msg: string, badge = 'Approved') => {
    setToast(msg);
    setActivity((prev) => [
      { id: Date.now(), time: 'Just now', text: msg, badge, color: badge === 'Rejected' ? 'bg-rose-50 text-rose-700' : 'bg-emerald-50 text-emerald-700' },
      ...prev.slice(0, 4),
    ]);
    setTimeout(() => setToast(null), 4000);
  };

  const handleApprovalDecision = (row: ApprovalRow, decision: 'Approved' | 'Rejected') => {
    setApprovals((prev) => prev.map((a) => (a.id === row.id ? { ...a, status: decision } : a)));
    notify(`${row.type} ${decision.toLowerCase()} for ${row.user} (${row.details})`, decision);
  };

  const handleBulkDecision = (decision: 'Approved' | 'Rejected') => {
    setApprovals((prev) => prev.map((a) => (a.status === 'Pending' ? { ...a, status: decision } : a)));
    notify(`Bulk ${decision} all pending items in Approval Queue.`, decision);
  };

  const handleResolveDispute = (d: DisputeRow) => {
    setDisputes((prev) => prev.map((x) => (x.id === d.id ? { ...x, status: 'Resolved' } : x)));
    setInspectDispute(null);
    notify(`Resolved ${d.type} for ${d.user}.`, 'Resolved');
  };

  const handleExportCsv = () => {
    const headers = ['Type', 'User/Entity', 'Details', 'Submitted', 'Status'];
    const rows = approvals.map((a) => [`"${a.type}"`, a.user, `"${a.details}"`, `"${a.submitted}"`, a.status]);
    const csv = [headers.join(','), ...rows.map((r) => r.join(','))].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'myvoice-approvals-disputes.csv';
    a.click();
    URL.revokeObjectURL(url);
    notify('Exported Approval & Dispute Decision Logs to CSV.');
  };

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#4F46E5] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <ShieldCheck className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Approval Center &amp; Dispute Management
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Review approvals, handle disputes and resolve user issues.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">Approval Center &amp; Dispute Management</span>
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
            <span className="text-xs font-semibold text-cyan-100">Pending Approvals</span>
            <ShieldCheck className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">1,248</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.5%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Pending Disputes</span>
            <Hourglass className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">342</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +8.3%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#8B5CF6] to-[#6D28D9] shadow-md shadow-purple-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-purple-100">Resolved Today</span>
            <CheckCircle2 className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">1,870</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +16.7%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">Avg. Resolution</span>
            <Clock className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">2.8h</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↓ -14.3%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] shadow-md shadow-pink-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-pink-100">Success Rate</span>
            <ThumbsUp className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">98.7%</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +0.2%
          </div>
        </div>
      </div>

      {/* Sub-Tabs + Export Data */}
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="flex items-center gap-1.5 flex-wrap">
          {(
            [
              { id: 'queue', label: `Approval Queue (${approvals.filter((a) => a.status === 'Pending').length})` },
              { id: 'disputes', label: `Disputes (${disputes.filter((d) => d.status !== 'Resolved').length})` },
              { id: 'history', label: 'Resolution History' },
              { id: 'reports', label: 'Approval Reports' },
            ] as const
          ).map((t) => (
            <button
              key={t.id}
              onClick={() => setActiveTab(t.id)}
              className={`px-3.5 py-1.5 rounded-xl text-xs font-bold transition cursor-pointer ${
                activeTab === t.id
                  ? 'bg-[#7138F5] text-white shadow-xs'
                  : 'bg-white border border-slate-200 text-slate-600 hover:bg-slate-50'
              }`}
            >
              {t.label}
            </button>
          ))}
        </div>
        <button
          onClick={handleExportCsv}
          className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-xl bg-white border border-slate-200 text-xs font-bold text-[#7138F5] hover:bg-purple-50 cursor-pointer"
        >
          <Download className="w-3.5 h-3.5" /> Export Data
        </button>
      </div>

      {/* Row 1: Pending Approvals (7 cols) + Dispute Management (5 cols) */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        <div className="xl:col-span-7 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D]">Pending Approvals</h2>
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">Type</th>
                  <th className="py-2">User / Entity</th>
                  <th className="py-2">Details</th>
                  <th className="py-2">Submitted</th>
                  <th className="py-2 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {approvals.map((a) => (
                  <tr key={a.id} className="hover:bg-slate-50/70">
                    <td className="py-2.5 font-bold text-[#17103D]">{a.emoji} {a.type}</td>
                    <td className="py-2.5 font-semibold text-slate-700">{a.user}</td>
                    <td className="py-2.5 text-slate-500">{a.details}</td>
                    <td className="py-2.5 text-slate-400">{a.submitted}</td>
                    <td className="py-2.5 text-right">
                      {a.status === 'Pending' ? (
                        <div className="inline-flex items-center gap-1">
                          <button
                            onClick={() => handleApprovalDecision(a, 'Approved')}
                            className="px-2.5 py-1 rounded-lg bg-emerald-50 text-emerald-700 text-[10px] font-bold hover:bg-emerald-100 cursor-pointer"
                          >
                            ● Approve
                          </button>
                          <button
                            onClick={() => handleApprovalDecision(a, 'Rejected')}
                            className="px-2.5 py-1 rounded-lg bg-rose-50 text-rose-700 text-[10px] font-bold hover:bg-rose-100 cursor-pointer"
                          >
                            ● Reject
                          </button>
                        </div>
                      ) : (
                        <span className={`px-2.5 py-0.5 rounded-full text-[10px] font-bold ${a.status === 'Approved' ? 'bg-emerald-50 text-emerald-700' : 'bg-rose-50 text-rose-700'}`}>
                          {a.status}
                        </span>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D]">Dispute Management</h2>
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">Type</th>
                  <th className="py-2">User</th>
                  <th className="py-2">Status</th>
                  <th className="py-2 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {disputes.map((d) => (
                  <tr key={d.id} className="hover:bg-slate-50/70">
                    <td className="py-2.5 font-bold text-[#17103D]">{d.type}</td>
                    <td className="py-2.5 text-slate-600">{d.user}</td>
                    <td className="py-2.5">
                      <span
                        className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${
                          d.status === 'Resolved'
                            ? 'bg-emerald-50 text-emerald-700'
                            : d.status === 'In Review'
                            ? 'bg-amber-50 text-amber-700'
                            : 'bg-blue-50 text-blue-700'
                        }`}
                      >
                        {d.status}
                      </span>
                    </td>
                    <td className="py-2.5 text-right">
                      <button
                        onClick={() => setInspectDispute(d)}
                        className="px-2.5 py-1 rounded-lg bg-purple-50 text-[#7138F5] text-[10px] font-bold hover:bg-purple-100 cursor-pointer"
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
      </div>

      {/* Row 2: Approval Statistics + Approval Performance + Quick Actions */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D]">Approval Statistics</h2>
          <div className="grid grid-cols-2 items-center gap-2">
            <div className="h-36 relative">
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie data={APPROVAL_PIE} dataKey="value" innerRadius={38} outerRadius={58} paddingAngle={2}>
                    {APPROVAL_PIE.map((p) => (
                      <Cell key={p.name} fill={p.color} />
                    ))}
                  </Pie>
                </PieChart>
              </ResponsiveContainer>
              <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none">
                <span className="text-sm font-black text-[#17103D]">98.7%</span>
                <span className="text-[9px] text-slate-400">Success Rate</span>
              </div>
            </div>
            <div className="space-y-2 text-xs">
              {APPROVAL_PIE.map((p) => (
                <div key={p.name}>
                  <div className="flex items-center gap-1.5 font-bold text-[#17103D]">
                    <span className="w-2 h-2 rounded-full" style={{ backgroundColor: p.color }} />
                    {p.name}
                  </div>
                  <div className="pl-3.5 text-[11px] text-slate-500 font-semibold">{p.display}</div>
                </div>
              ))}
            </div>
          </div>
        </div>

        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-2.5">
          <h2 className="text-base font-extrabold text-[#17103D]">Approval Performance</h2>
          <div className="h-36 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={PERFORMANCE_CHART} margin={{ top: 5, right: 8, left: -24, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
                <XAxis dataKey="date" tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <YAxis tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <Tooltip contentStyle={{ borderRadius: 10, fontSize: 11 }} />
                <Line type="monotone" dataKey="approvals" stroke="#2563EB" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="pending" stroke="#22C55E" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="rejections" stroke="#EF4444" strokeWidth={2.5} dot={{ r: 3 }} />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </div>

        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D]">Quick Actions</h2>
          <div className="grid grid-cols-2 gap-2">
            <button onClick={() => handleBulkDecision('Approved')} className="p-2.5 rounded-xl bg-emerald-50 text-emerald-700 hover:bg-emerald-100 flex flex-col items-center gap-1 text-[10px] font-bold cursor-pointer">
              <Check className="w-4 h-4" /> Bulk Approve
            </button>
            <button onClick={() => handleBulkDecision('Rejected')} className="p-2.5 rounded-xl bg-rose-50 text-rose-700 hover:bg-rose-100 flex flex-col items-center gap-1 text-[10px] font-bold cursor-pointer">
              <XCircle className="w-4 h-4" /> Bulk Reject
            </button>
            <button onClick={() => setInspectDispute(disputes[0])} className="p-2.5 rounded-xl bg-purple-50 text-[#7138F5] hover:bg-purple-100 flex flex-col items-center gap-1 text-[10px] font-bold cursor-pointer">
              <Scale className="w-4 h-4" /> Dispute Tools
            </button>
            <button onClick={handleExportCsv} className="p-2.5 rounded-xl bg-amber-50 text-amber-700 hover:bg-amber-100 flex flex-col items-center gap-1 text-[10px] font-bold cursor-pointer">
              <FileText className="w-4 h-4" /> Export Report
            </button>
          </div>
        </div>
      </div>

      {/* Row 3: Recent Activity + Dispute Resolution Tools + Secure & Fair Platform Banner */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-2.5">
          <h2 className="text-base font-extrabold text-[#17103D]">Recent Activity</h2>
          {activity.map((act) => (
            <div key={act.id} className="flex items-center justify-between gap-2 text-xs p-2 rounded-xl bg-slate-50/70">
              <div className="min-w-0">
                <div className="font-semibold text-slate-700 truncate">{act.text}</div>
                <div className="text-[10px] text-slate-400">{act.time}</div>
              </div>
              <span className={`px-2 py-0.5 rounded-full text-[10px] font-bold shrink-0 ${act.color}`}>
                {act.badge}
              </span>
            </div>
          ))}
        </div>

        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Wrench className="w-4 h-4 text-[#7138F5]" />
            Dispute Resolution Tools
          </h2>
          <div className="grid grid-cols-2 sm:grid-cols-4 xl:grid-cols-2 gap-2">
            <button onClick={() => notify('AI Case Analysis: Payment receipt matches Google Play order.')} className="p-3 rounded-xl bg-purple-50 text-[#7138F5] text-[11px] font-bold flex flex-col items-center gap-1 cursor-pointer">
              <Sparkles className="w-4 h-4" /> Analyze Case
            </button>
            <button onClick={() => notify('Loaded complete user transaction & login history.')} className="p-3 rounded-xl bg-blue-50 text-blue-700 text-[11px] font-bold flex flex-col items-center gap-1 cursor-pointer">
              <UserCheck className="w-4 h-4" /> User History
            </button>
            <button onClick={() => notify('Added internal admin decision note to audit trail.')} className="p-3 rounded-xl bg-emerald-50 text-emerald-700 text-[11px] font-bold flex flex-col items-center gap-1 cursor-pointer">
              <MessageSquare className="w-4 h-4" /> Add Note
            </button>
            <button onClick={() => setInspectDispute(disputes[0])} className="p-3 rounded-xl bg-amber-50 text-amber-700 text-[11px] font-bold flex flex-col items-center gap-1 cursor-pointer">
              <CheckCircle2 className="w-4 h-4" /> Resolve Dispute
            </button>
          </div>
        </div>

        <div className="xl:col-span-4 rounded-2xl p-5 text-white bg-gradient-to-br from-[#6D28D9] via-[#5B21B6] to-[#2563EB] shadow-lg flex items-center justify-between gap-4">
          <div className="flex-1">
            <div className="text-base font-black">Secure &amp; Fair Platform</div>
            <p className="text-[11px] text-purple-100 mt-1">
              Transparent Approval Process for a Better Community
            </p>
            <button
              onClick={() => setActiveTab('queue')}
              className="mt-3 px-4 py-1.5 rounded-xl bg-amber-400 text-[#17103D] text-xs font-extrabold hover:brightness-105 cursor-pointer"
            >
              Manage Approvals →
            </button>
          </div>
          <Scale className="w-10 h-10 text-amber-300 shrink-0" />
        </div>
      </div>

      {/* Dispute Inspect Modal */}
      {inspectDispute && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">{inspectDispute.type}</h3>
              <button onClick={() => setInspectDispute(null)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <div className="space-y-2 text-xs">
              <div className="p-3 rounded-xl bg-slate-50"><span className="text-slate-400">User: </span><strong>{inspectDispute.user}</strong></div>
              <div className="p-3 rounded-xl bg-slate-50"><span className="text-slate-400">Issue: </span><strong>{inspectDispute.issue}</strong></div>
            </div>
            <div className="flex justify-end gap-2">
              <button onClick={() => setInspectDispute(null)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Close</button>
              <button onClick={() => handleResolveDispute(inspectDispute)} className="px-4 py-2 rounded-xl bg-emerald-600 text-white text-xs font-bold cursor-pointer">
                Mark Resolved
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
