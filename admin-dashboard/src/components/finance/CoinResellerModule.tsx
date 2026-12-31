import { useMemo, useState } from 'react';
import {
  ChevronLeft,
  ChevronRight,
  Copy,
  History,
  Pencil,
  Plus,
  Search,
  SquarePen,
  User,
  X,
} from 'lucide-react';

interface CoinSellerHistoryItem {
  id: string;
  type: 'GIVE' | 'LESS';
  amount: number;
  note: string;
  date: string;
}

interface CoinSellerRow {
  id: string;
  name: string;
  uniqueId: string;
  avatarColor: string;
  coin: number;
  spendCoin: number;
  mobile: string;
  createdAt: string;
  isActive: boolean;
  history: CoinSellerHistoryItem[];
}

const INITIAL_SELLERS: CoinSellerRow[] = [
  {
    id: 'cs-1',
    name: 'Jems bond',
    uniqueId: '10534851',
    avatarColor: 'from-slate-600 to-slate-800',
    coin: 500,
    spendCoin: 0,
    mobile: '+880 1712000022',
    createdAt: '31 Aug 2026',
    isActive: false,
    history: [
      { id: 'h1', type: 'GIVE', amount: 500, note: 'Initial agency allocation', date: '31 Aug 2026' },
    ],
  },
  {
    id: 'cs-2',
    name: 'Software Developer',
    uniqueId: '10085698',
    avatarColor: 'from-sky-400 to-amber-300',
    coin: 10000,
    spendCoin: 0,
    mobile: '+880 1899515320',
    createdAt: '03 May 2026',
    isActive: false,
    history: [
      { id: 'h2', type: 'GIVE', amount: 10000, note: 'Top-up package #402', date: '03 May 2026' },
    ],
  },
  {
    id: 'cs-3',
    name: 'Mia martin',
    uniqueId: '10660098',
    avatarColor: 'from-cyan-400 to-indigo-600',
    coin: 100,
    spendCoin: 20,
    mobile: '+880 1990951532',
    createdAt: '03 Mar 2026',
    isActive: true,
    history: [
      { id: 'h3', type: 'GIVE', amount: 120, note: 'Starter balance', date: '03 Mar 2026' },
      { id: 'h4', type: 'LESS', amount: 20, note: 'Transferred to user #97159760', date: '10 Mar 2026' },
    ],
  },
  {
    id: 'cs-4',
    name: 'Olivia',
    uniqueId: '10329247',
    avatarColor: 'from-rose-400 to-fuchsia-700',
    coin: 80,
    spendCoin: 20,
    mobile: '+880 1690951532',
    createdAt: '03 Mar 2026',
    isActive: true,
    history: [
      { id: 'h5', type: 'GIVE', amount: 100, note: 'Starter balance', date: '03 Mar 2026' },
      { id: 'h6', type: 'LESS', amount: 20, note: 'User recharge transfer', date: '12 Mar 2026' },
    ],
  },
];

function formatCoinCount(value: number): string {
  if (value >= 1000000) return `${(value / 1000000).toFixed(1).replace(/\.0$/, '')}M`;
  if (value >= 1000) return `${(value / 1000).toFixed(1).replace(/\.0$/, '')}k`;
  return String(value);
}

