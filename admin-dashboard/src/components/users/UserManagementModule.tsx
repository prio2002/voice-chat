import { useMemo, useState } from 'react';
import {
  Ban,
  Coins,
  Download,
  Eye,
  Search,
  ShieldAlert,
  UserCheck,
  X,
} from 'lucide-react';
import { DEMO_USERS } from '../../data/demoData';
import type { ManagedUser } from '../../types/admin';

interface UserManagementModuleProps {
  initialFilter?: 'all' | 'online' | 'reports';
}

export function UserManagementModule({
  initialFilter = 'all',
}: UserManagementModuleProps) {
  const [users, setUsers] = useState<ManagedUser[]>(DEMO_USERS);
  const [search, setSearch] = useState('');
  const [countryFilter, setCountryFilter] = useState('All');
  const [statusFilter, setStatusFilter] = useState<'All' | 'Online' | 'Offline' | 'Banned'>(
    initialFilter === 'online' ? 'Online' : 'All'
  );
  const [selectedUser, setSelectedUser] = useState<ManagedUser | null>(null);
  const [profileTab, setProfileTab] = useState<'overview' | 'wallet' | 'reports' | 'history'>('overview');
  const [adjustDelta, setAdjustDelta] = useState('500');
  const [adjustReason, setAdjustReason] = useState('');
  const [auditNotes, setAuditNotes] = useState<string[]>([]);

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    return users.filter((u) => {
      if (countryFilter !== 'All' && u.country !== countryFilter) return false;
      if (statusFilter !== 'All' && u.status !== statusFilter) return false;
      if (q && !u.username.toLowerCase().includes(q) && !u.userId.toLowerCase().includes(q)) {
        return false;
      }
      return true;
    });
  }, [users, search, countryFilter, statusFilter]);

  const toggleBan = (id: string) => {
    setUsers((prev) =>
      prev.map((u) =>
        u.id === id ? { ...u, status: u.status === 'Banned' ? 'Online' : 'Banned' } : u
      )
    );
  };

  const applyCoinAdjustment = () => {
    if (!selectedUser || !adjustReason.trim()) return;
    const delta = Number(adjustDelta) || 0;
    if (delta === 0) return;
    setUsers((prev) =>
      prev.map((u) =>
        u.id === selectedUser.id ? { ...u, coins: Math.max(0, u.coins + delta) } : u
      )
    );
    setSelectedUser((prev) =>
      prev ? { ...prev, coins: Math.max(0, prev.coins + delta) } : null
    );
    setAuditNotes((prev) => [
      `Adjusted ${selectedUser.username} coins by ${delta > 0 ? '+' : ''}${delta} — Reason: ${adjustReason.trim()}`,
      ...prev,
    ]);
    setAdjustReason('');
  };

  const exportCsv = () => {
    const header = 'UserID,Username,Country,Status,VIP,Coins,Diamonds,Joined';
    const rows = filtered.map(
      (u) => `${u.userId},${u.username},${u.country},${u.status},${u.vipLevel},${u.coins},${u.diamonds},${u.joined}`
    );
    const blob = new Blob([[header, ...rows].join('\n')], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'myvoice-users.csv';
    a.click();
    URL.revokeObjectURL(url);
  };

  return (
    <div className="space-y-5">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
        <div>
          <h1 className="text-2xl font-extrabold text-[#17103D]">User Management</h1>
          <p className="text-sm text-slate-500">
            Search, filter, inspect profiles, adjust balances with audit reason, and moderate accounts
          </p>
        </div>
        <button
          type="button"
          onClick={exportCsv}
          className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-[#17103D] text-white text-xs font-bold self-start cursor-pointer"
        >
          <Download className="w-4 h-4" /> Export CSV
        </button>
      </div>

      {/* Filters */}
      <div className="bg-white rounded-2xl p-4 border border-slate-200/70 shadow-xs flex flex-wrap items-center gap-3">
        <div className="relative flex-1 min-w-[200px]">
          <Search className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search username or User ID..."
            className="w-full pl-9 pr-3 py-2 rounded-xl bg-[#F4F6FC] border border-slate-200 text-xs font-semibold"
          />
        </div>
        <select
          value={countryFilter}
          onChange={(e) => setCountryFilter(e.target.value)}
          className="px-3 py-2 rounded-xl bg-[#F4F6FC] border border-slate-200 text-xs font-bold"
        >
          <option value="All">All Countries</option>
          <option value="Bangladesh">Bangladesh</option>
          <option value="India">India</option>
          <option value="Saudi Arabia">Saudi Arabia</option>
          <option value="Singapore">Singapore</option>
          <option value="Nigeria">Nigeria</option>
        </select>
        <select
          value={statusFilter}
          onChange={(e) => setStatusFilter(e.target.value as 'All' | 'Online' | 'Offline' | 'Banned')}
          className="px-3 py-2 rounded-xl bg-[#F4F6FC] border border-slate-200 text-xs font-bold"
        >
          <option value="All">All Statuses</option>
          <option value="Online">Online</option>
          <option value="Offline">Offline</option>
          <option value="Banned">Banned</option>
        </select>
      </div>

      {/* Users Table */}
      <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
        <table className="w-full text-left border-collapse min-w-[700px] text-xs">
          <thead>
            <tr className="border-b border-slate-100 text-slate-400 uppercase text-[11px]">
              <th className="py-2.5">User</th>
              <th className="py-2.5">User ID</th>
              <th className="py-2.5">Country</th>
              <th className="py-2.5">Status</th>
              <th className="py-2.5">VIP</th>
              <th className="py-2.5">Coins / Diamonds</th>
              <th className="py-2.5 text-right">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {filtered.map((u) => (
              <tr key={u.id} className="hover:bg-[#F4F6FC]/60">
                <td className="py-3 font-bold text-[#17103D]">{u.username}</td>
                <td className="py-3 font-mono text-slate-600">{u.userId}</td>
                <td className="py-3 text-slate-600">{u.country}</td>
                <td className="py-3">
                  <span className={`font-bold ${u.status === 'Online' ? 'text-[#10B981]' : u.status === 'Banned' ? 'text-[#EF4444]' : 'text-slate-400'}`}>
                    {u.status}
                  </span>
                </td>
                <td className="py-3 font-bold text-amber-700">{u.vipLevel}</td>
                <td className="py-3 font-bold text-[#17103D]">
                  {u.coins.toLocaleString()} / {u.diamonds.toLocaleString()} 💎
                </td>
                <td className="py-3 text-right">
                  <div className="inline-flex gap-1.5">
                    <button
                      type="button"
                      onClick={() => {
                        setSelectedUser(u);
                        setProfileTab('overview');
                      }}
                      className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-purple-50 text-[#7138F5] font-bold cursor-pointer"
                    >
                      <Eye className="w-3.5 h-3.5" /> Inspect
                    </button>
                    <button
                      type="button"
                      onClick={() => toggleBan(u.id)}
                      className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-red-50 text-[#EF4444] font-bold cursor-pointer"
                    >
                      {u.status === 'Banned' ? <UserCheck className="w-3.5 h-3.5" /> : <Ban className="w-3.5 h-3.5" />}
                      {u.status === 'Banned' ? 'Unban' : 'Ban'}
                    </button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Detailed User Profile Modal with Tabs */}
      {selectedUser && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4">
          <div className="bg-white rounded-3xl max-w-lg w-full p-6 shadow-2xl space-y-4">
            <div className="flex items-center justify-between">
              <div>
                <h3 className="text-lg font-extrabold text-[#17103D]">
                  {selectedUser.username} ({selectedUser.userId})
                </h3>
                <p className="text-xs text-slate-500">
                  {selectedUser.country} • {selectedUser.status} • VIP: {selectedUser.vipLevel}
                </p>
              </div>
              <button type="button" onClick={() => setSelectedUser(null)} className="p-1.5 rounded-lg bg-slate-100 cursor-pointer">
                <X className="w-4 h-4" />
              </button>
            </div>

            <div className="flex gap-1.5 bg-[#F4F6FC] p-1 rounded-xl">
              {(['overview', 'wallet', 'reports', 'history'] as const).map((t) => (
                <button
                  key={t}
                  type="button"
                  onClick={() => setProfileTab(t)}
                  className={`flex-1 py-1.5 rounded-lg text-xs font-bold capitalize cursor-pointer ${
                    profileTab === t ? 'bg-[#7138F5] text-white' : 'text-slate-600'
                  }`}
                >
                  {t}
                </button>
              ))}
            </div>

            {profileTab === 'overview' && (
              <div className="grid grid-cols-2 gap-3 text-xs">
                <div className="p-3 rounded-xl bg-[#F4F6FC]">
                  <div className="text-slate-400">Joined</div>
                  <div className="font-bold">{selectedUser.joined}</div>
                </div>
                <div className="p-3 rounded-xl bg-[#F4F6FC]">
                  <div className="text-slate-400">Device</div>
                  <div className="font-bold">Android 14 • arm64</div>
                </div>
              </div>
            )}

            {profileTab === 'wallet' && (
              <div className="space-y-3 text-xs">
                <div className="flex items-center justify-between p-3 rounded-xl bg-[#F4F6FC]">
                  <span className="font-bold flex items-center gap-1.5"><Coins className="w-4 h-4 text-amber-500" /> Current Coins</span>
                  <span className="text-base font-extrabold text-[#17103D]">{selectedUser.coins.toLocaleString()}</span>
                </div>
                <div className="grid grid-cols-3 gap-2">
                  <input
                    type="number"
                    value={adjustDelta}
                    onChange={(e) => setAdjustDelta(e.target.value)}
                    placeholder="+/- Coins"
                    className="px-3 py-2 rounded-xl border border-slate-200 font-bold"
                  />
                  <input
                    value={adjustReason}
                    onChange={(e) => setAdjustReason(e.target.value)}
                    placeholder="Mandatory audit reason..."
                    className="col-span-2 px-3 py-2 rounded-xl border border-slate-200 font-semibold"
                  />
                </div>
                <button
                  type="button"
                  onClick={applyCoinAdjustment}
                  disabled={!adjustReason.trim()}
                  className="w-full py-2.5 rounded-xl bg-[#7138F5] disabled:opacity-40 text-white font-bold cursor-pointer"
                >
                  Apply Audited Adjustment
                </button>
                {auditNotes.length > 0 && (
                  <div className="p-2.5 rounded-xl bg-emerald-50 text-emerald-800 text-[11px] font-semibold">
                    {auditNotes[0]}
                  </div>
                )}
              </div>
            )}

            {profileTab === 'reports' && (
              <div className="p-4 rounded-xl bg-[#F4F6FC] text-xs text-slate-600 flex items-center gap-2">
                <ShieldAlert className="w-4 h-4 text-amber-500" />
                No open moderation reports for this user.
              </div>
            )}

            {profileTab === 'history' && (
              <div className="p-4 rounded-xl bg-[#F4F6FC] text-xs text-slate-600">
                Last login: Today • IP Region: {selectedUser.country} • Session Verified
              </div>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
