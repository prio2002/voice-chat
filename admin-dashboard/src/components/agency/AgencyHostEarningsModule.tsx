import { useState } from 'react';
import {
  Building2,
  Check,
  CheckCircle2,
  Crown,
  Edit3,
  Eye,
  Home,
  Lock,
  Mic,
  Save,
  Settings,
  ShieldCheck,
  Trash2,
  TrendingUp,
  Trophy,
  Users,
  Wallet,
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

interface AgencyRow {
  id: number;
  badge: string;
  name: string;
  country: string;
  flag: string;
  earnings: number;
  commission: number;
  status: 'Active' | 'Paused';
}

interface HostLedgerRow {
  id: number;
  host: string;
  initials: string;
  totalEarnings: number;
  withdrawn: number;
  balance: number;
  kycVerified: boolean;
  status: 'Active' | 'Hold';
}

interface PayoutRequestRow {
  id: string;
  target: string;
  badge: string;
  amount: number;
  method: string;
  status: 'Pending' | 'Approved' | 'Rejected';
  kycVerified: boolean;
  availableBalance: number;
  duplicateCheckPassed: boolean;
}

const INITIAL_AGENCIES: AgencyRow[] = [
  { id: 1, badge: '👑', name: 'Dream Agency', country: 'Bangladesh', flag: '🇧🇩', earnings: 12450, commission: 25, status: 'Active' },
  { id: 2, badge: '⭐', name: 'Voice Star Agency', country: 'India', flag: '🇮🇳', earnings: 11230, commission: 25, status: 'Active' },
  { id: 3, badge: '🌍', name: 'Global Voice Agency', country: 'USA', flag: '🇺🇸', earnings: 10870, commission: 25, status: 'Active' },
  { id: 4, badge: '🇧🇩', name: 'Bangla Voice Agency', country: 'Bangladesh', flag: '🇧🇩', earnings: 9950, commission: 25, status: 'Active' },
  { id: 5, badge: '🌏', name: 'Asia Voice Agency', country: 'Asia', flag: '🇸🇬', earnings: 8460, commission: 25, status: 'Active' },
];

const INITIAL_LEDGER: HostLedgerRow[] = [
  { id: 1, host: 'Riya_Queen', initials: 'RQ', totalEarnings: 5250, withdrawn: 2000, balance: 3250, kycVerified: true, status: 'Active' },
  { id: 2, host: 'Gaming_Boy', initials: 'GB', totalEarnings: 4870, withdrawn: 1500, balance: 3370, kycVerified: true, status: 'Active' },
  { id: 3, host: 'Sweet_Dream', initials: 'SD', totalEarnings: 4420, withdrawn: 1000, balance: 3420, kycVerified: true, status: 'Active' },
  { id: 4, host: 'Bangla_Boss', initials: 'BB', totalEarnings: 3980, withdrawn: 500, balance: 3480, kycVerified: true, status: 'Active' },
  { id: 5, host: 'Cute_Pakhi', initials: 'CP', totalEarnings: 3760, withdrawn: 300, balance: 3460, kycVerified: true, status: 'Active' },
];

const INITIAL_PAYOUTS: PayoutRequestRow[] = [
  { id: 'PAY-301', target: 'Riya_Queen', badge: '👑', amount: 500, method: 'Bank Transfer', status: 'Pending', kycVerified: true, availableBalance: 3250, duplicateCheckPassed: true },
  { id: 'PAY-302', target: 'Dream Agency', badge: '🏢', amount: 1000, method: 'Bank Transfer', status: 'Pending', kycVerified: true, availableBalance: 12450, duplicateCheckPassed: true },
  { id: 'PAY-303', target: 'Gaming_Boy', badge: '🎮', amount: 750, method: 'bKash Business', status: 'Approved', kycVerified: true, availableBalance: 3370, duplicateCheckPassed: true },
  { id: 'PAY-304', target: 'Bangla_Boss', badge: '🎙️', amount: 600, method: 'Bank Transfer', status: 'Pending', kycVerified: true, availableBalance: 3480, duplicateCheckPassed: true },
  { id: 'PAY-305', target: 'Voice Star', badge: '⭐', amount: 900, method: 'Bank Transfer', status: 'Approved', kycVerified: true, availableBalance: 11230, duplicateCheckPassed: true },
];

const EARNINGS_CHART = [
  { date: 'Dec 1', agency: 22, host: 11, total: 38 },
  { date: 'Dec 7', agency: 38, host: 23, total: 58 },
  { date: 'Dec 14', agency: 54, host: 32, total: 80 },
  { date: 'Dec 21', agency: 60, host: 38, total: 84 },
  { date: 'Dec 30', agency: 76, host: 46, total: 102 },
];

const PAYOUT_PIE = [
  { name: 'Paid', value: 78.5, color: '#22C55E' },
  { name: 'Pending', value: 21.5, color: '#F59E0B' },
];

const TOP_AGENCIES = [
  { rank: 1, badge: '👑', name: 'Dream Agency', revenue: '$45,230', growth: '+18.2%' },
  { rank: 2, badge: '⭐', name: 'Voice Star Agency', revenue: '$38,750', growth: '+16.7%' },
  { rank: 3, badge: '🌍', name: 'Global Voice Agency', revenue: '$32,540', growth: '+14.5%' },
];

export function AgencyHostEarningsModule() {
  const [agencies, setAgencies] = useState<AgencyRow[]>(INITIAL_AGENCIES);
  const [ledger] = useState<HostLedgerRow[]>(INITIAL_LEDGER);
  const [payouts, setPayouts] = useState<PayoutRequestRow[]>(INITIAL_PAYOUTS);
  const [mgmtTab, setMgmtTab] = useState<'agency' | 'host'>('agency');
  const [toast, setToast] = useState<string | null>(null);

  // Commission Settings
  const [commSettings, setCommSettings] = useState({
    defaultAgency: '25%',
    defaultHost: '70%',
    vipAgency: '30%',
    regional: '25%',
  });

  // Modals
  const [verifyPayout, setVerifyPayout] = useState<PayoutRequestRow | null>(null);
  const [showCreateAgency, setShowCreateAgency] = useState(false);
  const [newAgency, setNewAgency] = useState({ name: '', country: 'Bangladesh', commission: 25 });

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 4000);
  };

  const confirmApprovePayout = (req: PayoutRequestRow) => {
    setPayouts((prev) =>
      prev.map((p) => (p.id === req.id ? { ...p, status: 'Approved' } : p))
    );
    setVerifyPayout(null);
    notify(`Verified KYC, Balance & Tx — Approved payout ${req.id} ($${req.amount}) for ${req.target}.`);
  };

  const handleRejectPayout = (req: PayoutRequestRow) => {
    setPayouts((prev) =>
      prev.map((p) => (p.id === req.id ? { ...p, status: 'Rejected' } : p))
    );
    notify(`Rejected payout ${req.id} for ${req.target}.`);
  };

  const handleCreateAgency = (e: React.FormEvent) => {
    e.preventDefault();
    if (!newAgency.name.trim()) return;
    const created: AgencyRow = {
      id: agencies.length + 1,
      badge: '🏢',
      name: newAgency.name.trim(),
      country: newAgency.country,
      flag: newAgency.country === 'Bangladesh' ? '🇧🇩' : '🌍',
      earnings: 0,
      commission: Number(newAgency.commission) || 25,
      status: 'Active',
    };
    setAgencies((prev) => [created, ...prev]);
    setNewAgency({ name: '', country: 'Bangladesh', commission: 25 });
    setShowCreateAgency(false);
    notify(`Created new agency "${created.name}" (${created.commission}% commission).`);
  };

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#6D28D9] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <Crown className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Agency &amp; Host Earnings Management
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Manage agency commissions, host earnings and payouts.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">Agency &amp; Host Earnings</span>
        </div>
      </div>

      {/* Ledger Isolation & KYC Verification Policy Banner */}
      <div className="flex items-center gap-2 px-4 py-2.5 rounded-xl bg-indigo-50/80 border border-indigo-200/80 text-xs text-[#17103D] font-semibold">
        <Lock className="w-4 h-4 text-[#7138F5] shrink-0" />
        <span>
          <strong>Host Earnings Ledger</strong> is strictly isolated from <strong>User Diamond Wallet</strong>. Every withdrawal requires <strong>KYC, Available Balance &amp; Duplicate Transaction</strong> verification before approval.
        </span>
      </div>

      {/* Audit Toast */}
      {toast && (
        <div className="flex items-center justify-between px-4 py-2.5 rounded-xl bg-emerald-50 border border-emerald-200 text-xs font-semibold text-emerald-800">
          <span>✓ {toast}</span>
          <button onClick={() => setToast(null)} className="text-emerald-500 cursor-pointer"><X className="w-4 h-4" /></button>
        </div>
      )}

      {/* 5 Vibrant Gradient KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#06B6D4] to-[#2563EB] shadow-md shadow-blue-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-cyan-100">Total Agencies</span>
            <Building2 className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">{243 + agencies.length}</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.5%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Total Hosts</span>
            <Users className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">12,480</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +16.3%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#8B5CF6] to-[#6D28D9] shadow-md shadow-purple-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-purple-100">Total Earnings</span>
            <Wallet className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$124,780</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +18.7%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">Pending Payouts</span>
            <ShieldCheck className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$32,560</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +8.2%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] shadow-md shadow-pink-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-pink-100">This Month Revenue</span>
            <TrendingUp className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$89,750</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +14.9%
          </div>
        </div>
      </div>

      {/* Row 1: Agency/Host Management (7 cols) + Earnings Overview (5 cols) */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        <div className="xl:col-span-7 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3.5">
          <div className="flex items-center justify-between gap-2 flex-wrap">
            <div className="flex items-center gap-2">
              <button
                onClick={() => setMgmtTab('agency')}
                className={`inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-xl text-xs font-bold cursor-pointer ${
                  mgmtTab === 'agency' ? 'bg-[#7138F5] text-white' : 'bg-slate-100 text-slate-600'
                }`}
              >
                <Building2 className="w-3.5 h-3.5" /> Agency Management
              </button>
              <button
                onClick={() => setMgmtTab('host')}
                className={`inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-xl text-xs font-bold cursor-pointer ${
                  mgmtTab === 'host' ? 'bg-[#7138F5] text-white' : 'bg-slate-100 text-slate-600'
                }`}
              >
                <Mic className="w-3.5 h-3.5" /> Host Management
              </button>
            </div>
            <button onClick={() => setShowCreateAgency(true)} className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer">
              + New Agency →
            </button>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">#</th>
                  <th className="py-2">{mgmtTab === 'agency' ? 'Agency' : 'Host'}</th>
                  <th className="py-2">Country</th>
                  <th className="py-2">Total Earnings</th>
                  <th className="py-2">Commission</th>
                  <th className="py-2">Status</th>
                  <th className="py-2 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {agencies.map((ag, i) => (
                  <tr key={ag.id} className="hover:bg-slate-50/70">
                    <td className="py-2.5 font-bold text-slate-400">{i + 1}</td>
                    <td className="py-2.5 font-bold text-[#17103D]">
                      <span className="mr-1.5">{ag.badge}</span>
                      {ag.name}
                    </td>
                    <td className="py-2.5 text-slate-600">{ag.flag} {ag.country}</td>
                    <td className="py-2.5 font-extrabold text-[#17103D]">${ag.earnings.toLocaleString()}</td>
                    <td className="py-2.5 font-bold text-slate-700">{ag.commission}%</td>
                    <td className="py-2.5">
                      <span className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${ag.status === 'Active' ? 'bg-emerald-50 text-emerald-700' : 'bg-amber-50 text-amber-700'}`}>
                        ● {ag.status}
                      </span>
                    </td>
                    <td className="py-2.5 text-right">
                      <div className="inline-flex items-center gap-1">
                        <button onClick={() => notify(`Viewing earnings report for ${ag.name}.`)} className="p-1 rounded-md text-blue-600 hover:bg-blue-50 cursor-pointer"><Eye className="w-3.5 h-3.5" /></button>
                        <button
                          onClick={() => setAgencies((prev) => prev.map((x) => (x.id === ag.id ? { ...x, status: x.status === 'Active' ? 'Paused' : 'Active' } : x)))}
                          className="p-1 rounded-md text-purple-600 hover:bg-purple-50 cursor-pointer"
                        >
                          <Edit3 className="w-3.5 h-3.5" />
                        </button>
                        <button
                          onClick={() => {
                            setAgencies((prev) => prev.filter((x) => x.id !== ag.id));
                            notify(`Removed ${ag.name}.`);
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

        {/* Earnings Overview (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <TrendingUp className="w-4 h-4 text-[#7138F5]" />
              Earnings Overview
            </h2>
            <span className="text-xs font-bold text-slate-500">Last 30 Days</span>
          </div>
          <div className="flex items-center gap-3 text-[10px] font-bold text-slate-500">
            <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-[#0EA5E9]" /> Agency Earnings</span>
            <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-[#7C3AED]" /> Host Earnings</span>
            <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-[#22C55E]" /> Total Revenue</span>
          </div>
          <div className="h-48 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={EARNINGS_CHART} margin={{ top: 5, right: 8, left: -20, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
                <XAxis dataKey="date" tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <YAxis tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <Tooltip contentStyle={{ borderRadius: 10, fontSize: 11 }} />
                <Line type="monotone" dataKey="agency" stroke="#0EA5E9" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="host" stroke="#7C3AED" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="total" stroke="#22C55E" strokeWidth={2.5} dot={{ r: 3 }} />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </div>
      </div>

      {/* Row 2: Host Earnings Ledger + Withdrawal Requests + Commission Settings */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Host Earnings Ledger (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Mic className="w-4 h-4 text-[#7138F5]" />
            Host Earnings Ledger
          </h2>
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">Host</th>
                  <th className="py-2">Total</th>
                  <th className="py-2">Withdrawn</th>
                  <th className="py-2 text-right">Balance</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {ledger.map((row) => (
                  <tr key={row.id}>
                    <td className="py-2.5 font-bold text-[#17103D]">{row.host}</td>
                    <td className="py-2.5 font-semibold text-slate-600">${row.totalEarnings.toLocaleString()}</td>
                    <td className="py-2.5 text-slate-500">${row.withdrawn.toLocaleString()}</td>
                    <td className="py-2.5 text-right font-extrabold text-emerald-600">${row.balance.toLocaleString()}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Withdrawal Requests (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Wallet className="w-4 h-4 text-[#7138F5]" />
            Withdrawal Requests
          </h2>
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">Host/Agency</th>
                  <th className="py-2">Amount</th>
                  <th className="py-2">Method</th>
                  <th className="py-2">Status</th>
                  <th className="py-2 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {payouts.map((p) => (
                  <tr key={p.id}>
                    <td className="py-2.5 font-bold text-[#17103D]">{p.badge} {p.target}</td>
                    <td className="py-2.5 font-extrabold text-[#17103D]">${p.amount.toLocaleString()}</td>
                    <td className="py-2.5 text-slate-500">{p.method}</td>
                    <td className="py-2.5">
                      <span
                        className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${
                          p.status === 'Approved'
                            ? 'bg-emerald-50 text-emerald-700'
                            : p.status === 'Pending'
                            ? 'bg-amber-50 text-amber-700'
                            : 'bg-rose-50 text-rose-700'
                        }`}
                      >
                        {p.status}
                      </span>
                    </td>
                    <td className="py-2.5 text-right">
                      {p.status === 'Pending' ? (
                        <div className="inline-flex items-center gap-1">
                          <button
                            onClick={() => setVerifyPayout(p)}
                            title="Verify KYC & Approve"
                            className="p-1 rounded-md bg-emerald-100 text-emerald-700 hover:bg-emerald-200 cursor-pointer"
                          >
                            <Check className="w-3.5 h-3.5" />
                          </button>
                          <button
                            onClick={() => handleRejectPayout(p)}
                            title="Reject"
                            className="p-1 rounded-md bg-rose-100 text-rose-700 hover:bg-rose-200 cursor-pointer"
                          >
                            <X className="w-3.5 h-3.5" />
                          </button>
                        </div>
                      ) : (
                        <span className="text-[10px] text-slate-400 font-semibold">Done</span>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Commission Settings (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between space-y-3">
          <div className="space-y-3">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Settings className="w-4 h-4 text-[#7138F5]" />
              Commission Settings
            </h2>
            <div className="space-y-2.5 text-xs">
              {(
                [
                  { key: 'defaultAgency', label: 'Default Agency Commission', opts: ['20%', '25%', '30%'] },
                  { key: 'defaultHost', label: 'Default Host Commission', opts: ['60%', '65%', '70%', '75%'] },
                  { key: 'vipAgency', label: 'VIP Agency Commission', opts: ['25%', '30%', '35%'] },
                  { key: 'regional', label: 'Regional Commission', opts: ['15%', '20%', '25%'] },
                ] as const
              ).map((item) => (
                <div key={item.key} className="flex items-center justify-between gap-2">
                  <span className="font-semibold text-slate-600">{item.label}</span>
                  <select
                    value={commSettings[item.key]}
                    onChange={(e) => setCommSettings((c) => ({ ...c, [item.key]: e.target.value }))}
                    className="px-2.5 py-1 rounded-lg border border-slate-200 bg-white font-bold text-[#17103D]"
                  >
                    {item.opts.map((o) => (
                      <option key={o}>{o}</option>
                    ))}
                  </select>
                </div>
              ))}
            </div>
          </div>
          <button
            onClick={() => notify('Saved versioned Agency & Host Commission Settings.')}
            className="w-full py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] flex items-center justify-center gap-1.5 cursor-pointer"
          >
            <Save className="w-3.5 h-3.5" /> Save Settings
          </button>
        </div>
      </div>

      {/* Row 3: Payout Statistics + Top Performing Agencies + Grow Your Agency Business Banner */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Payout Statistics (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-2">
          <h2 className="text-base font-extrabold text-[#17103D]">Payout Statistics</h2>
          <div className="flex items-center gap-3">
            <div className="w-24 h-24 relative shrink-0">
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie data={PAYOUT_PIE} dataKey="value" innerRadius={30} outerRadius={44} paddingAngle={2}>
                    {PAYOUT_PIE.map((p) => (
                      <Cell key={p.name} fill={p.color} />
                    ))}
                  </Pie>
                </PieChart>
              </ResponsiveContainer>
              <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none">
                <span className="text-xs font-black text-[#17103D]">78.5%</span>
                <span className="text-[9px] text-slate-400">Paid</span>
              </div>
            </div>
            <div className="space-y-1.5 text-xs flex-1">
              <div className="flex justify-between font-bold"><span>🟢 Paid</span> <span>78.5%</span></div>
              <div className="flex justify-between font-bold text-slate-500"><span>🟠 Pending</span> <span>21.5%</span></div>
            </div>
          </div>
        </div>

        {/* Top Performing Agencies (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Trophy className="w-4 h-4 text-amber-500" />
            Top Performing Agencies
          </h2>
          <div className="space-y-2">
            {TOP_AGENCIES.map((a) => (
              <div key={a.rank} className="flex items-center justify-between p-2 rounded-xl bg-slate-50/70 text-xs">
                <div className="flex items-center gap-2">
                  <span className="w-4 font-extrabold text-slate-400">{a.rank}</span>
                  <span>{a.badge}</span>
                  <span className="font-bold text-[#17103D]">{a.name}</span>
                </div>
                <div className="flex items-center gap-3">
                  <span className="font-extrabold text-[#17103D]">{a.revenue}</span>
                  <span className="font-bold text-emerald-600">↑ {a.growth}</span>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Grow Your Agency Business Banner (4 cols) */}
        <div className="xl:col-span-4 rounded-2xl p-5 text-white bg-gradient-to-br from-[#6D28D9] via-[#5B21B6] to-[#312E81] shadow-lg flex items-center justify-between gap-4">
          <div className="w-14 h-14 rounded-2xl bg-amber-400/20 border border-amber-300/30 flex items-center justify-center shrink-0">
            <Trophy className="w-8 h-8 text-amber-300" />
          </div>
          <div className="flex-1 min-w-0">
            <div className="text-base font-black leading-tight">Grow Your Agency Business</div>
            <p className="text-[11px] text-purple-200 mt-1">More Hosts. More Earnings. More Success.</p>
            <button
              onClick={() => setShowCreateAgency(true)}
              className="mt-3 px-4 py-1.5 rounded-xl bg-amber-400 text-[#17103D] text-xs font-extrabold hover:brightness-105 cursor-pointer"
            >
              Create New Agency →
            </button>
          </div>
        </div>
      </div>

      {/* Pre-Approval KYC, Balance & Transaction Verification Modal */}
      {verifyPayout && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">
                Pre-Approval Verification ({verifyPayout.id})
              </h3>
              <button onClick={() => setVerifyPayout(null)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <div className="space-y-2 text-xs">
              <div className="flex items-center justify-between p-2.5 rounded-xl bg-emerald-50 text-emerald-800 font-bold">
                <span className="flex items-center gap-1.5"><CheckCircle2 className="w-4 h-4" /> KYC Verification</span>
                <span>Verified</span>
              </div>
              <div className="flex items-center justify-between p-2.5 rounded-xl bg-emerald-50 text-emerald-800 font-bold">
                <span className="flex items-center gap-1.5"><CheckCircle2 className="w-4 h-4" /> Host Earnings Balance</span>
                <span>${verifyPayout.availableBalance.toLocaleString()} ≥ ${verifyPayout.amount}</span>
              </div>
              <div className="flex items-center justify-between p-2.5 rounded-xl bg-emerald-50 text-emerald-800 font-bold">
                <span className="flex items-center gap-1.5"><CheckCircle2 className="w-4 h-4" /> Duplicate Tx Check</span>
                <span>Passed</span>
              </div>
            </div>
            <div className="flex justify-end gap-2 pt-2">
              <button onClick={() => setVerifyPayout(null)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Cancel</button>
              <button onClick={() => confirmApprovePayout(verifyPayout)} className="px-4 py-2 rounded-xl bg-emerald-600 text-white text-xs font-bold cursor-pointer">
                Confirm &amp; Approve Payout
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Create New Agency Modal */}
      {showCreateAgency && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <form onSubmit={handleCreateAgency} className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">Create New Agency</h3>
              <button type="button" onClick={() => setShowCreateAgency(false)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <div className="space-y-3 text-xs">
              <input required type="text" value={newAgency.name} onChange={(e) => setNewAgency((a) => ({ ...a, name: e.target.value }))} placeholder="Agency Name" className="w-full px-3 py-2 rounded-xl border border-slate-200" />
              <div className="grid grid-cols-2 gap-3">
                <input type="text" value={newAgency.country} onChange={(e) => setNewAgency((a) => ({ ...a, country: e.target.value }))} placeholder="Country" className="px-3 py-2 rounded-xl border border-slate-200" />
                <input type="number" min={5} max={50} value={newAgency.commission} onChange={(e) => setNewAgency((a) => ({ ...a, commission: Number(e.target.value) }))} placeholder="Commission %" className="px-3 py-2 rounded-xl border border-slate-200" />
              </div>
            </div>
            <div className="flex justify-end gap-2">
              <button type="button" onClick={() => setShowCreateAgency(false)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Cancel</button>
              <button type="submit" className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer">Create Agency</button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
}
