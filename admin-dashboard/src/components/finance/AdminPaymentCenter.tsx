import { useState } from 'react';
import {
  AlertTriangle,
  CheckCircle2,
  Coins,
  CreditCard,
  Diamond,
  FileText,
  Lock,
  Plus,
  ShieldAlert,
  Wallet,
  XCircle,
} from 'lucide-react';

interface DiamondPkg {
  id: string;
  sku: string;
  title: string;
  diamonds: number;
  bonus: number;
  priceBdt: number;
  active: boolean;
}

interface ProviderRow {
  code: string;
  name: string;
  type: string;
  country: string;
  currencies: string;
  enabled: boolean;
  status: 'Disabled (Pending Approval)' | 'Sandbox';
}

interface WithdrawalRow {
  id: string;
  host: string;
  method: string;
  amountBdt: number;
  kyc: 'Verified' | 'Pending';
  status: 'Pending' | 'Approved' | 'Rejected';
  dualApproval: boolean;
}

const INITIAL_PACKAGES: DiamondPkg[] = [
  { id: '1', sku: 'myvoice_diamonds_100', title: '100 Diamonds', diamonds: 100, bonus: 0, priceBdt: 120, active: true },
  { id: '2', sku: 'myvoice_diamonds_550', title: '550 Diamonds', diamonds: 500, bonus: 50, priceBdt: 600, active: true },
  { id: '3', sku: 'myvoice_diamonds_1200', title: '1,200 Diamonds', diamonds: 1050, bonus: 150, priceBdt: 1200, active: true },
  { id: '4', sku: 'myvoice_diamonds_6500', title: '6,500 Diamonds', diamonds: 5500, bonus: 1000, priceBdt: 6000, active: true },
  { id: '5', sku: 'myvoice_diamonds_13500', title: '13,500 Diamonds', diamonds: 11000, bonus: 2500, priceBdt: 12000, active: true },
];

const PROVIDERS: ProviderRow[] = [
  { code: 'google_play', name: 'Google Play Billing', type: 'Android In-App Billing', country: 'Global / BD', currencies: 'BDT, USD, INR, SAR', enabled: false, status: 'Disabled (Pending Approval)' },
  { code: 'sslcommerz', name: 'SSLCOMMERZ', type: 'Local Payment Gateway', country: 'Bangladesh', currencies: 'BDT', enabled: false, status: 'Disabled (Pending Approval)' },
  { code: 'shurjopay', name: 'shurjoPay', type: 'Local Payment Gateway', country: 'Bangladesh', currencies: 'BDT', enabled: false, status: 'Disabled (Pending Approval)' },
  { code: 'bkash_payout', name: 'bKash Business Payout', type: 'Host Payout API', country: 'Bangladesh', currencies: 'BDT', enabled: false, status: 'Disabled (Pending Approval)' },
  { code: 'nagad_payout', name: 'Nagad Business Payout', type: 'Host Payout API', country: 'Bangladesh', currencies: 'BDT', enabled: false, status: 'Disabled (Pending Approval)' },
];

const INITIAL_WITHDRAWALS: WithdrawalRow[] = [
  { id: 'WD-9041', host: 'Riya_Queen', method: 'Bank Transfer (BRAC)', amountBdt: 12500, kyc: 'Verified', status: 'Pending', dualApproval: false },
  { id: 'WD-9042', host: 'Sweet_Dream', method: 'bKash Business (Pending)', amountBdt: 65000, kyc: 'Verified', status: 'Pending', dualApproval: true },
  { id: 'WD-9043', host: 'Bangla_Boss', method: 'Nagad Business (Pending)', amountBdt: 4200, kyc: 'Pending', status: 'Pending', dualApproval: false },
];

const DEMO_TRANSACTIONS = [
  { id: 'TXN-8801', userId: '#U10001', username: 'Riya_Queen', gateway: 'Google Play (Sandbox)', amountBdt: 600, diamonds: 550, status: 'Successful', date: '2026-12-21 06:10' },
  { id: 'TXN-8802', userId: '#U10003', username: 'Sweet_Dream', gateway: 'Google Play (Sandbox)', amountBdt: 1200, diamonds: 1200, status: 'Pending', date: '2026-12-21 06:14' },
  { id: 'TXN-8803', userId: '#U10002', username: 'Gaming_Boy', gateway: 'SSLCOMMERZ (Disabled)', amountBdt: 120, diamonds: 100, status: 'Failed', date: '2026-12-21 05:52' },
  { id: 'TXN-8804', userId: '#U10004', username: 'Bangla_Boss', gateway: 'Google Play (Sandbox)', amountBdt: 600, diamonds: 550, status: 'Refunded', date: '2026-12-20 22:40' },
];