export function CoinResellerModule() {
  const [sellers, setSellers] = useState<CoinSellerRow[]>(INITIAL_SELLERS);
  const [query, setQuery] = useState('');
  const [rowsPerPage, setRowsPerPage] = useState(5);
  const [page, setPage] = useState(1);
  const [toast, setToast] = useState<string | null>(null);

  // Modals
  const [showAddModal, setShowAddModal] = useState(false);
  const [coinModal, setCoinModal] = useState<{
    seller: CoinSellerRow;
    mode: 'GIVE' | 'LESS';
  } | null>(null);
  const [historyModal, setHistoryModal] = useState<CoinSellerRow | null>(null);
  const [mobileModal, setMobileModal] = useState<CoinSellerRow | null>(null);

  // Form states
  const [newName, setNewName] = useState('');
  const [newUniqueId, setNewUniqueId] = useState('');
  const [newMobile, setNewMobile] = useState('');
  const [newCoin, setNewCoin] = useState('1000');
  const [coinAmount, setCoinAmount] = useState('');
  const [coinNote, setCoinNote] = useState('');
  const [editMobileValue, setEditMobileValue] = useState('');

  const notify = (msg: string) => {
    setToast(msg);
    window.setTimeout(() => setToast(null), 2600);
  };

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return sellers;
    return sellers.filter(
      (s) =>
        s.name.toLowerCase().includes(q) ||
        s.uniqueId.toLowerCase().includes(q) ||
        s.mobile.toLowerCase().includes(q)
    );
  }, [sellers, query]);

  const totalPages = Math.max(1, Math.ceil(filtered.length / rowsPerPage));
  const safePage = Math.min(page, totalPages);
  const startIdx = (safePage - 1) * rowsPerPage;
  const pageRows = filtered.slice(startIdx, startIdx + rowsPerPage);

  const handleToggleActive = (id: string) => {
    setSellers((prev) =>
      prev.map((s) => (s.id === id ? { ...s, isActive: !s.isActive } : s))
    );
  };

  const handleCopyId = (uniqueId: string) => {
    navigator.clipboard?.writeText(uniqueId).catch(() => {});
    notify(`Copied Unique ID: ${uniqueId}`);
  };

  const handleAddSeller = () => {
    if (!newName.trim() || !newUniqueId.trim()) return;
    const initialCoins = Math.max(0, Number.parseInt(newCoin, 10) || 0);
    const today = new Date().toLocaleDateString('en-GB', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
    });
    const next: CoinSellerRow = {
      id: `cs-${Date.now()}`,
      name: newName.trim(),
      uniqueId: newUniqueId.trim(),
      avatarColor: 'from-violet-500 to-fuchsia-600',
      coin: initialCoins,
      spendCoin: 0,
      mobile: newMobile.trim() || '+880 1700000000',
      createdAt: today,
      isActive: true,
      history: initialCoins
        ? [{ id: `h-${Date.now()}`, type: 'GIVE', amount: initialCoins, note: 'Initial allocation', date: today }]
        : [],
    };
    setSellers((prev) => [next, ...prev]);
    setNewName('');
    setNewUniqueId('');
    setNewMobile('');
    setNewCoin('1000');
    setShowAddModal(false);
    notify(`Added Coin Seller "${next.name}"`);
  };

  const handleSubmitCoinAdjust = () => {
    if (!coinModal) return;
    const amt = Math.max(0, Number.parseInt(coinAmount, 10) || 0);
    if (amt <= 0) return;
    const today = new Date().toLocaleDateString('en-GB', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
    });

    setSellers((prev) =>
      prev.map((s) => {
        if (s.id !== coinModal.seller.id) return s;
        const nextCoin =
          coinModal.mode === 'GIVE' ? s.coin + amt : Math.max(0, s.coin - amt);
        const nextSpend =
          coinModal.mode === 'LESS' ? s.spendCoin + amt : s.spendCoin;
        return {
          ...s,
          coin: nextCoin,
          spendCoin: nextSpend,
          history: [
            {
              id: `h-${Date.now()}`,
              type: coinModal.mode,
              amount: amt,
              note:
                coinNote.trim() ||
                (coinModal.mode === 'GIVE' ? 'Admin coin credit' : 'Admin coin deduction'),
              date: today,
            },
            ...s.history,
          ],
        };
      })
    );

    notify(
      `${coinModal.mode === 'GIVE' ? 'Gave' : 'Deducted'} ${amt.toLocaleString()} coins ${
        coinModal.mode === 'GIVE' ? 'to' : 'from'
      } ${coinModal.seller.name}`
    );
    setCoinAmount('');
    setCoinNote('');
    setCoinModal(null);
  };

  const handleSaveMobile = () => {
    if (!mobileModal || !editMobileValue.trim()) return;
    setSellers((prev) =>
      prev.map((s) =>
        s.id === mobileModal.id ? { ...s, mobile: editMobileValue.trim() } : s
      )
    );
    notify(`Updated mobile number for ${mobileModal.name}`);
    setMobileModal(null);
  };

  return (
    <div className="space-y-4">
      {/* Page Title & Breadcrumb (matching reference screenshot) */}
      <div className="flex items-center justify-between">
        <h1 className="text-lg font-bold text-white tracking-tight">
          Coin Seller
        </h1>
        <div className="text-xs font-medium text-slate-400">
          <span className="text-slate-200">Dashboard</span> / Coin Seller
        </div>
      </div>

      {/* Top Toolbar Card: + New button & Search by name or uniqueId */}
      <div className="bg-[#111827] border border-[#1E273B] rounded-xl p-4 flex flex-wrap items-center justify-between gap-3">
        <button
          type="button"
          onClick={() => setShowAddModal(true)}
          className="inline-flex items-center gap-1.5 px-4 py-2 rounded-lg bg-[#2563EB] hover:bg-[#1D4ED8] text-white text-xs font-bold shadow-md shadow-blue-600/25 transition cursor-pointer"
        >
          <Plus className="w-3.5 h-3.5" />
          <span>New</span>
        </button>

        <div className="relative w-full sm:w-80">
          <Search className="w-3.5 h-3.5 text-slate-500 absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            value={query}
            onChange={(e) => {
              setQuery(e.target.value);
              setPage(1);
            }}
            placeholder="Search by name or uniqueId"
            className="w-full pl-9 pr-3 py-2 rounded-lg bg-[#0D111C] border border-[#1E273B] text-xs text-slate-200 placeholder:text-slate-500 focus:outline-none focus:border-[#EC4899]/60"
          />
        </div>
      </div>

      {/* Exact 12-Column Coin Seller Data Table */}
      <div className="bg-[#111827] border border-[#1E273B] rounded-xl overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full text-left border-collapse min-w-[1060px]">
            <thead>
              <tr className="bg-[#151E32] border-b border-[#1E273B] text-[10.5px] font-bold uppercase tracking-wider text-slate-400">
                <th className="py-3.5 px-4">NO.</th>
                <th className="py-3.5 px-3">IMAGE</th>
                <th className="py-3.5 px-3">NAME</th>
                <th className="py-3.5 px-3">UNIQUE ID</th>
                <th className="py-3.5 px-3">COIN</th>
                <th className="py-3.5 px-3">SPEND COIN</th>
                <th className="py-3.5 px-3">MOBILE NUMBER</th>
                <th className="py-3.5 px-3">CREATED AT</th>
                <th className="py-3.5 px-3 text-center">GIVE COIN</th>
                <th className="py-3.5 px-3 text-center">LESS COIN</th>
                <th className="py-3.5 px-3 text-center">IS ACTIVE</th>
                <th className="py-3.5 px-4 text-center">HISTORY</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#1E273B] text-xs text-slate-300">
              {pageRows.map((row, idx) => (
                <tr
                  key={row.id}
                  className="hover:bg-white/[0.025] transition"
                >
                  <td className="py-3.5 px-4 text-slate-400 font-medium">
                    {startIdx + idx + 1}
                  </td>
                  <td className="py-3.5 px-3">
                    <div
                      className={`w-10 h-10 rounded-lg bg-gradient-to-br ${row.avatarColor} flex items-center justify-center border border-white/10 shadow-sm`}
                    >
                      <User className="w-5 h-5 text-white/90" />
                    </div>
                  </td>
                  <td className="py-3.5 px-3 font-semibold text-slate-100">
                    {row.name}
                  </td>
                  <td className="py-3.5 px-3">
                    <div className="inline-flex items-center gap-1.5 font-mono text-slate-300">
                      <span>{row.uniqueId}</span>
                      <button
                        type="button"
                        onClick={() => handleCopyId(row.uniqueId)}
                        className="text-slate-500 hover:text-slate-200 cursor-pointer"
                        title="Copy Unique ID"
                      >
                        <Copy className="w-3.5 h-3.5" />
                      </button>
                    </div>
                  </td>
                  <td className="py-3.5 px-3">
                    <div className="flex flex-col items-start gap-0.5">
                      <span className="inline-flex items-center justify-center w-4 h-4 rounded-full bg-violet-600 text-[9px] font-black text-white">
                        R
                      </span>
                      <span className="font-bold text-slate-100">
                        {formatCoinCount(row.coin)}
                      </span>
                    </div>
                  </td>
                  <td className="py-3.5 px-3">
                    <div className="inline-flex items-center gap-1.5">
                      <span className="inline-flex items-center justify-center w-4 h-4 rounded-full bg-violet-600 text-[9px] font-black text-white">
                        R
                      </span>
                      <span className="font-semibold text-slate-200">
                        {formatCoinCount(row.spendCoin)}
                      </span>
                    </div>
                  </td>
                  <td className="py-3.5 px-3">
                    <div className="inline-flex items-center gap-2 text-slate-300">
                      <span>{row.mobile}</span>
                      <button
                        type="button"
                        onClick={() => {
                          setMobileModal(row);
                          setEditMobileValue(row.mobile);
                        }}
                        className="text-sky-400 hover:text-sky-300 cursor-pointer"
                        title="Edit mobile"
                      >
                        <Pencil className="w-3.5 h-3.5" />
                      </button>
                    </div>
                  </td>
                  <td className="py-3.5 px-3 text-slate-400">
                    {row.createdAt}
                  </td>
                  <td className="py-3.5 px-3 text-center">
                    <button
                      type="button"
                      onClick={() => {
                        setCoinModal({ seller: row, mode: 'GIVE' });
                        setCoinAmount('');
                        setCoinNote('');
                      }}
                      className="inline-flex items-center justify-center w-9 h-7 rounded-md bg-[#2563EB] hover:bg-[#1D4ED8] text-white transition cursor-pointer"
                      title="Give Coin"
                    >
                      <SquarePen className="w-3.5 h-3.5" />
                    </button>
                  </td>
                  <td className="py-3.5 px-3 text-center">
                    <button
                      type="button"
                      onClick={() => {
                        setCoinModal({ seller: row, mode: 'LESS' });
                        setCoinAmount('');
                        setCoinNote('');
                      }}
                      className="inline-flex items-center justify-center w-9 h-7 rounded-md bg-[#DC2626] hover:bg-[#B91C1C] text-white transition cursor-pointer"
                      title="Less Coin"
                    >
                      <SquarePen className="w-3.5 h-3.5" />
                    </button>
                  </td>
                  <td className="py-3.5 px-3 text-center">
                    <button
                      type="button"
                      onClick={() => handleToggleActive(row.id)}
                      aria-label="Toggle active"
                      className={`relative inline-flex h-5 w-10 items-center rounded-full transition cursor-pointer ${
                        row.isActive ? 'bg-[#EC4899]' : 'bg-slate-700'
                      }`}
                    >
                      <span
                        className={`inline-block h-3.5 w-3.5 transform rounded-full bg-white transition ${
                          row.isActive ? 'translate-x-5' : 'translate-x-1'
                        }`}
                      />
                    </button>
                  </td>
                  <td className="py-3.5 px-4 text-center">
                    <button
                      type="button"
                      onClick={() => setHistoryModal(row)}
                      className="inline-flex items-center justify-center w-9 h-7 rounded-md bg-[#0D9488] hover:bg-[#0F766E] text-white transition cursor-pointer"
                      title="View History"
                    >
                      <History className="w-3.5 h-3.5" />
                    </button>
                  </td>
                </tr>
              ))}
              {pageRows.length === 0 && (
                <tr>
                  <td
                    colSpan={12}
                    className="py-10 text-center text-slate-500 text-xs"
                  >
                    No coin sellers match your search.
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>

        {/* Footer Pagination Bar matching reference */}
        <div className="px-4 py-3.5 border-t border-[#1E273B] flex flex-wrap items-center justify-between gap-3 text-xs text-slate-400">
          <div className="flex items-center gap-2">
            <span>Rows per page :</span>
            <select
              value={rowsPerPage}
              onChange={(e) => {
                setRowsPerPage(Number(e.target.value));
                setPage(1);
              }}
              className="px-2.5 py-1 rounded-md bg-[#0D111C] border border-[#24304A] text-slate-200 focus:outline-none"
            >
              <option value={5}>5</option>
              <option value={10}>10</option>
              <option value={25}>25</option>
            </select>
          </div>

          <div className="flex items-center gap-3">
            <span>
              Showing {filtered.length === 0 ? 0 : startIdx + 1} -{' '}
              {Math.min(startIdx + rowsPerPage, filtered.length)} of{' '}
              {filtered.length} entries
            </span>
            <div className="flex items-center gap-1">
              <button
                type="button"
                disabled={safePage <= 1}
                onClick={() => setPage((p) => Math.max(1, p - 1))}
                className="w-7 h-7 rounded-md bg-[#0D111C] border border-[#1E273B] flex items-center justify-center text-slate-400 hover:text-white disabled:opacity-40 cursor-pointer"
              >
                <ChevronLeft className="w-3.5 h-3.5" />
              </button>
              <span className="w-7 h-7 rounded-md bg-[#6366F1] text-white font-bold flex items-center justify-center">
                {safePage}
              </span>
              <button
                type="button"
                disabled={safePage >= totalPages}
                onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
                className="w-7 h-7 rounded-md bg-[#0D111C] border border-[#1E273B] flex items-center justify-center text-slate-400 hover:text-white disabled:opacity-40 cursor-pointer"
              >
                <ChevronRight className="w-3.5 h-3.5" />
              </button>
            </div>
          </div>
        </div>
      </div>

      {/* Add New Coin Seller Modal */}
      {showAddModal && (
        <div className="fixed inset-0 z-50 bg-black/70 flex items-center justify-center p-4">
          <div className="bg-[#131B2E] border border-[#24304A] rounded-2xl w-full max-w-md p-5 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-sm font-bold text-white">Add Coin Seller</h3>
              <button
                type="button"
                onClick={() => setShowAddModal(false)}
                className="text-slate-400 hover:text-white cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="space-y-3 text-xs">
              <input
                value={newName}
                onChange={(e) => setNewName(e.target.value)}
                placeholder="Seller Name"
                className="w-full px-3 py-2.5 rounded-lg bg-[#0D111C] border border-[#24304A] text-white"
              />
              <input
                value={newUniqueId}
                onChange={(e) => setNewUniqueId(e.target.value)}
                placeholder="Unique ID (e.g. 10884422)"
                className="w-full px-3 py-2.5 rounded-lg bg-[#0D111C] border border-[#24304A] text-white"
              />
              <input
                value={newMobile}
                onChange={(e) => setNewMobile(e.target.value)}
                placeholder="Mobile Number (+880...)"
                className="w-full px-3 py-2.5 rounded-lg bg-[#0D111C] border border-[#24304A] text-white"
              />
              <input
                type="number"
                value={newCoin}
                onChange={(e) => setNewCoin(e.target.value)}
                placeholder="Initial Coins"
                className="w-full px-3 py-2.5 rounded-lg bg-[#0D111C] border border-[#24304A] text-white"
              />
            </div>
            <div className="flex justify-end gap-2">
              <button
                type="button"
                onClick={() => setShowAddModal(false)}
                className="px-4 py-2 rounded-lg bg-slate-800 text-slate-300 text-xs font-semibold cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={handleAddSeller}
                className="px-4 py-2 rounded-lg bg-[#2563EB] hover:bg-[#1D4ED8] text-white text-xs font-bold cursor-pointer"
              >
                Create Seller
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Give / Less Coin Modal */}
      {coinModal && (
        <div className="fixed inset-0 z-50 bg-black/70 flex items-center justify-center p-4">
          <div className="bg-[#131B2E] border border-[#24304A] rounded-2xl w-full max-w-sm p-5 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-sm font-bold text-white">
                {coinModal.mode === 'GIVE' ? 'Give Coin' : 'Less Coin'} —{' '}
                {coinModal.seller.name}
              </h3>
              <button
                type="button"
                onClick={() => setCoinModal(null)}
                className="text-slate-400 hover:text-white cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="space-y-3 text-xs">
              <div className="text-slate-400">
                Current Balance:{' '}
                <span className="text-white font-bold">
                  {coinModal.seller.coin.toLocaleString()} coins
                </span>
              </div>
              <input
                type="number"
                value={coinAmount}
                onChange={(e) => setCoinAmount(e.target.value)}
                placeholder="Enter coin amount"
                className="w-full px-3 py-2.5 rounded-lg bg-[#0D111C] border border-[#24304A] text-white"
              />
              <input
                value={coinNote}
                onChange={(e) => setCoinNote(e.target.value)}
                placeholder="Optional note / reference"
                className="w-full px-3 py-2.5 rounded-lg bg-[#0D111C] border border-[#24304A] text-white"
              />
            </div>
            <div className="flex justify-end gap-2">
              <button
                type="button"
                onClick={() => setCoinModal(null)}
                className="px-4 py-2 rounded-lg bg-slate-800 text-slate-300 text-xs font-semibold cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={handleSubmitCoinAdjust}
                className={`px-4 py-2 rounded-lg text-white text-xs font-bold cursor-pointer ${
                  coinModal.mode === 'GIVE'
                    ? 'bg-[#2563EB] hover:bg-[#1D4ED8]'
                    : 'bg-[#DC2626] hover:bg-[#B91C1C]'
                }`}
              >
                Confirm
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Edit Mobile Modal */}
      {mobileModal && (
        <div className="fixed inset-0 z-50 bg-black/70 flex items-center justify-center p-4">
          <div className="bg-[#131B2E] border border-[#24304A] rounded-2xl w-full max-w-sm p-5 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-sm font-bold text-white">
                Edit Mobile — {mobileModal.name}
              </h3>
              <button
                type="button"
                onClick={() => setMobileModal(null)}
                className="text-slate-400 hover:text-white cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            <input
              value={editMobileValue}
              onChange={(e) => setEditMobileValue(e.target.value)}
              className="w-full px-3 py-2.5 rounded-lg bg-[#0D111C] border border-[#24304A] text-xs text-white"
            />
            <div className="flex justify-end gap-2">
              <button
                type="button"
                onClick={() => setMobileModal(null)}
                className="px-4 py-2 rounded-lg bg-slate-800 text-slate-300 text-xs font-semibold cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={handleSaveMobile}
                className="px-4 py-2 rounded-lg bg-[#EC4899] hover:bg-[#DB2777] text-white text-xs font-bold cursor-pointer"
              >
                Save
              </button>
            </div>
          </div>
        </div>
      )}

      {/* History Modal */}
      {historyModal && (
        <div className="fixed inset-0 z-50 bg-black/70 flex items-center justify-center p-4">
          <div className="bg-[#131B2E] border border-[#24304A] rounded-2xl w-full max-w-md p-5 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-sm font-bold text-white">
                Coin History — {historyModal.name}
              </h3>
              <button
                type="button"
                onClick={() => setHistoryModal(null)}
                className="text-slate-400 hover:text-white cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="space-y-2 max-h-72 overflow-y-auto">
              {historyModal.history.map((h) => (
                <div
                  key={h.id}
                  className="p-3 rounded-lg bg-[#0D111C] border border-[#1E273B] flex items-center justify-between text-xs"
                >
                  <div>
                    <div className="font-semibold text-slate-200">{h.note}</div>
                    <div className="text-[11px] text-slate-500 mt-0.5">{h.date}</div>
                  </div>
                  <span
                    className={`font-bold ${
                      h.type === 'GIVE' ? 'text-emerald-400' : 'text-rose-400'
                    }`}
                  >
                    {h.type === 'GIVE' ? '+' : '-'}
                    {h.amount.toLocaleString()}
                  </span>
                </div>
              ))}
              {historyModal.history.length === 0 && (
                <div className="text-center text-slate-500 text-xs py-6">
                  No transactions yet.
                </div>
              )}
            </div>
          </div>
        </div>
      )}

      {toast && (
        <div className="fixed bottom-5 right-5 z-50 bg-[#131B2E] text-slate-100 text-xs font-semibold px-4 py-3 rounded-xl shadow-2xl border border-[#EC4899]/40">
          {toast}
        </div>
      )}
    </div>
  );
}
