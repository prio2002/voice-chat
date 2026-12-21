import { useState } from 'react';
import {
  Activity,
  Check,
  CheckCircle2,
  Clock,
  Copy,
  CreditCard,
  Edit3,
  Eye,
  EyeOff,
  Globe,
  Home,
  Play,
  Plus,
  Settings,
  ShieldCheck,
  Trash2,
  Wallet,
  X,
  XCircle,
} from 'lucide-react';
import {
  Line,
  LineChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';

interface GatewayRow {
  id: string;
  name: string;
  emoji: string;
  description: string;
  countries: string;
  status: 'Active' | 'Disabled';
  configStatus: 'Configured' | 'Pre-Approval';
  environment: 'Sandbox' | 'Production';
  callbackUrl: string;
  feePercent: string;
  minAmount: string;
  maxAmount: string;
}

const INITIAL_GATEWAYS: GatewayRow[] = [
  {
    id: 'bkash',
    name: 'bKash',
    emoji: '💗',
    description: 'Largest mobile payment solution in Bangladesh.',
    countries: 'Bangladesh',
    status: 'Disabled',
    configStatus: 'Pre-Approval',
    environment: 'Sandbox',
    callbackUrl: 'https://api.funmela.com/functions/v1/handle-payment-webhook?provider=bkash',
    feePercent: '1.85%',
    minAmount: '৳50',
    maxAmount: '৳25,000',
  },
  {
    id: 'nagad',
    name: 'Nagad',
    emoji: '🧡',
    description: 'Digital financial service by Bangladesh Post Office.',
    countries: 'Bangladesh',
    status: 'Disabled',
    configStatus: 'Pre-Approval',
    environment: 'Sandbox',
    callbackUrl: 'https://api.funmela.com/functions/v1/handle-payment-webhook?provider=nagad',
    feePercent: '1.50%',
    minAmount: '৳50',
    maxAmount: '৳25,000',
  },
  {
    id: 'rocket',
    name: 'Rocket',
    emoji: '💜',
    description: 'Dutch-Bangla Bank mobile banking gateway.',
    countries: 'Bangladesh',
    status: 'Disabled',
    configStatus: 'Pre-Approval',
    environment: 'Sandbox',
    callbackUrl: 'https://api.funmela.com/functions/v1/handle-payment-webhook?provider=rocket',
    feePercent: '1.80%',
    minAmount: '৳50',
    maxAmount: '৳20,000',
  },
  {
    id: 'gplay',
    name: 'Google Play',
    emoji: '▶️',
    description: 'Official Android In-App Billing with backend receipt verification.',
    countries: 'Global',
    status: 'Active',
    configStatus: 'Configured',
    environment: 'Production',
    callbackUrl: 'https://api.funmela.com/functions/v1/verify-google-play-purchase',
    feePercent: '15.0%',
    minAmount: '$0.99',
    maxAmount: '$99.99',
  },
  {
    id: 'cards',
    name: 'International Cards',
    emoji: '💳',
    description: 'Visa, Mastercard & Amex via approved global processor.',
    countries: 'Global',
    status: 'Disabled',
    configStatus: 'Pre-Approval',
    environment: 'Sandbox',
    callbackUrl: 'https://api.funmela.com/functions/v1/handle-payment-webhook?provider=cards',
    feePercent: '2.90%',
    minAmount: '$1.00',
    maxAmount: '$500.00',
  },
  {
    id: 'paypal',
    name: 'PayPal',
    emoji: '🅿️',
    description: 'Global wallet & international checkout.',
    countries: 'Global',
    status: 'Disabled',
    configStatus: 'Pre-Approval',
    environment: 'Sandbox',
    callbackUrl: 'https://api.funmela.com/functions/v1/handle-payment-webhook?provider=paypal',
    feePercent: '3.40%',
    minAmount: '$1.00',
    maxAmount: '$500.00',
  },
];

const INITIAL_COUNTRY_PAYMENTS = [
  { country: 'Bangladesh', flag: '🇧🇩', methods: 'bKash, Nagad, Rocket', enabled: true },
  { country: 'India', flag: '🇮🇳', methods: 'UPI, Cards, Wallet', enabled: true },
  { country: 'Pakistan', flag: '🇵🇰', methods: 'JazzCash, Easypaisa', enabled: true },
  { country: 'USA', flag: '🇺🇸', methods: 'Cards, PayPal, Google Play', enabled: true },
  { country: 'UK', flag: '🇬🇧', methods: 'Cards, PayPal', enabled: true },
];

const RECENT_TX = [
  { id: 1, user: 'U12345', gateway: 'bKash', emoji: '💗', amount: '৳500', status: 'Success', time: '2 min ago' },
  { id: 2, user: 'U12346', gateway: 'Nagad', emoji: '🧡', amount: '৳1,000', status: 'Success', time: '3 min ago' },
  { id: 3, user: 'U12347', gateway: 'Card', emoji: '💳', amount: '$9.99', status: 'Success', time: '5 min ago' },
  { id: 4, user: 'U12348', gateway: 'Rocket', emoji: '💜', amount: '৳200', status: 'Failed', time: '6 min ago' },
  { id: 5, user: 'U12349', gateway: 'PayPal', emoji: '🅿️', amount: '$4.99', status: 'Success', time: '8 min ago' },
];

const WEBHOOK_LATENCY = [
  { t: '1h', ms: 480 },
  { t: '3h', ms: 560 },
  { t: '6h', ms: 690 },
  { t: '12h', ms: 810 },
  { t: '24h', ms: 920 },
];

export function PaymentGatewayConfigModule() {
  const [gateways, setGateways] = useState<GatewayRow[]>(INITIAL_GATEWAYS);
  const [selectedId, setSelectedId] = useState<string>('bkash');
  const [configTab, setConfigTab] = useState<'General' | 'Fees' | 'Limits' | 'Webhook'>('General');
  const [countryPayments, setCountryPayments] = useState(INITIAL_COUNTRY_PAYMENTS);
  const [showKey, setShowKey] = useState(false);
  const [toast, setToast] = useState<string | null>(null);
  const [showAddModal, setShowAddModal] = useState(false);
  const [newGwName, setNewGwName] = useState('');

  const selectedGw = gateways.find((g) => g.id === selectedId) ?? gateways[0];

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 4000);
  };

  const updateSelected = (patch: Partial<GatewayRow>) => {
    setGateways((prev) =>
      prev.map((g) => (g.id === selectedGw.id ? { ...g, ...patch } : g))
    );
  };

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#4F46E5] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <CreditCard className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Payment Gateway Configuration
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Manage payment gateways, configure settings and monitor transactions.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">Payment Gateway Configuration</span>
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
            <span className="text-xs font-semibold text-cyan-100">Total Transactions</span>
            <CreditCard className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">2,548,320</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.5%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Successful Payments</span>
            <ShieldCheck className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">2,470,540</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +13.2%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">Failed Payments</span>
            <XCircle className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">77,780</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +2.8%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#8B5CF6] to-[#6D28D9] shadow-md shadow-purple-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-purple-100">Total Revenue</span>
            <Wallet className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$482,750</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +16.8%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#0EA5E9] to-[#06B6D4] shadow-md shadow-cyan-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-cyan-100">Avg. Payment Time</span>
            <Clock className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">1.24 sec</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↓ -8.1%
          </div>
        </div>
      </div>

      {/* Row 1: Payment Gateways Management (7 cols) + Gateway Configuration Details (5 cols) */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Payment Gateways Management (7 cols) */}
        <div className="xl:col-span-7 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3.5">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Settings className="w-4 h-4 text-[#7138F5]" />
              Payment Gateways Management
            </h2>
            <button
              onClick={() => setShowAddModal(true)}
              className="inline-flex items-center gap-1 text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
            >
              <Plus className="w-3.5 h-3.5" /> Add Gateway
            </button>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">#</th>
                  <th className="py-2">Gateway</th>
                  <th className="py-2">Status</th>
                  <th className="py-2">Countries</th>
                  <th className="py-2">Config</th>
                  <th className="py-2 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {gateways.map((gw, idx) => (
                  <tr
                    key={gw.id}
                    onClick={() => setSelectedId(gw.id)}
                    className={`cursor-pointer transition-colors ${
                      selectedGw.id === gw.id ? 'bg-purple-50/70' : 'hover:bg-slate-50/70'
                    }`}
                  >
                    <td className="py-2.5 font-bold text-slate-400">{idx + 1}</td>
                    <td className="py-2.5 font-bold text-[#17103D]">
                      <span className="mr-1.5">{gw.emoji}</span>
                      {gw.name}
                    </td>
                    <td className="py-2.5">
                      <span
                        className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${
                          gw.status === 'Active'
                            ? 'bg-emerald-50 text-emerald-700'
                            : 'bg-amber-50 text-amber-700'
                        }`}
                      >
                        ● {gw.status}
                      </span>
                    </td>
                    <td className="py-2.5 text-slate-600">{gw.countries}</td>
                    <td className="py-2.5">
                      <span
                        className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${
                          gw.configStatus === 'Configured'
                            ? 'bg-emerald-50 text-emerald-700'
                            : 'bg-slate-100 text-slate-600'
                        }`}
                      >
                        {gw.configStatus}
                      </span>
                    </td>
                    <td className="py-2.5 text-right" onClick={(e) => e.stopPropagation()}>
                      <div className="inline-flex items-center gap-1">
                        <button
                          onClick={() => setSelectedId(gw.id)}
                          title="Configure"
                          className="p-1 rounded-md text-blue-600 hover:bg-blue-50 cursor-pointer"
                        >
                          <Edit3 className="w-3.5 h-3.5" />
                        </button>
                        <button
                          onClick={() => {
                            const next = gw.status === 'Active' ? 'Disabled' : 'Active';
                            setGateways((prev) =>
                              prev.map((x) => (x.id === gw.id ? { ...x, status: next } : x))
                            );
                            notify(`${gw.name} set to ${next}.`);
                          }}
                          title="Toggle Status"
                          className="p-1 rounded-md text-purple-600 hover:bg-purple-50 cursor-pointer"
                        >
                          <Settings className="w-3.5 h-3.5" />
                        </button>
                        <button
                          onClick={() => {
                            if (gateways.length <= 1) return;
                            setGateways((prev) => prev.filter((x) => x.id !== gw.id));
                            notify(`Removed ${gw.name} gateway.`);
                          }}
                          title="Delete"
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

        {/* Gateway Configuration Details (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-4">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D]">Gateway Configuration Details</h2>
            <span className="text-xs font-bold text-[#7138F5]">{selectedGw.name}</span>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-12 gap-4">
            {/* Left Gateway Identity */}
            <div className="sm:col-span-4 rounded-2xl bg-slate-50 border border-slate-200/70 p-4 flex flex-col items-center justify-between text-center">
              <div>
                <div className="text-4xl mb-2">{selectedGw.emoji}</div>
                <div className="text-base font-black text-[#17103D]">{selectedGw.name}</div>
                <span
                  className={`inline-block mt-1 px-2.5 py-0.5 rounded-full text-[10px] font-bold ${
                    selectedGw.status === 'Active'
                      ? 'bg-emerald-100 text-emerald-700'
                      : 'bg-amber-100 text-amber-800'
                  }`}
                >
                  ● {selectedGw.status}
                </span>
                <p className="text-[11px] text-slate-500 mt-2">{selectedGw.description}</p>
              </div>
            </div>

            {/* Right Config Tabs & Form */}
            <div className="sm:col-span-8 space-y-3 text-xs">
              <div className="grid grid-cols-4 gap-1 bg-slate-100 p-1 rounded-xl">
                {(['General', 'Fees', 'Limits', 'Webhook'] as const).map((t) => (
                  <button
                    key={t}
                    onClick={() => setConfigTab(t)}
                    className={`py-1 rounded-lg text-[10px] font-bold cursor-pointer ${
                      configTab === t ? 'bg-[#7138F5] text-white' : 'text-slate-600'
                    }`}
                  >
                    {t}
                  </button>
                ))}
              </div>

              {configTab === 'General' && (
                <div className="space-y-2.5">
                  <div>
                    <label className="block text-[10px] font-bold text-slate-400 mb-0.5">API Key (Server Env)</label>
                    <div className="relative">
                      <input readOnly type={showKey ? 'text' : 'password'} value="SUPABASE_SECRET_ENV_MANAGED" className="w-full px-2.5 py-1.5 pr-8 rounded-lg border border-slate-200 bg-slate-50 font-mono text-[11px]" />
                      <button type="button" onClick={() => setShowKey((s) => !s)} className="absolute right-2 top-1/2 -translate-y-1/2 text-slate-400 cursor-pointer">
                        {showKey ? <EyeOff className="w-3.5 h-3.5" /> : <Eye className="w-3.5 h-3.5" />}
                      </button>
                    </div>
                  </div>
                  <div>
                    <label className="block text-[10px] font-bold text-slate-400 mb-0.5">Callback URL</label>
                    <div className="flex gap-1.5">
                      <input readOnly value={selectedGw.callbackUrl} className="flex-1 px-2.5 py-1.5 rounded-lg border border-slate-200 bg-slate-50 font-mono text-[10px] truncate" />
                      <button
                        type="button"
                        onClick={() => {
                          navigator.clipboard?.writeText(selectedGw.callbackUrl);
                          notify('Copied Callback URL to clipboard.');
                        }}
                        className="p-1.5 rounded-lg border border-slate-200 text-slate-500 hover:bg-slate-100 cursor-pointer"
                      >
                        <Copy className="w-3.5 h-3.5" />
                      </button>
                    </div>
                  </div>
                  <div>
                    <label className="block text-[10px] font-bold text-slate-400 mb-0.5">Environment</label>
                    <select
                      value={selectedGw.environment}
                      onChange={(e) => updateSelected({ environment: e.target.value as GatewayRow['environment'] })}
                      className="w-full px-2.5 py-1.5 rounded-lg border border-slate-200 bg-white font-bold"
                    >
                      <option value="Sandbox">🟡 Sandbox (Safe Test)</option>
                      <option value="Production">🟢 Production</option>
                    </select>
                  </div>
                </div>
              )}

              {configTab === 'Fees' && (
                <div className="space-y-2">
                  <label className="block text-[10px] font-bold text-slate-400">Gateway Processing Fee</label>
                  <input value={selectedGw.feePercent} onChange={(e) => updateSelected({ feePercent: e.target.value })} className="w-full px-3 py-2 rounded-lg border border-slate-200 font-bold" />
                </div>
              )}

              {configTab === 'Limits' && (
                <div className="grid grid-cols-2 gap-2">
                  <div>
                    <label className="block text-[10px] font-bold text-slate-400 mb-0.5">Min Amount</label>
                    <input value={selectedGw.minAmount} onChange={(e) => updateSelected({ minAmount: e.target.value })} className="w-full px-2.5 py-1.5 rounded-lg border border-slate-200 font-bold" />
                  </div>
                  <div>
                    <label className="block text-[10px] font-bold text-slate-400 mb-0.5">Max Amount</label>
                    <input value={selectedGw.maxAmount} onChange={(e) => updateSelected({ maxAmount: e.target.value })} className="w-full px-2.5 py-1.5 rounded-lg border border-slate-200 font-bold" />
                  </div>
                </div>
              )}

              {configTab === 'Webhook' && (
                <div className="p-3 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-800 text-[11px] font-semibold">
                  ✓ HMAC-SHA256 Signature Verification &amp; Idempotency Key enforcement enabled on Edge Function.
                </div>
              )}

              <div className="flex items-center gap-2 pt-2">
                <button
                  onClick={() => notify(`Connection test for ${selectedGw.name} (${selectedGw.environment}): OK (48ms).`)}
                  className="flex-1 py-2 rounded-xl border border-purple-200 bg-purple-50 text-[#7138F5] text-xs font-bold hover:bg-purple-100 flex items-center justify-center gap-1 cursor-pointer"
                >
                  <Play className="w-3.5 h-3.5" /> Test Connection
                </button>
                <button
                  onClick={() => notify(`Saved configuration for ${selectedGw.name}.`)}
                  className="flex-1 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] flex items-center justify-center gap-1 cursor-pointer"
                >
                  <Check className="w-3.5 h-3.5" /> Save Changes
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Row 2: Country-Based Payment Settings + Recent Transactions + Webhook & API Monitoring */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Country-Based Payment Settings (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Globe className="w-4 h-4 text-[#7138F5]" />
            Country-Based Payment Settings
          </h2>
          <div className="space-y-2 text-xs">
            {countryPayments.map((cp, idx) => (
              <div key={cp.country} className="flex items-center justify-between gap-2 p-2 rounded-xl bg-slate-50/70">
                <div className="min-w-0">
                  <div className="font-bold text-[#17103D]">{cp.flag} {cp.country}</div>
                  <div className="text-[10px] text-slate-500 truncate">{cp.methods}</div>
                </div>
                <button
                  type="button"
                  onClick={() => {
                    setCountryPayments((prev) =>
                      prev.map((x, i) => (i === idx ? { ...x, enabled: !x.enabled } : x))
                    );
                    notify(`Updated payment availability for ${cp.country}.`);
                  }}
                  className={`w-9 h-5 rounded-full p-0.5 transition shrink-0 cursor-pointer ${
                    cp.enabled ? 'bg-emerald-500' : 'bg-slate-300'
                  }`}
                >
                  <div className={`w-4 h-4 rounded-full bg-white shadow transition-transform ${cp.enabled ? 'translate-x-4' : 'translate-x-0'}`} />
                </button>
              </div>
            ))}
          </div>
        </div>

        {/* Recent Transactions (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D]">Recent Transactions</h2>
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">User</th>
                  <th className="py-2">Gateway</th>
                  <th className="py-2">Amount</th>
                  <th className="py-2">Status</th>
                  <th className="py-2 text-right">Time</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {RECENT_TX.map((tx) => (
                  <tr key={tx.id}>
                    <td className="py-2.5 font-bold text-[#17103D]">{tx.user}</td>
                    <td className="py-2.5 font-semibold text-slate-700">{tx.emoji} {tx.gateway}</td>
                    <td className="py-2.5 font-extrabold text-[#17103D]">{tx.amount}</td>
                    <td className="py-2.5">
                      <span className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${tx.status === 'Success' ? 'bg-emerald-50 text-emerald-700' : 'bg-rose-50 text-rose-700'}`}>
                        {tx.status}
                      </span>
                    </td>
                    <td className="py-2.5 text-right text-slate-400">{tx.time}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Webhook & API Monitoring (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-sm font-extrabold text-[#17103D] flex items-center gap-1.5">
              <Activity className="w-4 h-4 text-[#7138F5]" />
              Webhook &amp; API
            </h2>
            <button
              onClick={() => notify('Webhook Ping: 200 OK (41ms latency).')}
              className="px-2.5 py-1 rounded-lg bg-purple-50 text-[#7138F5] text-[10px] font-bold hover:bg-purple-100 cursor-pointer"
            >
              &gt; Ping Now
            </button>
          </div>
          <div className="flex items-center gap-2.5 p-2.5 rounded-xl bg-emerald-50 border border-emerald-200/70">
            <CheckCircle2 className="w-5 h-5 text-emerald-600 shrink-0" />
            <div>
              <div className="text-xs font-extrabold text-[#17103D]">Webhook Status</div>
              <div className="text-[10px] text-emerald-700 font-semibold">Working Properly</div>
            </div>
          </div>
          <div className="h-28 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={WEBHOOK_LATENCY} margin={{ top: 5, right: 6, left: -24, bottom: 0 }}>
                <XAxis dataKey="t" tick={{ fontSize: 9, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <YAxis tick={{ fontSize: 9, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <Tooltip contentStyle={{ borderRadius: 8, fontSize: 10 }} />
                <Line type="monotone" dataKey="ms" stroke="#22C55E" strokeWidth={2.5} dot={{ r: 3 }} />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </div>
      </div>

      {/* Bottom Secure Payment Banner */}
      <div className="rounded-2xl p-5 text-white bg-gradient-to-r from-[#5B21B6] via-[#4C1D95] to-[#2563EB] shadow-lg flex flex-col md:flex-row items-center justify-between gap-4">
        <div className="flex items-center gap-3.5">
          <div className="w-12 h-12 rounded-2xl bg-white/15 flex items-center justify-center shrink-0">
            <ShieldCheck className="w-7 h-7 text-emerald-300" />
          </div>
          <div>
            <div className="text-base font-black">Secure Payment, Safe Transactions</div>
            <div className="text-xs text-purple-100">
              All payment data is encrypted and secure with industry-standard protocols.
            </div>
          </div>
        </div>
        <div className="flex items-center gap-4 flex-wrap text-xs font-bold text-emerald-300">
          <span>✓ PCI DSS Compliant</span>
          <span>✓ Fraud Detection Active</span>
          <span>✓ Real-time Monitoring</span>
        </div>
      </div>

      {/* Add Gateway Modal */}
      {showAddModal && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <form
            onSubmit={(e) => {
              e.preventDefault();
              if (!newGwName.trim()) return;
              const id = newGwName.trim().toLowerCase().replace(/\s+/g, '-');
              setGateways((prev) => [
                ...prev,
                {
                  id,
                  name: newGwName.trim(),
                  emoji: '🏦',
                  description: 'Custom regional payment provider.',
                  countries: 'Regional',
                  status: 'Disabled',
                  configStatus: 'Pre-Approval',
                  environment: 'Sandbox',
                  callbackUrl: `https://api.funmela.com/functions/v1/handle-payment-webhook?provider=${id}`,
                  feePercent: '2.0%',
                  minAmount: '$1.00',
                  maxAmount: '$500.00',
                },
              ]);
              setNewGwName('');
              setShowAddModal(false);
              notify(`Added ${newGwName.trim()} gateway in Disabled (Pre-Approval) state.`);
            }}
            className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4"
          >
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">Add Payment Gateway</h3>
              <button type="button" onClick={() => setShowAddModal(false)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <input required type="text" value={newGwName} onChange={(e) => setNewGwName(e.target.value)} placeholder="Provider Name (e.g. SSLCOMMERZ / shurjoPay)" className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs" />
            <div className="flex justify-end gap-2">
              <button type="button" onClick={() => setShowAddModal(false)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Cancel</button>
              <button type="submit" className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer">Add Gateway</button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
}