export function AdminPaymentCenter() {
  const [tab, setTab] = useState<'transactions' | 'gateways' | 'packages' | 'withdrawals' | 'audit'>('transactions');
  const [txStatusFilter, setTxStatusFilter] = useState<'All' | 'Successful' | 'Pending' | 'Failed' | 'Refunded'>('All');
  const [txSearch, setTxSearch] = useState('');
  const [packages, setPackages] = useState<DiamondPkg[]>(INITIAL_PACKAGES);
  const [withdrawals, setWithdrawals] = useState<WithdrawalRow[]>(INITIAL_WITHDRAWALS);
  const [auditLogs, setAuditLogs] = useState<string[]>([
    'System initialized 5 BDT Diamond packages (Phase A migration 008).',
    'All payment providers set to DISABLED pending Bangladesh merchant approval.',
  ]);

  const exportTransactionsCsv = () => {
    const header = 'TransactionID,UserID,Username,Gateway,Amount_BDT,Diamonds,Status,Date';
    const rows = DEMO_TRANSACTIONS.map(
      (t) => `${t.id},${t.userId},${t.username},"${t.gateway}",${t.amountBdt},${t.diamonds},${t.status},${t.date}`
    );
    const blob = new Blob([[header, ...rows].join('\n')], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'myvoice-payment-transactions.csv';
    a.click();
    URL.revokeObjectURL(url);
    setAuditLogs((prev) => ['Super Admin exported payment transactions CSV report.', ...prev]);
  };

  const filteredTransactions = DEMO_TRANSACTIONS.filter((t) => {
    if (txStatusFilter !== 'All' && t.status !== txStatusFilter) return false;
    const q = txSearch.trim().toLowerCase();
    if (q && !t.id.toLowerCase().includes(q) && !t.userId.toLowerCase().includes(q) && !t.username.toLowerCase().includes(q)) {
      return false;
    }
    return true;
  });

  const togglePackage = (id: string) => {
    setPackages((prev) =>
      prev.map((p) => (p.id === id ? { ...p, active: !p.active } : p))
    );
    setAuditLogs((prev) => [`Super Admin toggled Diamond package #${id} status.`, ...prev]);
  };

  const updateWithdrawal = (id: string, nextStatus: 'Approved' | 'Rejected') => {
    setWithdrawals((prev) =>
      prev.map((w) => (w.id === id ? { ...w, status: nextStatus } : w))
    );
    setAuditLogs((prev) => [
      `Super Admin marked withdrawal ${id} as ${nextStatus} (Demo Audit Record).`,
      ...prev,
    ]);
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
        <div>
          <h1 className="text-2xl font-extrabold text-[#17103D]">
            Admin Payment Center
          </h1>
          <p className="text-sm text-slate-500">
            Separate Diamond Wallet &amp; Host Earnings Ledgers • BDT Primary Currency
          </p>
        </div>
        <span className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full bg-amber-50 border border-amber-200 text-amber-800 text-xs font-extrabold self-start">
          <Lock className="w-3.5 h-3.5" />
          All Live Gateways Disabled (Sandbox / Pre-Approval)
        </span>
      </div>

      {/* 10 Payment Center KPI Cards */}
      <div className="grid grid-cols-2 md:grid-cols-5 gap-3">
        {[
          { label: 'Total Diamond Sales', value: '৳ 0 (Sandbox)', icon: <Diamond className="w-4 h-4 text-[#7138F5]" /> },
          { label: 'Total Recharge Revenue', value: '৳ 0', icon: <CreditCard className="w-4 h-4 text-[#2563EB]" /> },
          { label: 'Diamonds Sold', value: '0 💎', icon: <Coins className="w-4 h-4 text-amber-500" /> },
          { label: 'Pending Host Earnings', value: '৳ 18,450', icon: <Wallet className="w-4 h-4 text-amber-600" /> },
          { label: 'Pending Withdrawals', value: `${withdrawals.filter((w) => w.status === 'Pending').length} reqs`, icon: <AlertTriangle className="w-4 h-4 text-red-500" /> },
        ].map((card) => (
          <div key={card.label} className="bg-white rounded-2xl p-4 border border-slate-200/70 shadow-xs">
            <div className="flex items-center justify-between mb-1">
              <span className="text-[11px] font-bold text-slate-500">{card.label}</span>
              {card.icon}
            </div>
            <div className="text-base font-extrabold text-[#17103D]">{card.value}</div>
          </div>
        ))}
      </div>

      {/* Sub-module Tabs */}
      <div className="flex flex-wrap gap-2">
        {(
          [
            ['transactions', 'All Transactions'],
            ['gateways', 'Payment Gateways'],
            ['packages', 'Diamond Packages'],
            ['withdrawals', 'Host Withdrawals'],
            ['audit', 'Financial Audit Logs'],
          ] as const
        ).map(([k, label]) => (
          <button
            key={k}
            type="button"
            onClick={() => setTab(k)}
            className={`px-4 py-2 rounded-xl text-xs font-extrabold transition cursor-pointer ${
              tab === k
                ? 'bg-[#7138F5] text-white shadow-sm'
                : 'bg-white text-slate-600 border border-slate-200 hover:bg-slate-50'
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      {/* Transactions Tab */}
      {tab === 'transactions' && (
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs space-y-4 overflow-x-auto">
          <div className="flex flex-wrap items-center justify-between gap-2.5">
            <div className="flex flex-wrap gap-1.5">
              {(['All', 'Successful', 'Pending', 'Failed', 'Refunded'] as const).map((st) => (
                <button
                  key={st}
                  type="button"
                  onClick={() => setTxStatusFilter(st)}
                  className={`px-3 py-1 rounded-lg text-xs font-bold cursor-pointer ${
                    txStatusFilter === st
                      ? 'bg-[#17103D] text-white'
                      : 'bg-[#F4F6FC] text-slate-600'
                  }`}
                >
                  {st}
                </button>
              ))}
            </div>
            <div className="flex items-center gap-2">
              <input
                value={txSearch}
                onChange={(e) => setTxSearch(e.target.value)}
                placeholder="Search TXN ID or User..."
                className="px-3 py-1.5 rounded-xl border border-slate-200 text-xs font-semibold"
              />
              <button
                type="button"
                onClick={exportTransactionsCsv}
                className="px-3 py-1.5 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer"
              >
                Export CSV
              </button>
            </div>
          </div>
          <table className="w-full text-left border-collapse min-w-[680px] text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-slate-400 uppercase text-[11px]">
                <th className="py-2">TXN ID</th>
                <th className="py-2">User</th>
                <th className="py-2">Gateway</th>
                <th className="py-2">Amount</th>
                <th className="py-2">Diamonds</th>
                <th className="py-2">Status</th>
                <th className="py-2 text-right">Date</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {filteredTransactions.map((t) => (
                <tr key={t.id}>
                  <td className="py-3 font-mono font-bold text-[#7138F5]">{t.id}</td>
                  <td className="py-3 font-bold text-[#17103D]">{t.username} ({t.userId})</td>
                  <td className="py-3 text-slate-600">{t.gateway}</td>
                  <td className="py-3 font-extrabold">৳ {t.amountBdt}</td>
                  <td className="py-3 font-bold">{t.diamonds} 💎</td>
                  <td className="py-3">
                    <span className={`px-2 py-0.5 rounded-full font-bold text-[10px] ${
                      t.status === 'Successful' ? 'bg-emerald-50 text-[#10B981]'
                        : t.status === 'Pending' ? 'bg-amber-50 text-amber-700'
                          : 'bg-red-50 text-[#EF4444]'
                    }`}>
                      {t.status}
                    </span>
                  </td>
                  <td className="py-3 text-right text-slate-400">{t.date}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* Tab Content */}
      {tab === 'gateways' && (
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
          <div className="mb-4 rounded-xl bg-blue-50 border border-blue-200 p-3.5 text-xs text-blue-900 flex items-start gap-2">
            <ShieldAlert className="w-4 h-4 text-[#2563EB] shrink-0 mt-0.5" />
            <span>
              <strong>Compliance Notice:</strong> Payment providers stay disabled until written merchant approval is received. Never use personal Send Money accounts as automated payout infrastructure.
            </span>
          </div>
          <table className="w-full text-left border-collapse min-w-[640px] text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-slate-400 uppercase text-[11px]">
                <th className="py-2.5">Provider</th>
                <th className="py-2.5">Type</th>
                <th className="py-2.5">Country / Currency</th>
                <th className="py-2.5 text-right">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {PROVIDERS.map((p) => (
                <tr key={p.code}>
                  <td className="py-3 font-extrabold text-[#17103D]">{p.name}</td>
                  <td className="py-3 text-slate-600">{p.type}</td>
                  <td className="py-3 text-slate-600">{p.country} ({p.currencies})</td>
                  <td className="py-3 text-right">
                    <span className="px-2.5 py-1 rounded-full bg-slate-100 text-slate-600 font-bold text-[11px]">
                      {p.status}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {tab === 'packages' && (
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
          <div className="flex items-center justify-between mb-4">
            <h2 className="text-sm font-extrabold text-[#17103D]">BDT Diamond Packages</h2>
            <button
              type="button"
              onClick={() => {
                const nextId = String(packages.length + 1);
                setPackages((prev) => [
                  ...prev,
                  {
                    id: nextId,
                    sku: `myvoice_diamonds_custom_${nextId}`,
                    title: '2,500 Diamonds',
                    diamonds: 2200,
                    bonus: 300,
                    priceBdt: 2400,
                    active: true,
                  },
                ]);
                setAuditLogs((prev) => ['Super Admin created new 2,500 Diamonds package.', ...prev]);
              }}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer"
            >
              <Plus className="w-3.5 h-3.5" /> Add Package
            </button>
          </div>
          <table className="w-full text-left border-collapse min-w-[600px] text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-slate-400 uppercase text-[11px]">
                <th className="py-2">SKU</th>
                <th className="py-2">Package</th>
                <th className="py-2">Bonus</th>
                <th className="py-2">Price (BDT)</th>
                <th className="py-2 text-right">Active</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {packages.map((pkg) => (
                <tr key={pkg.id}>
                  <td className="py-3 font-mono text-slate-500">{pkg.sku}</td>
                  <td className="py-3 font-bold text-[#17103D]">{pkg.title}</td>
                  <td className="py-3 font-bold text-[#10B981]">+{pkg.bonus} 💎</td>
                  <td className="py-3 font-extrabold text-[#17103D]">৳ {pkg.priceBdt.toLocaleString()}</td>
                  <td className="py-3 text-right">
                    <button
                      type="button"
                      onClick={() => togglePackage(pkg.id)}
                      className={`px-3 py-1 rounded-full text-[11px] font-bold cursor-pointer ${
                        pkg.active ? 'bg-emerald-50 text-[#10B981]' : 'bg-slate-100 text-slate-500'
                      }`}
                    >
                      {pkg.active ? 'Active' : 'Inactive'}
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {tab === 'withdrawals' && (
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
          <table className="w-full text-left border-collapse min-w-[640px] text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-slate-400 uppercase text-[11px]">
                <th className="py-2">ID</th>
                <th className="py-2">Host</th>
                <th className="py-2">Method</th>
                <th className="py-2">Amount</th>
                <th className="py-2">KYC</th>
                <th className="py-2 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {withdrawals.map((w) => (
                <tr key={w.id}>
                  <td className="py-3 font-mono font-bold text-slate-600">{w.id}</td>
                  <td className="py-3 font-bold text-[#17103D]">
                    {w.host}
                    {w.dualApproval && (
                      <span className="ml-1.5 px-1.5 py-0.5 rounded bg-amber-100 text-amber-800 text-[10px]">
                        2-Person Review
                      </span>
                    )}
                  </td>
                  <td className="py-3 text-slate-600">{w.method}</td>
                  <td className="py-3 font-extrabold text-[#17103D]">৳ {w.amountBdt.toLocaleString()}</td>
                  <td className="py-3">
                    <span className={`font-bold ${w.kyc === 'Verified' ? 'text-[#10B981]' : 'text-amber-600'}`}>
                      {w.kyc}
                    </span>
                  </td>
                  <td className="py-3 text-right">
                    {w.status === 'Pending' ? (
                      <div className="inline-flex gap-1.5">
                        <button
                          type="button"
                          onClick={() => updateWithdrawal(w.id, 'Approved')}
                          className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-emerald-50 text-[#10B981] font-bold hover:bg-emerald-100 cursor-pointer"
                        >
                          <CheckCircle2 className="w-3.5 h-3.5" /> Approve
                        </button>
                        <button
                          type="button"
                          onClick={() => updateWithdrawal(w.id, 'Rejected')}
                          className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-red-50 text-[#EF4444] font-bold hover:bg-red-100 cursor-pointer"
                        >
                          <XCircle className="w-3.5 h-3.5" /> Reject
                        </button>
                      </div>
                    ) : (
                      <span className="font-bold text-slate-500">{w.status}</span>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {tab === 'audit' && (
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs space-y-2.5">
          <div className="flex items-center gap-2 text-sm font-extrabold text-[#17103D]">
            <FileText className="w-4 h-4 text-[#7138F5]" />
            Immutable Financial Audit Trail
          </div>
          {auditLogs.map((log, i) => (
            <div key={i} className="text-xs p-3 rounded-xl bg-[#F4F6FC] text-slate-700 font-medium">
              {log}
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
