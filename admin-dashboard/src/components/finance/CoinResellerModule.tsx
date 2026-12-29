import { useEffect, useState, type FormEvent } from 'react';
import {
  AlertCircle,
  ArrowRightLeft,
  CheckCircle2,
  Coins,
  Download,
  History,
  Plus,
  Search,
  Send,
  ShieldCheck,
  Store,
  UserPlus,
  X,
} from 'lucide-react';
import {
  createCoinReseller,
  listCoinResellers,
  listResellerTransactions,
  sellCoinsFromResellerToUser,
  toggleResellerStatus,
  topupResellerCoins,
  type CoinReseller,
  type ResellerCoinTransaction,
  type ResellerTier,
} from '../../services/coinResellerService';

const TIER_DISCOUNT_MAP: Record<ResellerTier, number> = {
  Bronze: 5,
  Silver: 8,
  Gold: 10,
  'Diamond Agency': 12,
};

const QUICK_COIN_PRESETS = [500, 1000, 5000, 10000, 50000, 100000];

export function CoinResellerModule() {
  const [activeTab, setActiveTab] = useState<'resellers' | 'sell' | 'ledger'>('resellers');
  const [resellers, setResellers] = useState<CoinReseller[]>([]);
  const [txs, setTxs] = useState<ResellerCoinTransaction[]>([]);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState<'all' | 'active' | 'suspended'>('all');
  const [toast, setToast] = useState<{ type: 'success' | 'error'; text: string } | null>(null);

  // Add Reseller Modal
  const [showAddModal, setShowAddModal] = useState(false);
  const [newName, setNewName] = useState('');
  const [newPhone, setNewPhone] = useState('');
  const [newEmail, setNewEmail] = useState('');
  const [newCountry, setNewCountry] = useState('Bangladesh');
  const [newTier, setNewTier] = useState<ResellerTier>('Silver');
  const [newDiscount, setNewDiscount] = useState('8');
  const [newKyc, setNewKyc] = useState(true);

  // Admin Top-up Modal (Admin -> Reseller)
  const [topupTarget, setTopupTarget] = useState<CoinReseller | null>(null);
  const [topupCoins, setTopupCoins] = useState('100000');
  const [topupCash, setTopupCash] = useState('9200');
  const [topupCurrency, setTopupCurrency] = useState('BDT');
  const [topupNote, setTopupNote] = useState('');

  // Reseller Sell-to-User Form (Reseller -> App User)
  const [sellResellerId, setSellResellerId] = useState('');
  const [sellUserId, setSellUserId] = useState('');
  const [sellUsername, setSellUsername] = useState('');
  const [sellAmount, setSellAmount] = useState('5000');
  const [sellNote, setSellNote] = useState('');

  const [busy, setBusy] = useState(false);

  useEffect(() => {
    Promise.all([listCoinResellers(), listResellerTransactions()]).then(
      ([resList, txList]) => {
        setResellers(resList);
        setTxs(txList);
        if (resList.length > 0) setSellResellerId(resList[0].id);
      }
    );
  }, []);

  const notify = (text: string, type: 'success' | 'error' = 'success') => {
    setToast({ type, text });
    window.setTimeout(() => setToast(null), 4000);
  };

  // Auto-calculate discounted wholesale BDT price (base rate: 1000 coins = 100 BDT)
  const recalculateWholesaleCash = (coinsVal: string, discountPct: number) => {
    const coins = Math.max(0, Number(coinsVal) || 0);
    const grossBdt = (coins / 1000) * 100;
    const netBdt = Math.round(grossBdt * (1 - discountPct / 100));
    setTopupCash(String(netBdt));
  };

  const openTopupModal = (r: CoinReseller) => {
    setTopupTarget(r);
    setTopupCoins('100000');
    setTopupCurrency('BDT');
    setTopupNote('');
    recalculateWholesaleCash('100000', r.discountPercent);
  };

  const handleAddReseller = async (e: FormEvent) => {
    e.preventDefault();
    if (!newName.trim() || !newPhone.trim()) return;
    setBusy(true);
    try {
      const created = await createCoinReseller({
        name: newName.trim(),
        phone: newPhone.trim(),
        email: newEmail.trim(),
        country: newCountry,
        tier: newTier,
        discountPercent: Math.min(50, Math.max(0, Number(newDiscount) || 0)),
        kycVerified: newKyc,
      });
      setResellers((prev) => [created, ...prev]);
      if (!sellResellerId) setSellResellerId(created.id);
      setShowAddModal(false);
      setNewName('');
      setNewPhone('');
      setNewEmail('');
      notify(`New Coin Reseller "${created.name}" (${created.resellerCode}) added!`);
    } finally {
      setBusy(false);
    }
  };

  const handleAdminTopup = async (e: FormEvent) => {
    e.preventDefault();
    if (!topupTarget) return;
    const amount = Math.max(0, Number(topupCoins) || 0);
    if (amount <= 0) return;
    setBusy(true);
    try {
      const { reseller, tx } = await topupResellerCoins({
        resellerId: topupTarget.id,
        coinAmount: amount,
        cashAmount: Math.max(0, Number(topupCash) || 0),
        currency: topupCurrency,
        note: topupNote.trim(),
      });
      setResellers((prev) => prev.map((r) => (r.id === reseller.id ? reseller : r)));
      setTxs((prev) => [tx, ...prev]);
      setTopupTarget(null);
      notify(
        `Credited ${amount.toLocaleString()} coins to ${reseller.name} (New Stock: ${reseller.coinBalance.toLocaleString()})`
      );
    } catch (err) {
      notify(err instanceof Error ? err.message : 'Top-up failed', 'error');
    } finally {
      setBusy(false);
    }
  };

  const handleSellToUser = async (e: FormEvent) => {
    e.preventDefault();
    if (!sellResellerId || !sellUserId.trim()) return;
    const amount = Math.max(0, Number(sellAmount) || 0);
    if (amount <= 0) return;
    setBusy(true);
    try {
      const { reseller, tx } = await sellCoinsFromResellerToUser({
        resellerId: sellResellerId,
        targetUserId: sellUserId.trim(),
        targetUsername: sellUsername.trim() || sellUserId.trim(),
        coinAmount: amount,
        note: sellNote.trim(),
      });
      setResellers((prev) => prev.map((r) => (r.id === reseller.id ? reseller : r)));
      setTxs((prev) => [tx, ...prev]);
      setSellUserId('');
      setSellUsername('');
      setSellNote('');
      notify(
        `Sent ${amount.toLocaleString()} coins to ${tx.targetUsername} from ${reseller.name}!`
      );
    } catch (err) {
      notify(err instanceof Error ? err.message : 'Coin transfer failed', 'error');
    } finally {
      setBusy(false);
    }
  };

  const handleToggleStatus = async (r: CoinReseller) => {
    const next = r.status === 'active' ? 'suspended' : 'active';
    await toggleResellerStatus(r.id, next);
    setResellers((prev) =>
      prev.map((x) => (x.id === r.id ? { ...x, status: next } : x))
    );
    notify(`${r.name} is now ${next.toUpperCase()}`);
  };

  const exportLedgerCsv = () => {
    const header =
      'TX Ref,Date,Type,Reseller Code,Reseller Name,Coins,Cash,Currency,Target User,Balance Before,Balance After,Note\n';
    const rows = txs
      .map((t) =>
        [
          t.txRef,
          t.createdAt,
          t.txType,
          t.resellerCode,
          `"${t.resellerName}"`,
          t.coinAmount,
          t.cashAmount,
          t.currency,
          t.targetUsername ?? '-',
          t.balanceBefore,
          t.balanceAfter,
          `"${t.note.replace(/"/g, '""')}"`,
        ].join(',')
      )
      .join('\n');
    const blob = new Blob([header + rows], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `funmela-coin-reseller-ledger-${new Date().toISOString().slice(0, 10)}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  };

  const filteredResellers = resellers.filter((r) => {
    if (statusFilter !== 'all' && r.status !== statusFilter) return false;
    if (search.trim()) {
      const q = search.toLowerCase();
      return (
        r.name.toLowerCase().includes(q) ||
        r.resellerCode.toLowerCase().includes(q) ||
        r.phone.toLowerCase().includes(q) ||
        r.country.toLowerCase().includes(q)
      );
    }
    return true;
  });

  const totalStock = resellers.reduce((acc, r) => acc + r.coinBalance, 0);
  const totalSold = resellers.reduce((acc, r) => acc + r.totalSold, 0);
  const totalWholesaleCash = txs
    .filter((t) => t.txType === 'admin_topup')
    .reduce((acc, t) => acc + t.cashAmount, 0);

  const selectedSellReseller = resellers.find((r) => r.id === sellResellerId);

  return (
    <div className="space-y-6">
      {/* Header Banner */}
      <div className="rounded-3xl bg-gradient-to-r from-[#17103D] via-[#4C1D95] to-[#0284C7] p-6 text-white shadow-lg flex flex-col lg:flex-row lg:items-center lg:justify-between gap-4">
        <div>
          <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-white/15 text-xs font-bold mb-2">
            <Store className="w-3.5 h-3.5 text-amber-300" />
            <span>Official Coin Reseller Network • Immutable Ledger</span>
          </div>
          <h1 className="text-2xl font-extrabold tracking-tight">
            Coin Reseller & Official Seller Management
          </h1>
          <p className="text-sm text-purple-100/85 mt-1">
            Add official coin resellers, sell wholesale coins to them with tier discounts, and let them transfer coins to Fun Star users.
          </p>
        </div>
        <div className="flex flex-wrap items-center gap-2.5 shrink-0">
          <button
            type="button"
            onClick={() => setActiveTab('sell')}
            className="inline-flex items-center gap-2 px-4 py-2.5 rounded-2xl bg-white/15 hover:bg-white/25 text-white font-bold text-xs cursor-pointer transition"
          >
            <Send className="w-4 h-4" />
            Sell Coins to User
          </button>
          <button
            type="button"
            onClick={() => setShowAddModal(true)}
            className="inline-flex items-center gap-2 px-5 py-2.5 rounded-2xl bg-gradient-to-r from-amber-400 to-orange-500 text-[#1F1206] font-extrabold text-xs shadow-lg hover:brightness-105 cursor-pointer transition"
          >
            <UserPlus className="w-4 h-4" />
            Add Coin Reseller
          </button>
        </div>
      </div>

      {toast && (
        <div
          className={`rounded-2xl px-4 py-3 text-sm font-semibold flex items-center gap-2 border ${
            toast.type === 'success'
              ? 'bg-emerald-50 border-emerald-200 text-emerald-800'
              : 'bg-red-50 border-red-200 text-red-700'
          }`}
        >
          {toast.type === 'success' ? (
            <CheckCircle2 className="w-4 h-4 text-emerald-600 shrink-0" />
          ) : (
            <AlertCircle className="w-4 h-4 text-red-600 shrink-0" />
          )}
          <span>{toast.text}</span>
        </div>
      )}

      {/* KPI Row */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <div className="bg-white rounded-2xl p-4 border border-slate-100 shadow-xs">
          <div className="text-xs font-bold text-slate-500 uppercase">Total Resellers</div>
          <div className="text-2xl font-extrabold text-[#17103D] mt-1">{resellers.length}</div>
          <div className="text-[11px] text-emerald-600 font-semibold mt-0.5">
            {resellers.filter((r) => r.status === 'active').length} Active Sellers
          </div>
        </div>
        <div className="bg-white rounded-2xl p-4 border border-slate-100 shadow-xs">
          <div className="text-xs font-bold text-slate-500 uppercase">Reseller Coin Stock</div>
          <div className="text-2xl font-extrabold text-[#7138F5] mt-1">
            🪙 {totalStock.toLocaleString()}
          </div>
          <div className="text-[11px] text-slate-500 font-semibold mt-0.5">
            Available to sell to users
          </div>
        </div>
        <div className="bg-white rounded-2xl p-4 border border-slate-100 shadow-xs">
          <div className="text-xs font-bold text-slate-500 uppercase">Total Sold to Users</div>
          <div className="text-2xl font-extrabold text-emerald-600 mt-1">
            💎 {totalSold.toLocaleString()}
          </div>
          <div className="text-[11px] text-slate-500 font-semibold mt-0.5">
            Across all resellers
          </div>
        </div>
        <div className="bg-white rounded-2xl p-4 border border-slate-100 shadow-xs">
          <div className="text-xs font-bold text-slate-500 uppercase">Wholesale Revenue</div>
          <div className="text-2xl font-extrabold text-[#0284C7] mt-1">
            ৳ {totalWholesaleCash.toLocaleString()}
          </div>
          <div className="text-[11px] text-slate-500 font-semibold mt-0.5">
            Verified admin top-ups
          </div>
        </div>
      </div>

      {/* Sub-Tabs */}
      <div className="flex flex-wrap items-center gap-2 bg-white p-2 rounded-2xl border border-slate-100 shadow-xs">
        {[
          { id: 'resellers', label: 'All Coin Resellers (সব রিসেলার)', icon: Store },
          { id: 'sell', label: 'Sell Coins to User (ইউজার সেল)', icon: ArrowRightLeft },
          { id: 'ledger', label: 'Reseller Coin Ledger (হিসাব লগ)', icon: History },
        ].map((t) => {
          const Icon = t.icon;
          const active = activeTab === t.id;
          return (
            <button
              key={t.id}
              type="button"
              onClick={() => setActiveTab(t.id as typeof activeTab)}
              className={`px-4 py-2.5 rounded-xl text-xs font-extrabold inline-flex items-center gap-2 cursor-pointer transition ${
                active
                  ? 'bg-[#7138F5] text-white shadow-sm'
                  : 'text-slate-600 hover:bg-slate-100'
              }`}
            >
              <Icon className="w-4 h-4" />
              {t.label}
            </button>
          );
        })}
      </div>

      {/* TAB 1: All Coin Resellers */}
      {activeTab === 'resellers' && (
        <div className="space-y-4">
          <div className="bg-white rounded-2xl p-4 border border-slate-100 shadow-xs flex flex-col sm:flex-row gap-3 items-stretch sm:items-center justify-between">
            <div className="relative flex-1 max-w-md">
              <Search className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                type="text"
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="Search by reseller name, ID (RSL-1001), phone..."
                className="w-full pl-10 pr-4 py-2 rounded-xl border border-slate-200 text-sm focus:outline-none focus:ring-2 focus:ring-[#7138F5]"
              />
            </div>
            <div className="flex items-center gap-2">
              {(['all', 'active', 'suspended'] as const).map((st) => (
                <button
                  key={st}
                  type="button"
                  onClick={() => setStatusFilter(st)}
                  className={`px-3.5 py-2 rounded-xl text-xs font-bold capitalize cursor-pointer transition ${
                    statusFilter === st
                      ? 'bg-[#7138F5] text-white'
                      : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
                  }`}
                >
                  {st}
                </button>
              ))}
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
            {filteredResellers.map((r) => (
              <div
                key={r.id}
                className="bg-white rounded-2xl border border-slate-100 shadow-xs p-5 flex flex-col justify-between gap-4 hover:shadow-md transition"
              >
                <div className="flex items-start justify-between gap-3">
                  <div>
                    <div className="flex items-center gap-2">
                      <span className="px-2 py-0.5 rounded-lg bg-purple-100 text-[#7138F5] text-[11px] font-extrabold">
                        {r.resellerCode}
                      </span>
                      <span className="px-2 py-0.5 rounded-lg bg-amber-100 text-amber-800 text-[11px] font-extrabold">
                        {r.tier} ({r.discountPercent}% OFF)
                      </span>
                    </div>
                    <h3 className="font-extrabold text-[#17103D] text-base mt-2 flex items-center gap-1.5">
                      {r.name}
                      {r.kycVerified && (
                        <ShieldCheck className="w-4 h-4 text-emerald-500 shrink-0" />
                      )}
                    </h3>
                    <p className="text-xs text-slate-500 mt-0.5">
                      {r.phone} • {r.country}
                    </p>
                  </div>
                  <span
                    className={`px-2.5 py-1 rounded-full text-[10px] font-extrabold uppercase ${
                      r.status === 'active'
                        ? 'bg-emerald-100 text-emerald-700'
                        : 'bg-red-100 text-red-700'
                    }`}
                  >
                    {r.status}
                  </span>
                </div>

                {/* Stock & Stats */}
                <div className="rounded-2xl bg-gradient-to-br from-[#F4F6FC] to-purple-50/60 p-3.5 grid grid-cols-3 gap-2 text-center border border-purple-100/70">
                  <div>
                    <div className="text-[10px] font-bold text-slate-500 uppercase">Stock</div>
                    <div className="text-sm font-extrabold text-[#7138F5] mt-0.5">
                      {r.coinBalance.toLocaleString()}
                    </div>
                  </div>
                  <div>
                    <div className="text-[10px] font-bold text-slate-500 uppercase">Bought</div>
                    <div className="text-sm font-extrabold text-[#17103D] mt-0.5">
                      {r.totalPurchased.toLocaleString()}
                    </div>
                  </div>
                  <div>
                    <div className="text-[10px] font-bold text-slate-500 uppercase">Sold</div>
                    <div className="text-sm font-extrabold text-emerald-600 mt-0.5">
                      {r.totalSold.toLocaleString()}
                    </div>
                  </div>
                </div>

                {/* Actions */}
                <div className="flex items-center gap-2">
                  <button
                    type="button"
                    onClick={() => openTopupModal(r)}
                    className="flex-1 py-2 rounded-xl bg-gradient-to-r from-[#7138F5] to-[#2563EB] text-white text-xs font-extrabold cursor-pointer hover:brightness-105 transition inline-flex items-center justify-center gap-1"
                  >
                    <Plus className="w-3.5 h-3.5" />
                    Top-up Coins
                  </button>
                  <button
                    type="button"
                    onClick={() => {
                      setSellResellerId(r.id);
                      setActiveTab('sell');
                    }}
                    className="flex-1 py-2 rounded-xl bg-emerald-50 text-emerald-700 hover:bg-emerald-100 text-xs font-extrabold cursor-pointer transition inline-flex items-center justify-center gap-1"
                  >
                    <Send className="w-3.5 h-3.5" />
                    Sell to User
                  </button>
                  <button
                    type="button"
                    onClick={() => handleToggleStatus(r)}
                    className="px-3 py-2 rounded-xl bg-slate-100 text-slate-700 hover:bg-slate-200 text-xs font-bold cursor-pointer"
                  >
                    {r.status === 'active' ? 'Suspend' : 'Activate'}
                  </button>
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      {/* TAB 2: Reseller -> User Coin Sale / Transfer Desk */}
      {activeTab === 'sell' && (
        <div className="max-w-2xl bg-white rounded-3xl p-6 border border-slate-100 shadow-xs space-y-5">
          <div>
            <h2 className="text-lg font-extrabold text-[#17103D] flex items-center gap-2">
              <Coins className="w-5 h-5 text-[#7138F5]" />
              Sell Coins from Reseller Stock to App User
            </h2>
            <p className="text-xs text-slate-500 mt-1">
              Coins are deducted atomically from the selected reseller&apos;s balance and logged in the immutable ledger.
            </p>
          </div>

          <form onSubmit={handleSellToUser} className="space-y-4">
            <div>
              <label className="block text-xs font-bold text-slate-600 mb-1">
                Select Coin Reseller *
              </label>
              <select
                value={sellResellerId}
                onChange={(e) => setSellResellerId(e.target.value)}
                className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm bg-white focus:outline-none focus:ring-2 focus:ring-[#7138F5]"
              >
                {resellers.map((r) => (
                  <option key={r.id} value={r.id} disabled={r.status !== 'active'}>
                    {r.resellerCode} — {r.name} (Stock: {r.coinBalance.toLocaleString()} coins)
                    {r.status !== 'active' ? ' [SUSPENDED]' : ''}
                  </option>
                ))}
              </select>
              {selectedSellReseller && (
                <div className="mt-2 inline-flex items-center gap-2 px-3 py-1 rounded-xl bg-purple-50 text-[#7138F5] text-xs font-extrabold">
                  Available Stock: 🪙 {selectedSellReseller.coinBalance.toLocaleString()} Coins
                </div>
              )}
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div>
                <label className="block text-xs font-bold text-slate-600 mb-1">
                  Target User ID / Email *
                </label>
                <input
                  type="text"
                  required
                  value={sellUserId}
                  onChange={(e) => setSellUserId(e.target.value)}
                  placeholder="e.g. FM-1001 or user1@myvoice.app"
                  className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm focus:outline-none focus:ring-2 focus:ring-[#7138F5]"
                />
              </div>
              <div>
                <label className="block text-xs font-bold text-slate-600 mb-1">
                  Recipient Display Name (Optional)
                </label>
                <input
                  type="text"
                  value={sellUsername}
                  onChange={(e) => setSellUsername(e.target.value)}
                  placeholder="e.g. Riya_Queen"
                  className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm focus:outline-none focus:ring-2 focus:ring-[#7138F5]"
                />
              </div>
            </div>

            <div>
              <label className="block text-xs font-bold text-slate-600 mb-1">
                Coins to Send *
              </label>
              <input
                type="number"
                min={1}
                required
                value={sellAmount}
                onChange={(e) => setSellAmount(e.target.value)}
                className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm font-bold focus:outline-none focus:ring-2 focus:ring-[#7138F5]"
              />
              <div className="flex flex-wrap gap-1.5 mt-2">
                {QUICK_COIN_PRESETS.map((amt) => (
                  <button
                    key={amt}
                    type="button"
                    onClick={() => setSellAmount(String(amt))}
                    className={`px-2.5 py-1 rounded-lg text-[11px] font-bold cursor-pointer transition ${
                      Number(sellAmount) === amt
                        ? 'bg-[#7138F5] text-white'
                        : 'bg-slate-100 text-slate-600 hover:bg-purple-50 hover:text-[#7138F5]'
                    }`}
                  >
                    🪙 {amt.toLocaleString()}
                  </button>
                ))}
              </div>
            </div>

            <div>
              <label className="block text-xs font-bold text-slate-600 mb-1">
                Sale Note / Payment Reference
              </label>
              <input
                type="text"
                value={sellNote}
                onChange={(e) => setSellNote(e.target.value)}
                placeholder="e.g. bKash TrxID 9XK82L — paid 500 BDT"
                className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm focus:outline-none focus:ring-2 focus:ring-[#7138F5]"
              />
            </div>

            <button
              type="submit"
              disabled={busy}
              className="w-full py-3 rounded-2xl bg-gradient-to-r from-emerald-500 to-teal-600 text-white font-extrabold text-sm shadow-md hover:brightness-105 cursor-pointer disabled:opacity-60"
            >
              {busy
                ? 'Processing Transfer...'
                : `Send 🪙 ${(Number(sellAmount) || 0).toLocaleString()} Coins to User`}
            </button>
          </form>
        </div>
      )}

      {/* TAB 3: Immutable Coin Ledger */}
      {activeTab === 'ledger' && (
        <div className="bg-white rounded-2xl border border-slate-100 shadow-xs overflow-hidden">
          <div className="p-4 border-b border-slate-100 flex items-center justify-between gap-3">
            <div>
              <h2 className="text-sm font-extrabold text-[#17103D]">
                Reseller Coin Transactions (Immutable Audit Log)
              </h2>
              <p className="text-xs text-slate-500">
                Every admin wholesale top-up and reseller-to-user coin sale is permanently logged.
              </p>
            </div>
            <button
              type="button"
              onClick={exportLedgerCsv}
              className="px-3.5 py-2 rounded-xl bg-slate-100 hover:bg-slate-200 text-slate-700 text-xs font-bold inline-flex items-center gap-1.5 cursor-pointer"
            >
              <Download className="w-3.5 h-3.5" />
              Export CSV
            </button>
          </div>
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs">
              <thead className="bg-slate-50 text-slate-500 uppercase text-[10px]">
                <tr>
                  <th className="px-4 py-3">TX Ref & Time</th>
                  <th className="px-4 py-3">Type</th>
                  <th className="px-4 py-3">Reseller</th>
                  <th className="px-4 py-3">Target User</th>
                  <th className="px-4 py-3 text-right">Coins</th>
                  <th className="px-4 py-3 text-right">Cash</th>
                  <th className="px-4 py-3 text-right">Balance (Before → After)</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {txs.map((t) => (
                  <tr key={t.id} className="hover:bg-slate-50/70">
                    <td className="px-4 py-3">
                      <div className="font-extrabold text-[#17103D]">{t.txRef}</div>
                      <div className="text-[11px] text-slate-400">{t.createdAt}</div>
                    </td>
                    <td className="px-4 py-3">
                      <span
                        className={`px-2 py-0.5 rounded-full text-[10px] font-extrabold ${
                          t.txType === 'admin_topup'
                            ? 'bg-purple-100 text-[#7138F5]'
                            : 'bg-emerald-100 text-emerald-700'
                        }`}
                      >
                        {t.txType === 'admin_topup' ? 'ADMIN TOP-UP' : 'USER SALE'}
                      </span>
                    </td>
                    <td className="px-4 py-3">
                      <div className="font-bold text-[#17103D]">{t.resellerName}</div>
                      <div className="text-[11px] text-slate-400">{t.resellerCode}</div>
                    </td>
                    <td className="px-4 py-3 font-semibold text-slate-700">
                      {t.targetUsername || '—'}
                    </td>
                    <td
                      className={`px-4 py-3 text-right font-extrabold ${
                        t.txType === 'admin_topup' ? 'text-[#7138F5]' : 'text-emerald-600'
                      }`}
                    >
                      {t.txType === 'admin_topup' ? '+' : '-'}
                      {t.coinAmount.toLocaleString()}
                    </td>
                    <td className="px-4 py-3 text-right font-bold text-slate-700">
                      {t.cashAmount > 0 ? `${t.cashAmount.toLocaleString()} ${t.currency}` : '—'}
                    </td>
                    <td className="px-4 py-3 text-right text-slate-600 font-semibold">
                      {t.balanceBefore.toLocaleString()} →{' '}
                      <span className="text-[#17103D] font-extrabold">
                        {t.balanceAfter.toLocaleString()}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}

      {/* MODAL 1: Add New Coin Reseller */}
      {showAddModal && (
        <div className="fixed inset-0 z-50 bg-black/60 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-3xl w-full max-w-lg shadow-2xl p-6">
            <div className="flex items-center justify-between mb-4">
              <div>
                <h2 className="text-lg font-extrabold text-[#17103D]">
                  Add New Coin Reseller (নতুন কয়েন রিসেলার)
                </h2>
                <p className="text-xs text-slate-500">
                  Authorized resellers buy wholesale coins from Admin and sell to users.
                </p>
              </div>
              <button
                type="button"
                onClick={() => setShowAddModal(false)}
                className="p-1.5 rounded-xl bg-slate-100 text-slate-500 cursor-pointer"
              >
                <X className="w-5 h-5" />
              </button>
            </div>
            <form onSubmit={handleAddReseller} className="space-y-3.5">
              <div>
                <label className="block text-xs font-bold text-slate-600 mb-1">
                  Reseller / Agency Name *
                </label>
                <input
                  type="text"
                  required
                  value={newName}
                  onChange={(e) => setNewName(e.target.value)}
                  placeholder="e.g. Dhaka Official Coin House"
                  className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm"
                />
              </div>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-bold text-slate-600 mb-1">
                    Phone / WhatsApp *
                  </label>
                  <input
                    type="text"
                    required
                    value={newPhone}
                    onChange={(e) => setNewPhone(e.target.value)}
                    placeholder="+880 17XX-XXXXXX"
                    className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm"
                  />
                </div>
                <div>
                  <label className="block text-xs font-bold text-slate-600 mb-1">
                    Email
                  </label>
                  <input
                    type="email"
                    value={newEmail}
                    onChange={(e) => setNewEmail(e.target.value)}
                    placeholder="seller@funmela.app"
                    className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm"
                  />
                </div>
              </div>
              <div className="grid grid-cols-3 gap-3">
                <div>
                  <label className="block text-xs font-bold text-slate-600 mb-1">Country</label>
                  <select
                    value={newCountry}
                    onChange={(e) => setNewCountry(e.target.value)}
                    className="w-full px-2.5 py-2.5 rounded-xl border border-slate-200 text-sm bg-white"
                  >
                    <option value="Bangladesh">Bangladesh</option>
                    <option value="India">India</option>
                    <option value="Pakistan">Pakistan</option>
                    <option value="UAE">UAE</option>
                    <option value="Saudi Arabia">Saudi Arabia</option>
                    <option value="Global">Global</option>
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-bold text-slate-600 mb-1">Tier</label>
                  <select
                    value={newTier}
                    onChange={(e) => {
                      const t = e.target.value as ResellerTier;
                      setNewTier(t);
                      setNewDiscount(String(TIER_DISCOUNT_MAP[t]));
                    }}
                    className="w-full px-2.5 py-2.5 rounded-xl border border-slate-200 text-sm bg-white"
                  >
                    {(['Bronze', 'Silver', 'Gold', 'Diamond Agency'] as ResellerTier[]).map(
                      (t) => (
                        <option key={t} value={t}>
                          {t}
                        </option>
                      )
                    )}
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-bold text-slate-600 mb-1">
                    Discount %
                  </label>
                  <input
                    type="number"
                    min={0}
                    max={50}
                    value={newDiscount}
                    onChange={(e) => setNewDiscount(e.target.value)}
                    className="w-full px-3 py-2.5 rounded-xl border border-slate-200 text-sm"
                  />
                </div>
              </div>
              <label className="flex items-center gap-2 text-xs font-bold text-slate-700 cursor-pointer">
                <input
                  type="checkbox"
                  checked={newKyc}
                  onChange={(e) => setNewKyc(e.target.checked)}
                />
                KYC / NID Verified Official Reseller
              </label>
              <div className="flex justify-end gap-2 pt-2">
                <button
                  type="button"
                  onClick={() => setShowAddModal(false)}
                  className="px-4 py-2 rounded-xl bg-slate-100 text-slate-700 text-xs font-bold cursor-pointer"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={busy}
                  className="px-5 py-2 rounded-xl bg-gradient-to-r from-[#7138F5] to-[#2563EB] text-white text-xs font-extrabold cursor-pointer"
                >
                  {busy ? 'Creating...' : 'Create Reseller'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* MODAL 2: Admin Wholesale Coin Top-up (Admin -> Reseller) */}
      {topupTarget && (
        <div className="fixed inset-0 z-50 bg-black/60 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-3xl w-full max-w-md shadow-2xl p-6">
            <div className="flex items-center justify-between mb-4">
              <div>
                <h2 className="text-lg font-extrabold text-[#17103D]">
                  Sell Wholesale Coins to Reseller
                </h2>
                <p className="text-xs text-slate-500">
                  {topupTarget.name} ({topupTarget.resellerCode}) • {topupTarget.discountPercent}%
                  Wholesale Discount
                </p>
              </div>
              <button
                type="button"
                onClick={() => setTopupTarget(null)}
                className="p-1.5 rounded-xl bg-slate-100 text-slate-500 cursor-pointer"
              >
                <X className="w-5 h-5" />
              </button>
            </div>
            <form onSubmit={handleAdminTopup} className="space-y-4">
              <div>
                <label className="block text-xs font-bold text-slate-600 mb-1">
                  Wholesale Coins to Credit *
                </label>
                <input
                  type="number"
                  min={1}
                  required
                  value={topupCoins}
                  onChange={(e) => {
                    setTopupCoins(e.target.value);
                    recalculateWholesaleCash(e.target.value, topupTarget.discountPercent);
                  }}
                  className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm font-bold"
                />
                <div className="flex flex-wrap gap-1.5 mt-2">
                  {[50000, 100000, 250000, 500000, 1000000].map((amt) => (
                    <button
                      key={amt}
                      type="button"
                      onClick={() => {
                        setTopupCoins(String(amt));
                        recalculateWholesaleCash(String(amt), topupTarget.discountPercent);
                      }}
                      className="px-2.5 py-1 rounded-lg bg-slate-100 hover:bg-purple-50 hover:text-[#7138F5] text-[11px] font-bold cursor-pointer"
                    >
                      {(amt / 1000).toLocaleString()}K
                    </button>
                  ))}
                </div>
              </div>
              <div className="grid grid-cols-3 gap-3">
                <div className="col-span-2">
                  <label className="block text-xs font-bold text-slate-600 mb-1">
                    Cash Received (After {topupTarget.discountPercent}% Discount)
                  </label>
                  <input
                    type="number"
                    min={0}
                    value={topupCash}
                    onChange={(e) => setTopupCash(e.target.value)}
                    className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm font-bold"
                  />
                </div>
                <div>
                  <label className="block text-xs font-bold text-slate-600 mb-1">Currency</label>
                  <select
                    value={topupCurrency}
                    onChange={(e) => setTopupCurrency(e.target.value)}
                    className="w-full px-2.5 py-2.5 rounded-xl border border-slate-200 text-sm bg-white"
                  >
                    <option value="BDT">BDT (৳)</option>
                    <option value="USD">USD ($)</option>
                  </select>
                </div>
              </div>
              <div>
                <label className="block text-xs font-bold text-slate-600 mb-1">
                  Payment Reference / Note
                </label>
                <input
                  type="text"
                  value={topupNote}
                  onChange={(e) => setTopupNote(e.target.value)}
                  placeholder="e.g. Bank / bKash Merchant TrxID verified"
                  className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm"
                />
              </div>
              <div className="flex justify-end gap-2 pt-2">
                <button
                  type="button"
                  onClick={() => setTopupTarget(null)}
                  className="px-4 py-2 rounded-xl bg-slate-100 text-slate-700 text-xs font-bold cursor-pointer"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={busy}
                  className="px-5 py-2 rounded-xl bg-gradient-to-r from-[#7138F5] to-[#2563EB] text-white text-xs font-extrabold cursor-pointer"
                >
                  {busy ? 'Crediting...' : 'Confirm & Credit Coins'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
