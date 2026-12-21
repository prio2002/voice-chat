import { useState } from 'react';
import {
  AlertTriangle,
  BarChart3,
  CheckCircle2,
  CreditCard,
  Download,
  Gem,
  Home,
  Lock,
  Plus,
  RotateCcw,
  Settings,
  ShieldCheck,
  Star,
  Users,
  Wallet,
  X,
  Zap,
} from 'lucide-react';
import {
  Area,
  AreaChart,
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

type FinanceSubTab = 'dashboard' | 'ledgers' | 'withdrawals' | 'gateways';

interface DiamondPackage {
  id: string;
  diamonds: number;
  priceUsd: string;
  priceBdt: number;
  bonus: number;
  bg: string;
  gemColor: string;
}

interface WithdrawalItem {
  id: string;
  host: string;
  initials: string;
  amount: number;
  method: string;
  status: 'Pending' | 'Approved' | 'Rejected';
  time: string;
}

interface GatewayItem {
  id: string;
  name: string;
  emoji: string;
  mode: 'Backend Verify Ready' | 'Disabled (Awaiting Approval)';
  enabled: boolean;
  region: string;
}

const REVENUE_DATA = {
  '7D': [
    { date: 'Mon', revenue: 98, diamonds: 64, withdrawals: 24 },
    { date: 'Tue', revenue: 112, diamonds: 78, withdrawals: 31 },
    { date: 'Wed', revenue: 108, diamonds: 74, withdrawals: 29 },
    { date: 'Thu', revenue: 134, diamonds: 92, withdrawals: 42 },
    { date: 'Fri', revenue: 152, diamonds: 108, withdrawals: 51 },
    { date: 'Sat', revenue: 168, diamonds: 122, withdrawals: 59 },
    { date: 'Sun', revenue: 156, diamonds: 114, withdrawals: 48 },
  ],
  '30D': [
    { date: 'Dec 1', revenue: 95, diamonds: 60, withdrawals: 22 },
    { date: 'Dec 7', revenue: 120, diamonds: 84, withdrawals: 46 },
    { date: 'Dec 14', revenue: 152, diamonds: 110, withdrawals: 62 },
    { date: 'Dec 21', revenue: 166, diamonds: 118, withdrawals: 68 },
    { date: 'Dec 30', revenue: 154, diamonds: 122, withdrawals: 56 },
  ],
  '90D': [
    { date: 'Oct', revenue: 310, diamonds: 215, withdrawals: 98 },
    { date: 'Nov', revenue: 420, diamonds: 295, withdrawals: 134 },
    { date: 'Dec', revenue: 518, diamonds: 368, withdrawals: 156 },
  ],
  '1Y': [
    { date: 'Q1', revenue: 210, diamonds: 145, withdrawals: 62 },
    { date: 'Q2', revenue: 295, diamonds: 210, withdrawals: 89 },
    { date: 'Q3', revenue: 365, diamonds: 268, withdrawals: 112 },
    { date: 'Q4', revenue: 482, diamonds: 342, withdrawals: 148 },
  ],
};

const PAYMENT_METHOD_PIE = [
  { name: 'bKash', value: 32.2, color: '#EC4899' },
  { name: 'Nagad', value: 28.7, color: '#F59E0B' },
  { name: 'Cards', value: 21.5, color: '#3B82F6' },
  { name: 'Google Play', value: 9.8, color: '#10B981' },
  { name: 'Others', value: 7.8, color: '#8B5CF6' },
];

const HOST_EARNINGS_SPARK = [
  { d: '1', v: 22 },
  { d: '2', v: 35 },
  { d: '3', v: 30 },
  { d: '4', v: 48 },
  { d: '5', v: 44 },
  { d: '6', v: 62 },
  { d: '7', v: 75 },
];

const FRAUD_SPARK = [
  { d: '1', v: 10 },
  { d: '2', v: 18 },
  { d: '3', v: 14 },
  { d: '4', v: 24 },
  { d: '5', v: 21 },
  { d: '6', v: 32 },
  { d: '7', v: 42 },
];

const INITIAL_PACKAGES: DiamondPackage[] = [
  { id: 'PKG-100', diamonds: 100, priceUsd: '$0.99', priceBdt: 115, bonus: 0, bg: 'bg-purple-50 border-purple-200/80', gemColor: 'text-purple-600' },
  { id: 'PKG-500', diamonds: 500, priceUsd: '$4.99', priceBdt: 580, bonus: 50, bg: 'bg-sky-50 border-sky-200/80', gemColor: 'text-sky-600' },
  { id: 'PKG-1000', diamonds: 1000, priceUsd: '$8.99', priceBdt: 1050, bonus: 150, bg: 'bg-emerald-50 border-emerald-200/80', gemColor: 'text-emerald-600' },
  { id: 'PKG-5000', diamonds: 5000, priceUsd: '$39.99', priceBdt: 4650, bonus: 1000, bg: 'bg-amber-50 border-amber-200/80', gemColor: 'text-amber-600' },
];

const RECENT_TRANSACTIONS = [
  { id: 1, txId: 'TXN-8901', user: 'Riya_Queen', initials: 'RQ', type: 'Purchase', amount: '$4.99', method: 'bKash', status: 'Success', verified: true, time: '2 min ago' },
  { id: 2, txId: 'TXN-8902', user: 'Gaming_Boy', initials: 'GB', type: 'Purchase', amount: '$9.99', method: 'Nagad', status: 'Success', verified: true, time: '3 min ago' },
  { id: 3, txId: 'TXN-8903', user: 'Sweet_Dream', initials: 'SD', type: 'Purchase', amount: '$19.99', method: 'Card', status: 'Success', verified: true, time: '5 min ago' },
  { id: 4, txId: 'TXN-8904', user: 'Bangla_Boss', initials: 'BB', type: 'Withdrawal', amount: '$50.00', method: 'Bank', status: 'Pending', verified: true, time: '7 min ago' },
  { id: 5, txId: 'TXN-8905', user: 'Cute_Pakhi', initials: 'CP', type: 'Refund', amount: '$9.99', method: 'bKash', status: 'Success', verified: true, time: '9 min ago' },
];

const INITIAL_WITHDRAWALS: WithdrawalItem[] = [
  { id: 'WDR-201', host: 'Riya_Queen', initials: 'RQ', amount: 100, method: 'Bank Transfer', status: 'Pending', time: '2 min ago' },
  { id: 'WDR-202', host: 'Gaming_Boy', initials: 'GB', amount: 50, method: 'bKash Business', status: 'Approved', time: '5 min ago' },
  { id: 'WDR-203', host: 'Sweet_Dream', initials: 'SD', amount: 200, method: 'Bank Transfer', status: 'Rejected', time: '8 min ago' },
  { id: 'WDR-204', host: 'Bangla_Boss', initials: 'BB', amount: 150, method: 'Nagad Business', status: 'Pending', time: '12 min ago' },
];

const INITIAL_GATEWAYS: GatewayItem[] = [
  { id: 'gw-bkash', name: 'bKash', emoji: '💗', mode: 'Disabled (Awaiting Approval)', enabled: false, region: 'Bangladesh (BDT)' },
  { id: 'gw-nagad', name: 'Nagad', emoji: '🧡', mode: 'Disabled (Awaiting Approval)', enabled: false, region: 'Bangladesh (BDT)' },
  { id: 'gw-gplay', name: 'Google Play', emoji: '▶️', mode: 'Backend Verify Ready', enabled: true, region: 'Global Android' },
  { id: 'gw-intl', name: 'International', emoji: '💳', mode: 'Disabled (Awaiting Approval)', enabled: false, region: 'Global Cards' },
];

export function AdminPaymentCenter() {
  const [subTab, setSubTab] = useState<FinanceSubTab>('dashboard');
  const [revRange, setRevRange] = useState<'7D' | '30D' | '90D' | '1Y'>('30D');
  const [hostPeriod, setHostPeriod] = useState<'This Month' | 'Last Month' | 'This Year'>('This Month');
  const [packages, setPackages] = useState<DiamondPackage[]>(INITIAL_PACKAGES);
  const [withdrawals, setWithdrawals] = useState<WithdrawalItem[]>(INITIAL_WITHDRAWALS);
  const [gateways] = useState<GatewayItem[]>(INITIAL_GATEWAYS);
  const [toast, setToast] = useState<string | null>(null);

  // Add Package Modal
  const [showAddPkg, setShowAddPkg] = useState(false);
  const [pkgForm, setPkgForm] = useState({ diamonds: 2500, priceUsd: '$19.99', priceBdt: 2350, bonus: 300 });

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 4000);
  };

  const handleWithdrawalAction = (id: string, nextStatus: 'Approved' | 'Rejected') => {
    setWithdrawals((prev) =>
      prev.map((w) => (w.id === id ? { ...w, status: nextStatus } : w))
    );
    notify(`Withdrawal ${id} marked as ${nextStatus} (Immutable Financial Audit Log recorded).`);
  };

  const handleAddPackage = (e: React.FormEvent) => {
    e.preventDefault();
    const newPkg: DiamondPackage = {
      id: `PKG-${pkgForm.diamonds}`,
      diamonds: Number(pkgForm.diamonds),
      priceUsd: pkgForm.priceUsd,
      priceBdt: Number(pkgForm.priceBdt),
      bonus: Number(pkgForm.bonus),
      bg: 'bg-indigo-50 border-indigo-200/80',
      gemColor: 'text-indigo-600',
    };
    setPackages((prev) => [...prev, newPkg]);
    setShowAddPkg(false);
    notify(`Added Diamond Package: ${newPkg.diamonds.toLocaleString()} Diamonds (${newPkg.priceUsd}).`);
  };

  const handleExportCsv = () => {
    const headers = ['Tx ID', 'User', 'Type', 'Amount', 'Payment Method', 'Status', 'Backend Verified', 'Time'];
    const rows = RECENT_TRANSACTIONS.map((t) => [
      t.txId,
      t.user,
      t.type,
      t.amount,
      t.method,
      t.status,
      t.verified ? 'Yes' : 'No',
      t.time,
    ]);
    const csv = [headers.join(','), ...rows.map((r) => r.join(','))].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'myvoice-financial-report.csv';
    a.click();
    URL.revokeObjectURL(url);
    notify('Exported Financial & Transaction Report to CSV.');
  };

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#4F46E5] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <Wallet className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Recharge &amp; Finance Management
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Manage diamonds, payments, host earnings and financial operations.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span>Recharge &amp; Finance</span>
          <span>/</span>
          <span className="text-[#17103D] font-bold">Finance Dashboard</span>
        </div>
      </div>

      {/* Financial Ledger Separation & Backend Verification Policy Bar */}
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-2 px-4 py-2.5 rounded-xl bg-indigo-50/80 border border-indigo-200/80 text-xs">
        <div className="flex items-center gap-2 text-[#17103D] font-semibold">
          <Lock className="w-4 h-4 text-[#7138F5] shrink-0" />
          <span>
            Strict Ledger Separation Active: <strong>User Diamond Wallet</strong> &amp;{' '}
            <strong>Host Earnings Ledger</strong> are isolated. Diamonds are credited only after{' '}
            <strong>Backend Verification</strong>.
          </span>
        </div>
        <div className="flex items-center gap-1 bg-white p-1 rounded-lg border border-indigo-100 shrink-0 self-start">
          {(
            [
              { id: 'dashboard', label: 'Dashboard' },
              { id: 'ledgers', label: 'Separate Ledgers' },
              { id: 'withdrawals', label: 'Withdrawals' },
              { id: 'gateways', label: 'Gateways' },
            ] as const
          ).map((t) => (
            <button
              key={t.id}
              onClick={() => setSubTab(t.id)}
              className={`px-2.5 py-1 rounded-md text-[11px] font-bold transition cursor-pointer ${
                subTab === t.id
                  ? 'bg-[#7138F5] text-white'
                  : 'text-slate-600 hover:bg-slate-100'
              }`}
            >
              {t.label}
            </button>
          ))}
        </div>
      </div>

      {/* Audit Toast */}
      {toast && (
        <div className="flex items-center justify-between px-4 py-2.5 rounded-xl bg-emerald-50 border border-emerald-200 text-xs font-semibold text-emerald-800">
          <span>✓ {toast}</span>
          <button onClick={() => setToast(null)} className="text-emerald-500 hover:text-emerald-800 cursor-pointer">
            <X className="w-4 h-4" />
          </button>
        </div>
      )}

      {/* 5 Vibrant Gradient KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#7C3AED] to-[#4F46E5] shadow-md shadow-purple-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-purple-100">Total Revenue</span>
            <Gem className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$1,248,320</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +18.5%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#06B6D4] to-[#2563EB] shadow-md shadow-blue-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-cyan-100">Total Diamonds Sold</span>
            <Wallet className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">482,750</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +16.2%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Host Earnings</span>
            <Users className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$320,540</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +14.8%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">Total Withdrawals</span>
            <CreditCard className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$156,870</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.1%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] shadow-md shadow-pink-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-pink-100">Refunds</span>
            <RotateCcw className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$24,320</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +8.7%
          </div>
        </div>
      </div>

      {subTab === 'ledgers' ? (
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-5">
          {/* User Diamond Wallet Ledger */}
          <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
            <div className="flex items-center justify-between">
              <div>
                <h2 className="text-base font-extrabold text-[#17103D]">
                  💎 User Diamond Wallet Ledger (Virtual Currency)
                </h2>
                <p className="text-[11px] text-slate-500">
                  Non-withdrawable in-app Diamonds — credited only via verified backend RPC
                </p>
              </div>
              <span className="px-2.5 py-1 rounded-full bg-purple-50 text-[#7138F5] text-[11px] font-bold">
                Immutable
              </span>
            </div>
            <div className="space-y-2 text-xs">
              {[
                { id: 'DL-1041', user: 'Riya_Queen', delta: '+550 💎', reason: 'Google Play Verified (SKU: mv_550)', time: '2m ago' },
                { id: 'DL-1040', user: 'Gaming_Boy', delta: '-1,000 💎', reason: 'Sent Car Gift to Riya_Queen', time: '5m ago' },
                { id: 'DL-1039', user: 'Sweet_Dream', delta: '+1,200 💎', reason: 'Google Play Verified (SKU: mv_1200)', time: '11m ago' },
              ].map((entry) => (
                <div key={entry.id} className="flex items-center justify-between p-3 rounded-xl bg-slate-50 border border-slate-200/60">
                  <div>
                    <div className="font-bold text-[#17103D]">{entry.user} · <span className="text-slate-400">{entry.id}</span></div>
                    <div className="text-[11px] text-slate-500">{entry.reason}</div>
                  </div>
                  <div className="text-right">
                    <div className={`font-extrabold ${entry.delta.startsWith('+') ? 'text-emerald-600' : 'text-rose-600'}`}>
                      {entry.delta}
                    </div>
                    <div className="text-[10px] text-slate-400">{entry.time}</div>
                  </div>
                </div>
              ))}
            </div>
          </div>

          {/* Host Earnings Ledger */}
          <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
            <div className="flex items-center justify-between">
              <div>
                <h2 className="text-base font-extrabold text-[#17103D]">
                  💵 Host Earnings Ledger (Withdrawable Liability)
                </h2>
                <p className="text-[11px] text-slate-500">
                  Separate cash earnings calculated from gift commission rules (versioned)
                </p>
              </div>
              <span className="px-2.5 py-1 rounded-full bg-emerald-50 text-emerald-700 text-[11px] font-bold">
                Isolated
              </span>
            </div>
            <div className="space-y-2 text-xs">
              {[
                { id: 'HE-5091', host: 'Riya_Queen', amount: '+$14.50', state: 'Pending Settlement', time: '5m ago' },
                { id: 'HE-5090', host: 'Bangla_Boss', amount: '+$42.00', state: 'Available for Payout', time: '1h ago' },
                { id: 'HE-5089', host: 'Gaming_Boy', amount: '-$50.00', state: 'Withdrawn (WDR-202)', time: '3h ago' },
              ].map((entry) => (
                <div key={entry.id} className="flex items-center justify-between p-3 rounded-xl bg-slate-50 border border-slate-200/60">
                  <div>
                    <div className="font-bold text-[#17103D]">{entry.host} · <span className="text-slate-400">{entry.id}</span></div>
                    <div className="text-[11px] text-slate-500">{entry.state}</div>
                  </div>
                  <div className="text-right">
                    <div className={`font-extrabold ${entry.amount.startsWith('+') ? 'text-emerald-600' : 'text-blue-600'}`}>
                      {entry.amount}
                    </div>
                    <div className="text-[10px] text-slate-400">{entry.time}</div>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>
      ) : subTab === 'gateways' ? (
        <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-4">
          <div className="flex items-center justify-between">
            <div>
              <h2 className="text-base font-extrabold text-[#17103D]">Payment Gateway Configuration</h2>
              <p className="text-xs text-slate-500">
                Local &amp; international gateways remain disabled until merchant approval is completed.
              </p>
            </div>
          </div>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {gateways.map((gw) => (
              <div key={gw.id} className="p-4 rounded-2xl border border-slate-200 bg-slate-50/60 flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <div className="text-2xl">{gw.emoji}</div>
                  <div>
                    <div className="text-sm font-extrabold text-[#17103D]">{gw.name}</div>
                    <div className="text-[11px] text-slate-500">{gw.region}</div>
                  </div>
                </div>
                <span
                  className={`px-2.5 py-1 rounded-full text-[11px] font-bold ${
                    gw.enabled
                      ? 'bg-emerald-100 text-emerald-700'
                      : 'bg-amber-100 text-amber-800'
                  }`}
                >
                  {gw.mode}
                </span>
              </div>
            ))}
          </div>
        </div>
      ) : (
        <>
          {/* Row 1: Revenue Overview + Payment Methods + Diamond Packages */}
          <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
            {/* Revenue Overview (5 cols) */}
            <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
              <div className="flex items-center justify-between gap-2 flex-wrap">
                <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
                  <BarChart3 className="w-4 h-4 text-[#7138F5]" />
                  Revenue Overview
                </h2>
                <div className="flex items-center gap-1 bg-slate-100 p-0.5 rounded-lg">
                  {(['7D', '30D', '90D', '1Y'] as const).map((r) => (
                    <button
                      key={r}
                      onClick={() => setRevRange(r)}
                      className={`px-2.5 py-1 rounded-md text-[11px] font-bold transition cursor-pointer ${
                        revRange === r ? 'bg-[#7138F5] text-white' : 'text-slate-600'
                      }`}
                    >
                      {r}
                    </button>
                  ))}
                </div>
              </div>

              <div className="flex items-center gap-3 text-[10px] font-bold text-slate-500">
                <span className="flex items-center gap-1">
                  <span className="w-2 h-2 rounded-full bg-[#7138F5]" /> Revenue
                </span>
                <span className="flex items-center gap-1">
                  <span className="w-2 h-2 rounded-full bg-[#0EA5E9]" /> Diamonds Sold
                </span>
                <span className="flex items-center gap-1">
                  <span className="w-2 h-2 rounded-full bg-[#10B981]" /> Withdrawals
                </span>
              </div>

              <div className="h-48 w-full">
                <ResponsiveContainer width="100%" height="100%">
                  <LineChart data={REVENUE_DATA[revRange]} margin={{ top: 5, right: 8, left: -20, bottom: 0 }}>
                    <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
                    <XAxis dataKey="date" tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                    <YAxis tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                    <Tooltip contentStyle={{ borderRadius: 10, fontSize: 11 }} />
                    <Line type="monotone" dataKey="revenue" stroke="#7138F5" strokeWidth={2.5} dot={{ r: 3 }} />
                    <Line type="monotone" dataKey="diamonds" stroke="#0EA5E9" strokeWidth={2.5} dot={{ r: 3 }} />
                    <Line type="monotone" dataKey="withdrawals" stroke="#10B981" strokeWidth={2.5} dot={{ r: 3 }} />
                  </LineChart>
                </ResponsiveContainer>
              </div>
            </div>

            {/* Payment Methods Donut (4 cols) */}
            <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
              <div className="flex items-center justify-between">
                <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
                  <CreditCard className="w-4 h-4 text-[#7138F5]" />
                  Payment Methods
                </h2>
                <button
                  onClick={() => setSubTab('gateways')}
                  className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
                >
                  View All →
                </button>
              </div>

              <div className="grid grid-cols-2 items-center gap-2">
                <div className="h-44 relative">
                  <ResponsiveContainer width="100%" height="100%">
                    <PieChart>
                      <Pie
                        data={PAYMENT_METHOD_PIE}
                        dataKey="value"
                        innerRadius={44}
                        outerRadius={68}
                        paddingAngle={3}
                      >
                        {PAYMENT_METHOD_PIE.map((entry) => (
                          <Cell key={entry.name} fill={entry.color} />
                        ))}
                      </Pie>
                      <Tooltip />
                    </PieChart>
                  </ResponsiveContainer>
                  <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none">
                    <span className="text-base font-black text-[#17103D]">$1.24M</span>
                    <span className="text-[10px] text-slate-400 font-semibold">Total</span>
                  </div>
                </div>

                <div className="space-y-2 text-xs">
                  {PAYMENT_METHOD_PIE.map((m) => (
                    <div key={m.name} className="flex items-center justify-between">
                      <span className="flex items-center gap-1.5 text-slate-600 font-semibold">
                        <span className="w-2.5 h-2.5 rounded-full" style={{ backgroundColor: m.color }} />
                        {m.name}
                      </span>
                      <span className="font-extrabold text-[#17103D]">{m.value}%</span>
                    </div>
                  ))}
                </div>
              </div>
            </div>

            {/* Diamond Packages (3 cols) */}
            <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
              <div className="flex items-center justify-between">
                <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-1.5">
                  <Gem className="w-4 h-4 text-[#7138F5]" />
                  Diamond Packages
                </h2>
                <button
                  onClick={() => setShowAddPkg(true)}
                  className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
                >
                  Manage →
                </button>
              </div>

              <div className="grid grid-cols-2 gap-2.5">
                {packages.slice(0, 4).map((pkg) => (
                  <div
                    key={pkg.id}
                    className={`p-3 rounded-2xl border text-center ${pkg.bg}`}
                  >
                    <Gem className={`w-6 h-6 mx-auto mb-1 ${pkg.gemColor}`} />
                    <div className="text-sm font-black text-[#17103D]">
                      {pkg.diamonds.toLocaleString()}
                    </div>
                    <div className="text-xs font-bold text-slate-600">{pkg.priceUsd}</div>
                  </div>
                ))}
              </div>
            </div>
          </div>

          {/* Row 2: Recent Transactions + Host Earnings Summary + Withdrawal Requests */}
          <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
            {/* Recent Transactions (5 cols) */}
            <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
              <div className="flex items-center justify-between">
                <h2 className="text-base font-extrabold text-[#17103D]">Recent Transactions</h2>
                <button
                  onClick={() => setSubTab('ledgers')}
                  className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
                >
                  View Ledgers →
                </button>
              </div>
              <div className="overflow-x-auto">
                <table className="w-full text-left border-collapse text-xs">
                  <thead>
                    <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                      <th className="py-2">User</th>
                      <th className="py-2">Type</th>
                      <th className="py-2">Amount</th>
                      <th className="py-2">Method</th>
                      <th className="py-2">Status</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {RECENT_TRANSACTIONS.map((tx) => (
                      <tr key={tx.id} className="hover:bg-slate-50/70">
                        <td className="py-2.5 font-bold text-[#17103D]">{tx.user}</td>
                        <td className="py-2.5 text-slate-600">{tx.type}</td>
                        <td className="py-2.5 font-extrabold text-[#17103D]">{tx.amount}</td>
                        <td className="py-2.5 text-slate-600">{tx.method}</td>
                        <td className="py-2.5">
                          <span
                            className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${
                              tx.status === 'Success'
                                ? 'bg-emerald-50 text-emerald-700'
                                : 'bg-amber-50 text-amber-700'
                            }`}
                          >
                            {tx.status}
                          </span>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>

            {/* Host Earnings Summary (4 cols) */}
            <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between space-y-3">
              <div>
                <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2 mb-3">
                  <Star className="w-4 h-4 text-amber-500" />
                  Host Earnings Summary
                </h2>
                <div className="grid grid-cols-3 gap-1 bg-slate-100 p-1 rounded-xl">
                  {(['This Month', 'Last Month', 'This Year'] as const).map((p) => (
                    <button
                      key={p}
                      onClick={() => setHostPeriod(p)}
                      className={`py-1 rounded-lg text-[11px] font-bold transition cursor-pointer ${
                        hostPeriod === p ? 'bg-[#7138F5] text-white' : 'text-slate-600'
                      }`}
                    >
                      {p}
                    </button>
                  ))}
                </div>
              </div>

              <div className="flex items-center justify-between gap-3">
                <div>
                  <div className="text-2xl font-black text-[#17103D]">
                    {hostPeriod === 'This Month'
                      ? '$286,420'
                      : hostPeriod === 'Last Month'
                      ? '$243,100'
                      : '$1,840,900'}
                  </div>
                  <div className="text-[11px] text-slate-400">Total Host Earnings</div>
                  <div className="text-xs font-extrabold text-emerald-600 mt-1">↑ +17.8%</div>
                </div>
                <div className="w-36 h-20">
                  <ResponsiveContainer width="100%" height="100%">
                    <AreaChart data={HOST_EARNINGS_SPARK}>
                      <Area type="monotone" dataKey="v" stroke="#7138F5" strokeWidth={2} fill="#EDE9FE" />
                    </AreaChart>
                  </ResponsiveContainer>
                </div>
              </div>

              <div className="grid grid-cols-3 gap-2 pt-3 border-t border-slate-100 text-center">
                <div>
                  <div className="text-[10px] text-slate-400 font-semibold">Approved</div>
                  <div className="text-xs font-extrabold text-[#17103D]">$256,120</div>
                </div>
                <div>
                  <div className="text-[10px] text-slate-400 font-semibold">Pending</div>
                  <div className="text-xs font-extrabold text-amber-600">$30,300</div>
                </div>
                <div>
                  <div className="text-[10px] text-slate-400 font-semibold">Rejected</div>
                  <div className="text-xs font-extrabold text-rose-600">$0</div>
                </div>
              </div>
            </div>

            {/* Withdrawal Requests (3 cols) */}
            <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
              <div className="flex items-center justify-between">
                <h2 className="text-base font-extrabold text-[#17103D]">Withdrawal Requests</h2>
                <button
                  onClick={() => setSubTab('withdrawals')}
                  className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
                >
                  View All →
                </button>
              </div>
              <div className="space-y-2.5">
                {withdrawals.map((w) => (
                  <div key={w.id} className="flex items-center justify-between gap-2 text-xs p-2 rounded-xl bg-slate-50/70">
                    <div className="min-w-0">
                      <div className="font-bold text-[#17103D] truncate">{w.host}</div>
                      <div className="text-[10px] text-slate-400">${w.amount.toFixed(2)} · {w.time}</div>
                    </div>
                    {w.status === 'Pending' ? (
                      <div className="flex items-center gap-1 shrink-0">
                        <button
                          onClick={() => handleWithdrawalAction(w.id, 'Approved')}
                          title="Approve"
                          className="px-2 py-1 rounded-lg bg-emerald-100 text-emerald-700 text-[10px] font-bold hover:bg-emerald-200 cursor-pointer"
                        >
                          ✓
                        </button>
                        <button
                          onClick={() => handleWithdrawalAction(w.id, 'Rejected')}
                          title="Reject"
                          className="px-2 py-1 rounded-lg bg-rose-100 text-rose-700 text-[10px] font-bold hover:bg-rose-200 cursor-pointer"
                        >
                          ✕
                        </button>
                      </div>
                    ) : (
                      <span
                        className={`px-2 py-0.5 rounded-full text-[10px] font-bold shrink-0 ${
                          w.status === 'Approved'
                            ? 'bg-emerald-50 text-emerald-700'
                            : 'bg-rose-50 text-rose-700'
                        }`}
                      >
                        {w.status}
                      </span>
                    )}
                  </div>
                ))}
              </div>
            </div>
          </div>

          {/* Row 3: Payment Gateway Status + Fraud Detection + Quick Actions */}
          <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
            {/* Payment Gateway Status (4 cols) */}
            <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
              <div className="flex items-center justify-between">
                <h2 className="text-base font-extrabold text-[#17103D]">Payment Gateway Status</h2>
                <button
                  onClick={() => setSubTab('gateways')}
                  className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
                >
                  View Details →
                </button>
              </div>
              <div className="grid grid-cols-2 sm:grid-cols-4 gap-2">
                {gateways.map((gw) => (
                  <div
                    key={gw.id}
                    className="p-2.5 rounded-xl border border-slate-200/80 bg-slate-50/70 text-center"
                  >
                    <div className="text-xl mb-1">{gw.emoji}</div>
                    <div className="text-[11px] font-extrabold text-[#17103D] truncate">{gw.name}</div>
                    <div
                      className={`text-[10px] font-bold mt-0.5 ${
                        gw.enabled ? 'text-emerald-600' : 'text-amber-600'
                      }`}
                    >
                      {gw.enabled ? '● Ready' : '⏸ Disabled'}
                    </div>
                  </div>
                ))}
              </div>
            </div>

            {/* Fraud Detection (4 cols) */}
            <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between">
              <div className="flex items-center justify-between mb-2">
                <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-1.5">
                  <ShieldCheck className="w-4 h-4 text-emerald-600" />
                  Fraud Detection
                </h2>
                <button
                  onClick={() => notify('Idempotency & duplicate purchase token checks: 0 anomalies.')}
                  className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
                >
                  View Details →
                </button>
              </div>
              <div className="flex items-center justify-between gap-3">
                <div className="flex items-center gap-3">
                  <div className="w-11 h-11 rounded-2xl bg-emerald-100 text-emerald-600 flex items-center justify-center shrink-0">
                    <CheckCircle2 className="w-6 h-6" />
                  </div>
                  <div>
                    <div className="text-sm font-extrabold text-[#17103D]">No Suspicious Activity</div>
                    <div className="text-[11px] text-slate-500">All transactions are backend-verified!</div>
                  </div>
                </div>
                <div className="w-24 h-14 shrink-0">
                  <ResponsiveContainer width="100%" height="100%">
                    <AreaChart data={FRAUD_SPARK}>
                      <Area type="monotone" dataKey="v" stroke="#10B981" strokeWidth={2} fill="#D1FAE5" />
                    </AreaChart>
                  </ResponsiveContainer>
                </div>
              </div>
            </div>

            {/* Quick Actions (4 cols) */}
            <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
              <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-1.5">
                <Zap className="w-4 h-4 text-[#7138F5]" />
                Quick Actions
              </h2>
              <div className="grid grid-cols-2 gap-2.5">
                <button
                  onClick={() => setShowAddPkg(true)}
                  className="flex items-center gap-2 p-3 rounded-xl bg-purple-50 text-[#7138F5] hover:bg-purple-100 text-xs font-bold cursor-pointer"
                >
                  <Plus className="w-4 h-4" /> Add Diamond Package
                </button>
                <button
                  onClick={() => setSubTab('withdrawals')}
                  className="flex items-center gap-2 p-3 rounded-xl bg-blue-50 text-blue-700 hover:bg-blue-100 text-xs font-bold cursor-pointer"
                >
                  <Wallet className="w-4 h-4" /> Manage Withdrawals
                </button>
                <button
                  onClick={handleExportCsv}
                  className="flex items-center gap-2 p-3 rounded-xl bg-pink-50 text-pink-700 hover:bg-pink-100 text-xs font-bold cursor-pointer"
                >
                  <Download className="w-4 h-4" /> Export Reports
                </button>
                <button
                  onClick={() => setSubTab('gateways')}
                  className="flex items-center gap-2 p-3 rounded-xl bg-sky-50 text-sky-700 hover:bg-sky-100 text-xs font-bold cursor-pointer"
                >
                  <Settings className="w-4 h-4" /> Configure Gateway
                </button>
              </div>
            </div>
          </div>
        </>
      )}

      {/* Add Diamond Package Modal */}
      {showAddPkg && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <form
            onSubmit={handleAddPackage}
            className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4"
          >
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">Add Diamond Package</h3>
              <button type="button" onClick={() => setShowAddPkg(false)} className="text-slate-400 hover:text-slate-700 cursor-pointer">
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Diamonds</label>
                <input
                  required
                  type="number"
                  min={10}
                  value={pkgForm.diamonds}
                  onChange={(e) => setPkgForm((f) => ({ ...f, diamonds: Number(e.target.value) }))}
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
                />
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Bonus Diamonds</label>
                <input
                  type="number"
                  min={0}
                  value={pkgForm.bonus}
                  onChange={(e) => setPkgForm((f) => ({ ...f, bonus: Number(e.target.value) }))}
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
                />
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">USD Price</label>
                <input
                  required
                  type="text"
                  value={pkgForm.priceUsd}
                  onChange={(e) => setPkgForm((f) => ({ ...f, priceUsd: e.target.value }))}
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
                />
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">BDT Price (৳)</label>
                <input
                  required
                  type="number"
                  min={10}
                  value={pkgForm.priceBdt}
                  onChange={(e) => setPkgForm((f) => ({ ...f, priceBdt: Number(e.target.value) }))}
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
                />
              </div>
            </div>
            <div className="flex items-center gap-2 p-2.5 rounded-xl bg-amber-50 text-[11px] text-amber-800">
              <AlertTriangle className="w-4 h-4 shrink-0" />
              <span>Packages must match your verified Google Play Console Product IDs.</span>
            </div>
            <div className="flex justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setShowAddPkg(false)}
                className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold text-slate-600 cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] cursor-pointer"
              >
                Save Package
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
}
