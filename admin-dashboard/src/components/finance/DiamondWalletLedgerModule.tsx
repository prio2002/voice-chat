import { useMemo, useState } from 'react';
import {
  ArrowLeftRight,
  Clock,
  Download,
  Edit3,
  Eye,
  Gem,
  Home,
  Lock,
  MinusCircle,
  PlusCircle,
  RotateCcw,
  Search,
  TrendingUp,
  Users,
  Wallet,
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

interface UserWalletRow {
  id: number;
  userId: string;
  name: string;
  initials: string;
  country: string;
  diamonds: number;
  status: 'Active' | 'Frozen';
}

interface LedgerEntry {
  id: number;
  txId: string;
  date: string;
  user: string;
  type: 'Purchase' | 'Gift' | 'Reward' | 'Credit' | 'Debit' | 'Transfer' | 'Refund';
  description: string;
  amount: number;
  balance: number;
}

const INITIAL_WALLETS: UserWalletRow[] = [
  { id: 1, userId: 'U12345', name: 'Riya Queen', initials: 'RQ', country: 'Bangladesh', diamonds: 12450, status: 'Active' },
  { id: 2, userId: 'U12346', name: 'Gaming_Boy', initials: 'GB', country: 'India', diamonds: 8750, status: 'Active' },
  { id: 3, userId: 'U12347', name: 'Sweet_Dream', initials: 'SD', country: 'Pakistan', diamonds: 15320, status: 'Active' },
  { id: 4, userId: 'U12348', name: 'Bangla_Boss', initials: 'BB', country: 'Bangladesh', diamonds: 6880, status: 'Active' },
  { id: 5, userId: 'U12349', name: 'Cute_Pakhi', initials: 'CP', country: 'Indonesia', diamonds: 10240, status: 'Active' },
];

const INITIAL_LEDGER: LedgerEntry[] = [
  { id: 1, txId: 'TXN-DMD-9821', date: 'Dec 30, 2026 08:24 AM', user: 'Riya Queen', type: 'Purchase', description: 'Diamond Pack (1,000) · Backend Verified', amount: 1000, balance: 12450 },
  { id: 2, txId: 'TXN-DMD-9820', date: 'Dec 30, 2026 07:15 AM', user: 'Gaming_Boy', type: 'Gift', description: 'Sent to Riya_Queen', amount: -500, balance: 8750 },
  { id: 3, txId: 'TXN-DMD-9819', date: 'Dec 30, 2026 06:32 AM', user: 'Sweet_Dream', type: 'Reward', description: 'Daily Login Bonus', amount: 100, balance: 15320 },
];

const RECENT_TX = [
  { id: 1, type: 'Purchase', emoji: '🛒', user: 'Riya_Queen', amount: '+1,000', positive: true, time: '2 min ago', status: 'Success' },
  { id: 2, type: 'Gift', emoji: '🎁', user: 'Gaming_Boy', amount: '500', positive: false, time: '5 min ago', status: 'Success' },
  { id: 3, type: 'Refund', emoji: '↩️', user: 'Sweet_Dream', amount: '+1,000', positive: true, time: '8 min ago', status: 'Success' },
  { id: 4, type: 'Transfer', emoji: '⇄', user: 'Bangla_Boss', amount: '300', positive: false, time: '12 min ago', status: 'Pending' },
  { id: 5, type: 'Purchase', emoji: '🛒', user: 'Cute_Pakhi', amount: '+2,000', positive: true, time: '15 min ago', status: 'Success' },
];

const WALLET_PIE = [
  { name: 'In Wallet', value: 50.0, display: '6,245,320 (50.0%)', color: '#2563EB' },
  { name: 'Spent', value: 39.9, display: '4,980,320 (39.9%)', color: '#8B5CF6' },
  { name: 'Bonus', value: 10.1, display: '1,254,910 (10.1%)', color: '#22C55E' },
];

const DIAMOND_TREND = [
  { date: 'Dec 1', total: 7.2, spent: 4.5 },
  { date: 'Dec 7', total: 9.8, spent: 6.4 },
  { date: 'Dec 14', total: 11.4, spent: 7.8 },
  { date: 'Dec 21', total: 12.2, spent: 8.9 },
  { date: 'Dec 30', total: 13.8, spent: 10.1 },
];

export function DiamondWalletLedgerModule() {
  const [wallets, setWallets] = useState<UserWalletRow[]>(INITIAL_WALLETS);
  const [ledger, setLedger] = useState<LedgerEntry[]>(INITIAL_LEDGER);
  const [search, setSearch] = useState('');
  const [countryFilter, setCountryFilter] = useState('All');
  const [toast, setToast] = useState<string | null>(null);

  // Adjustment Modal
  const [adjustModal, setAdjustModal] = useState<'Credit' | 'Debit' | 'Transfer' | 'Refund' | null>(null);
  const [adjustForm, setAdjustForm] = useState({ userId: 'U12345', amount: 500, reason: '' });

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 4000);
  };

  const filteredWallets = useMemo(() => {
    return wallets.filter((w) => {
      const q = search.trim().toLowerCase();
      if (q && !w.name.toLowerCase().includes(q) && !w.userId.toLowerCase().includes(q)) return false;
      if (countryFilter !== 'All' && w.country !== countryFilter) return false;
      return true;
    });
  }, [wallets, search, countryFilter]);

  const handleWalletAdjustment = (e: React.FormEvent) => {
    e.preventDefault();
    if (!adjustModal || !adjustForm.reason.trim()) return;
    const target = wallets.find((w) => w.userId === adjustForm.userId);
    if (!target) return;

    const isCredit = adjustModal === 'Credit' || adjustModal === 'Refund';
    const delta = isCredit ? Number(adjustForm.amount) : -Number(adjustForm.amount);
    if (target.diamonds + delta < 0) {
      notify('Rejected: Insufficient Diamond balance (negative balances are prohibited).');
      return;
    }

    const newBalance = target.diamonds + delta;
    const txId = `TXN-DMD-${Math.floor(1000 + Math.random() * 8999)}`;

    setWallets((prev) =>
      prev.map((w) => (w.userId === target.userId ? { ...w, diamonds: newBalance } : w))
    );
    setLedger((prev) => [
      {
        id: Date.now(),
        txId,
        date: 'Just now',
        user: target.name,
        type: adjustModal,
        description: `${adjustForm.reason.trim()} · Backend Verified`,
        amount: delta,
        balance: newBalance,
      },
      ...prev,
    ]);
    setAdjustModal(null);
    setAdjustForm({ userId: 'U12345', amount: 500, reason: '' });
    notify(`Recorded immutable ledger entry ${txId} (${delta > 0 ? '+' : ''}${delta} 💎) for ${target.name}.`);
  };

  const handleExportLedger = () => {
    const headers = ['Tx ID', 'Date', 'User', 'Type', 'Description', 'Amount', 'Balance'];
    const rows = ledger.map((l) => [l.txId, `"${l.date}"`, l.user, l.type, `"${l.description}"`, l.amount, l.balance]);
    const csv = [headers.join(','), ...rows.map((r) => r.join(','))].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'myvoice-diamond-ledger.csv';
    a.click();
    URL.revokeObjectURL(url);
    notify(`Exported ${ledger.length} immutable Diamond Ledger records to CSV.`);
  };

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#6D28D9] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <Gem className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Diamond Wallet &amp; Ledger
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Manage user diamonds, transactions and wallet activities.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">Diamond Wallet &amp; Ledger</span>
        </div>
      </div>

      {/* Immutable Ledger Security Banner */}
      <div className="flex items-center gap-2 px-4 py-2.5 rounded-xl bg-indigo-50/80 border border-indigo-200/80 text-xs text-[#17103D] font-semibold">
        <Lock className="w-4 h-4 text-[#7138F5] shrink-0" />
        <span>
          <strong>Immutable Ledger Enforced:</strong> Every Diamond credit/debit generates a unique <strong>Transaction ID</strong>, requires <strong>Backend Verification</strong>, and is isolated from Host Earnings.
        </span>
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
            <span className="text-xs font-semibold text-cyan-100">Total Diamonds</span>
            <Gem className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">12,480,550</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.5%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Active Wallets</span>
            <Users className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">2,845,720</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +8.3%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#8B5CF6] to-[#6D28D9] shadow-md shadow-purple-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-purple-100">Total Spent</span>
            <ArrowLeftRight className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">9,870,320</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +14.7%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">Total Revenue</span>
            <Wallet className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$482,750</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +16.8%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] shadow-md shadow-pink-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-pink-100">Pending Balance</span>
            <Clock className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">1,230,450</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +6.1%
          </div>
        </div>
      </div>

      {/* Row 1: Wallet Overview + Diamond Trend + Quick Actions */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Wallet Overview Donut (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D]">Wallet Overview</h2>
          <div className="grid grid-cols-2 items-center gap-2">
            <div className="h-40 relative">
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie data={WALLET_PIE} dataKey="value" innerRadius={42} outerRadius={64} paddingAngle={3}>
                    {WALLET_PIE.map((p) => (
                      <Cell key={p.name} fill={p.color} />
                    ))}
                  </Pie>
                  <Tooltip />
                </PieChart>
              </ResponsiveContainer>
              <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none text-center">
                <span className="text-sm font-black text-[#17103D]">12.48M</span>
                <span className="text-[10px] text-slate-400">Diamonds</span>
              </div>
            </div>
            <div className="space-y-2.5 text-xs">
              {WALLET_PIE.map((p) => (
                <div key={p.name}>
                  <div className="flex items-center gap-1.5 text-slate-600 font-semibold">
                    <span className="w-2.5 h-2.5 rounded-full" style={{ backgroundColor: p.color }} />
                    {p.name}
                  </div>
                  <div className="font-extrabold text-[#17103D] pl-4 text-[11px]">{p.display}</div>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* Diamond Trend (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D]">Diamond Trend</h2>
            <span className="text-xs font-bold text-slate-500">Last 30 Days</span>
          </div>
          <div className="flex items-center gap-3 text-[10px] font-bold text-slate-500">
            <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-[#2563EB]" /> Total Diamonds (M)</span>
            <span className="flex items-center gap-1"><span className="w-2 h-2 rounded-full bg-[#8B5CF6]" /> Spent Diamonds (M)</span>
          </div>
          <div className="h-40 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={DIAMOND_TREND} margin={{ top: 5, right: 8, left: -24, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
                <XAxis dataKey="date" tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <YAxis tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <Tooltip contentStyle={{ borderRadius: 10, fontSize: 11 }} />
                <Line type="monotone" dataKey="total" stroke="#2563EB" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="spent" stroke="#8B5CF6" strokeWidth={2.5} dot={{ r: 3 }} />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Quick Actions (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-1.5">
            <Zap className="w-4 h-4 text-[#7138F5]" />
            Quick Actions
          </h2>
          <div className="grid grid-cols-2 gap-2">
            <button onClick={() => setAdjustModal('Credit')} className="p-2.5 rounded-xl bg-blue-50 text-blue-700 hover:bg-blue-100 flex flex-col items-center gap-1 text-[11px] font-bold cursor-pointer">
              <Edit3 className="w-4 h-4" /> Adjust Wallet
            </button>
            <button onClick={() => setAdjustModal('Credit')} className="p-2.5 rounded-xl bg-emerald-50 text-emerald-700 hover:bg-emerald-100 flex flex-col items-center gap-1 text-[11px] font-bold cursor-pointer">
              <PlusCircle className="w-4 h-4" /> Add Diamonds
            </button>
            <button onClick={() => setAdjustModal('Debit')} className="p-2.5 rounded-xl bg-rose-50 text-rose-700 hover:bg-rose-100 flex flex-col items-center gap-1 text-[11px] font-bold cursor-pointer">
              <MinusCircle className="w-4 h-4" /> Deduct
            </button>
            <button onClick={() => setAdjustModal('Transfer')} className="p-2.5 rounded-xl bg-purple-50 text-[#7138F5] hover:bg-purple-100 flex flex-col items-center gap-1 text-[11px] font-bold cursor-pointer">
              <ArrowLeftRight className="w-4 h-4" /> Transfer
            </button>
            <button onClick={() => setAdjustModal('Refund')} className="p-2.5 rounded-xl bg-teal-50 text-teal-700 hover:bg-teal-100 flex flex-col items-center gap-1 text-[11px] font-bold cursor-pointer">
              <RotateCcw className="w-4 h-4" /> Refund
            </button>
            <button onClick={handleExportLedger} className="p-2.5 rounded-xl bg-indigo-50 text-indigo-700 hover:bg-indigo-100 flex flex-col items-center gap-1 text-[11px] font-bold cursor-pointer">
              <Download className="w-4 h-4" /> Export Ledger
            </button>
          </div>
        </div>
      </div>

      {/* Row 2: User Wallet List (6 cols) + Recent Transactions (6 cols) */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* User Wallet List */}
        <div className="xl:col-span-6 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3.5">
          <div className="flex items-center justify-between gap-2 flex-wrap">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Users className="w-4 h-4 text-[#7138F5]" />
              User Wallet List
            </h2>
            <select value={countryFilter} onChange={(e) => setCountryFilter(e.target.value)} className="px-2.5 py-1 rounded-lg border border-slate-200 text-xs font-semibold bg-white">
              <option value="All">All Countries</option>
              <option value="Bangladesh">Bangladesh</option>
              <option value="India">India</option>
              <option value="Pakistan">Pakistan</option>
              <option value="Indonesia">Indonesia</option>
            </select>
          </div>

          <div className="relative">
            <Search className="w-3.5 h-3.5 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
            <input
              type="text"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search user by ID or name..."
              className="w-full pl-8 pr-3 py-2 rounded-xl border border-slate-200 text-xs"
            />
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">User ID</th>
                  <th className="py-2">Name</th>
                  <th className="py-2">Diamonds</th>
                  <th className="py-2">Status</th>
                  <th className="py-2 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {filteredWallets.map((w) => (
                  <tr key={w.userId} className="hover:bg-slate-50/70">
                    <td className="py-2.5 font-mono text-slate-500">{w.userId}</td>
                    <td className="py-2.5 font-bold text-[#17103D]">{w.name}</td>
                    <td className="py-2.5 font-extrabold text-blue-600">💎 {w.diamonds.toLocaleString()}</td>
                    <td className="py-2.5">
                      <span className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${w.status === 'Active' ? 'bg-emerald-50 text-emerald-700' : 'bg-rose-50 text-rose-700'}`}>
                        {w.status}
                      </span>
                    </td>
                    <td className="py-2.5 text-right">
                      <div className="inline-flex items-center gap-1">
                        <button
                          onClick={() => {
                            setAdjustForm({ userId: w.userId, amount: 500, reason: '' });
                            setAdjustModal('Credit');
                          }}
                          title="Credit / Debit"
                          className="p-1 rounded-md text-blue-600 hover:bg-blue-50 cursor-pointer"
                        >
                          <Edit3 className="w-3.5 h-3.5" />
                        </button>
                        <button
                          onClick={() => notify(`Viewing wallet history for ${w.name} (${w.userId}).`)}
                          title="History"
                          className="p-1 rounded-md text-purple-600 hover:bg-purple-50 cursor-pointer"
                        >
                          <Eye className="w-3.5 h-3.5" />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Recent Transactions */}
        <div className="xl:col-span-6 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3.5">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <ArrowLeftRight className="w-4 h-4 text-[#7138F5]" />
            Recent Transactions
          </h2>
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">Type</th>
                  <th className="py-2">User</th>
                  <th className="py-2">Amount</th>
                  <th className="py-2">Time</th>
                  <th className="py-2 text-right">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {RECENT_TX.map((tx) => (
                  <tr key={tx.id}>
                    <td className="py-2.5 font-bold text-[#17103D]">{tx.emoji} {tx.type}</td>
                    <td className="py-2.5 font-semibold text-slate-700">{tx.user}</td>
                    <td className={`py-2.5 font-extrabold ${tx.positive ? 'text-emerald-600' : 'text-purple-600'}`}>
                      {tx.amount} 💎
                    </td>
                    <td className="py-2.5 text-slate-400">{tx.time}</td>
                    <td className="py-2.5 text-right">
                      <span className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${tx.status === 'Success' ? 'bg-emerald-50 text-emerald-700' : 'bg-amber-50 text-amber-700'}`}>
                        ● {tx.status}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      {/* Row 3: Immutable Diamond Ledger + Wallet Statistics + Diamond Growth Banner */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Diamond Ledger (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D]">Diamond Ledger (Immutable)</h2>
            <button onClick={handleExportLedger} className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer">
              Export CSV →
            </button>
          </div>
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">Tx ID</th>
                  <th className="py-2">Type</th>
                  <th className="py-2">Amount</th>
                  <th className="py-2 text-right">Balance</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {ledger.slice(0, 4).map((l) => (
                  <tr key={l.id}>
                    <td className="py-2 font-mono text-[11px] text-slate-500">{l.txId}</td>
                    <td className="py-2 font-bold text-[#17103D]">{l.type}</td>
                    <td className={`py-2 font-extrabold ${l.amount >= 0 ? 'text-emerald-600' : 'text-rose-600'}`}>
                      {l.amount >= 0 ? `+${l.amount.toLocaleString()}` : l.amount.toLocaleString()}
                    </td>
                    <td className="py-2 text-right font-bold text-[#17103D]">{l.balance.toLocaleString()}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Wallet Statistics (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D]">Wallet Statistics</h2>
          <div className="grid grid-cols-2 sm:grid-cols-4 xl:grid-cols-2 gap-2.5 text-center">
            <div className="p-3 rounded-xl bg-sky-50 border border-sky-100">
              <Gem className="w-4 h-4 mx-auto text-blue-600 mb-1" />
              <div className="text-sm font-black text-[#17103D]">12.48M</div>
              <div className="text-[10px] text-slate-500">Total Diamonds</div>
            </div>
            <div className="p-3 rounded-xl bg-emerald-50 border border-emerald-100">
              <Users className="w-4 h-4 mx-auto text-emerald-600 mb-1" />
              <div className="text-sm font-black text-[#17103D]">2.85M</div>
              <div className="text-[10px] text-slate-500">Active Wallets</div>
            </div>
            <div className="p-3 rounded-xl bg-purple-50 border border-purple-100">
              <ArrowLeftRight className="w-4 h-4 mx-auto text-[#7138F5] mb-1" />
              <div className="text-sm font-black text-[#17103D]">9.87M</div>
              <div className="text-[10px] text-slate-500">Total Spent</div>
            </div>
            <div className="p-3 rounded-xl bg-amber-50 border border-amber-100">
              <TrendingUp className="w-4 h-4 mx-auto text-amber-600 mb-1" />
              <div className="text-sm font-black text-[#17103D]">16.8%</div>
              <div className="text-[10px] text-slate-500">Growth Rate</div>
            </div>
          </div>
        </div>

        {/* Diamond Growth Banner (3 cols) */}
        <div className="xl:col-span-3 rounded-2xl p-5 text-white bg-gradient-to-br from-[#6D28D9] via-[#5B21B6] to-[#2563EB] flex flex-col justify-between">
          <div>
            <div className="text-base font-black">Diamond Growth</div>
            <p className="text-[11px] text-purple-100 mt-1">More Engagement. More Revenue.</p>
          </div>
          <button
            onClick={handleExportLedger}
            className="mt-3 w-full py-2 rounded-xl bg-amber-400 text-[#17103D] text-xs font-extrabold hover:brightness-105 cursor-pointer"
          >
            View Strategy →
          </button>
        </div>
      </div>

      {/* Audited Wallet Adjustment Modal */}
      {adjustModal && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <form onSubmit={handleWalletAdjustment} className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">
                Diamond {adjustModal} (Immutable Ledger)
              </h3>
              <button type="button" onClick={() => setAdjustModal(null)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <div className="space-y-3 text-xs">
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Select User Wallet</label>
                <select value={adjustForm.userId} onChange={(e) => setAdjustForm((f) => ({ ...f, userId: e.target.value }))} className="w-full px-3 py-2 rounded-xl border border-slate-200 bg-white font-semibold">
                  {wallets.map((w) => (
                    <option key={w.userId} value={w.userId}>
                      {w.name} ({w.userId}) — 💎 {w.diamonds.toLocaleString()}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Diamond Amount</label>
                <input required type="number" min={1} value={adjustForm.amount} onChange={(e) => setAdjustForm((f) => ({ ...f, amount: Number(e.target.value) }))} className="w-full px-3 py-2 rounded-xl border border-slate-200" />
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Audit Reason (Required)</label>
                <input required type="text" value={adjustForm.reason} onChange={(e) => setAdjustForm((f) => ({ ...f, reason: e.target.value }))} placeholder="e.g. Approved refund for ticket #ST-12485" className="w-full px-3 py-2 rounded-xl border border-slate-200" />
              </div>
            </div>
            <div className="flex justify-end gap-2">
              <button type="button" onClick={() => setAdjustModal(null)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Cancel</button>
              <button type="submit" className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer">
                Verify &amp; Record
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
}
