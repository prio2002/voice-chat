import { useMemo, useState } from 'react';
import {
  Ban,
  CheckCircle2,
  Crown,
  Diamond,
  Download,
  Edit3,
  Eye,
  Gift,
  MessageSquare,
  PauseCircle,
  RotateCcw,
  Search,
  UserCheck,
  Users,
  Wifi,
  X,
} from 'lucide-react';

interface RichUser {
  id: string;
  userId: string;
  username: string;
  country: string;
  flag: string;
  status: 'Online' | 'Offline' | 'Suspended' | 'Banned';
  vip: 'SVIP' | 'VIP' | 'Normal';
  diamonds: number;
  gifts: number;
  joined: string;
  lastSeen: string;
  verified: boolean;
  device: string;
  avatarColor: string;
}

const INITIAL_USERS: RichUser[] = [
  { id: '1', userId: '#U10001', username: 'Riya_Queen', country: 'Bangladesh', flag: '🇧🇩', status: 'Online', vip: 'SVIP', diamonds: 12450, gifts: 245, joined: 'Jan 12, 2025', lastSeen: 'Now', verified: true, device: 'Android 14 • Samsung S24', avatarColor: '#7138F5' },
  { id: '2', userId: '#U10002', username: 'Gaming_Boy', country: 'India', flag: '🇮🇳', status: 'Offline', vip: 'VIP', diamonds: 8320, gifts: 112, joined: 'Jan 10, 2025', lastSeen: '2h ago', verified: true, device: 'Android 14 • OnePlus 12', avatarColor: '#2563EB' },
  { id: '3', userId: '#U10003', username: 'Sweet_Dream', country: 'Saudi Arabia', flag: '🇸🇦', status: 'Online', vip: 'VIP', diamonds: 6780, gifts: 184, joined: 'Jan 8, 2025', lastSeen: '5m ago', verified: true, device: 'iOS 18 • iPhone 15 Pro', avatarColor: '#EC4899' },
  { id: '4', userId: '#U10004', username: 'Bangla_Boss', country: 'Bangladesh', flag: '🇧🇩', status: 'Offline', vip: 'Normal', diamonds: 3250, gifts: 48, joined: 'Jan 5, 2025', lastSeen: '1h ago', verified: true, device: 'Android 13 • Xiaomi 13', avatarColor: '#10B981' },
  { id: '5', userId: '#U10005', username: 'Cute_Pakhi', country: 'Singapore', flag: '🇸🇬', status: 'Online', vip: 'VIP', diamonds: 7120, gifts: 139, joined: 'Jan 3, 2025', lastSeen: '10m ago', verified: true, device: 'Android 14 • Pixel 8', avatarColor: '#F59E0B' },
  { id: '6', userId: '#U10006', username: 'Drama_Star', country: 'Malaysia', flag: '🇲🇾', status: 'Offline', vip: 'Normal', diamonds: 2450, gifts: 32, joined: 'Dec 30, 2024', lastSeen: '3h ago', verified: false, device: 'Android 13 • Oppo Reno', avatarColor: '#06B6D4' },
  { id: '7', userId: '#U10007', username: 'Love_Queen', country: 'Indonesia', flag: '🇮🇩', status: 'Online', vip: 'SVIP', diamonds: 15680, gifts: 310, joined: 'Dec 28, 2024', lastSeen: '12m ago', verified: true, device: 'Android 14 • Vivo V30', avatarColor: '#9333EA' },
  { id: '8', userId: '#U10008', username: 'Tech_Gamer', country: 'Pakistan', flag: '🇵🇰', status: 'Offline', vip: 'VIP', diamonds: 5770, gifts: 76, joined: 'Dec 25, 2024', lastSeen: '1d ago', verified: false, device: 'Android 13 • Realme GT', avatarColor: '#EA580C' },
  { id: '9', userId: '#U10009', username: 'Spam_Bot99', country: 'Nigeria', flag: '🇳🇬', status: 'Banned', vip: 'Normal', diamonds: 0, gifts: 0, joined: 'Dec 20, 2024', lastSeen: 'Banned', verified: false, device: 'Android 11 • Emulator', avatarColor: '#EF4444' },
];

interface UserManagementModuleProps {
  initialFilter?: 'all' | 'online' | 'reports';
}

export function UserManagementModule({
  initialFilter = 'all',
}: UserManagementModuleProps) {
  const [users, setUsers] = useState<RichUser[]>(INITIAL_USERS);
  const [subTab, setSubTab] = useState<'all' | 'online' | 'reports' | 'verification' | 'history'>(
    initialFilter === 'online' ? 'online' : initialFilter === 'reports' ? 'reports' : 'all'
  );
  const [search, setSearch] = useState('');
  const [country, setCountry] = useState('All');
  const [status, setStatus] = useState('All');
  const [vipFilter, setVipFilter] = useState('All');
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(6);
  const [selectedId, setSelectedId] = useState<string>('1');
  const [modalUser, setModalUser] = useState<RichUser | null>(null);
  const [toast, setToast] = useState<string | null>(null);

  const notify = (msg: string) => {
    setToast(msg);
    window.setTimeout(() => setToast(null), 2600);
  };

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    return users.filter((u) => {
      if (subTab === 'online' && u.status !== 'Online') return false;
      if (subTab === 'reports' && u.status !== 'Banned' && u.status !== 'Suspended') return false;
      if (subTab === 'verification' && u.verified) return false;
      if (country !== 'All' && u.country !== country) return false;
      if (status !== 'All' && u.status !== status) return false;
      if (vipFilter !== 'All' && u.vip !== vipFilter) return false;
      if (q && !u.username.toLowerCase().includes(q) && !u.userId.toLowerCase().includes(q)) {
        return false;
      }
      return true;
    });
  }, [users, subTab, search, country, status, vipFilter]);

  const totalPages = Math.max(1, Math.ceil(filtered.length / pageSize));
  const safePage = Math.min(page, totalPages);
  const pagedUsers = filtered.slice((safePage - 1) * pageSize, safePage * pageSize);
  const previewUser = users.find((u) => u.id === selectedId) ?? users[0];

  const updateUserStatus = (id: string, nextStatus: RichUser['status']) => {
    setUsers((prev) => prev.map((u) => (u.id === id ? { ...u, status: nextStatus } : u)));
    notify(`User status updated to ${nextStatus}.`);
  };

  const addGiftToUser = (id: string) => {
    setUsers((prev) =>
      prev.map((u) =>
        u.id === id ? { ...u, gifts: u.gifts + 1, diamonds: u.diamonds + 100 } : u
      )
    );
    notify('Sent +1 Royal Gift (+100 💎) to user.');
  };

  const resetFilters = () => {
    setSearch('');
    setCountry('All');
    setStatus('All');
    setVipFilter('All');
    setPage(1);
  };

  const exportCsv = () => {
    const header = 'UserID,Username,Country,Status,VIP,Diamonds,Gifts,Joined,LastSeen';
    const rows = filtered.map(
      (u) => `${u.userId},${u.username},${u.country},${u.status},${u.vip},${u.diamonds},${u.gifts},"${u.joined}",${u.lastSeen}`
    );
    const blob = new Blob([[header, ...rows].join('\n')], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'myvoice-users.csv';
    a.click();
    URL.revokeObjectURL(url);
    notify(`Exported ${filtered.length} users to CSV.`);
  };

  return (
    <div className="space-y-5">
      {/* Header + Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div>
          <h1 className="text-2xl font-extrabold text-[#17103D]">User Management</h1>
          <p className="text-sm text-slate-500">
            Manage all users, view details, and take necessary actions.
          </p>
        </div>
        <div className="text-xs font-semibold text-slate-400">
          Home / User Management / <span className="text-[#17103D] font-bold capitalize">{subTab}</span>
        </div>
      </div>

      {/* 4 Vibrant Gradient KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-3.5">
        <KpiBanner label="Total Users" value="2,548,320" delta="+12.5%" gradient="from-[#2563EB] to-[#06B6D4]" icon={<Users className="w-5 h-5" />} />
        <KpiBanner label="Online Users" value="248,720" delta="+8.2%" gradient="from-[#10B981] to-[#22C55E]" icon={<Wifi className="w-5 h-5" />} />
        <KpiBanner label="VIP Users" value="482,720" delta="+15.7%" gradient="from-[#7138F5] to-[#A855F7]" icon={<Crown className="w-5 h-5" />} />
        <KpiBanner label="Banned Users" value="156,420" delta="+2.1%" gradient="from-[#F59E0B] to-[#EA580C]" icon={<Ban className="w-5 h-5" />} />
      </div>

      {/* Sub-page Tabs */}
      <div className="flex flex-wrap gap-2">
        {(
          [
            ['all', 'All Users'],
            ['online', 'Online / Offline Users'],
            ['reports', 'User Reports & Bans'],
            ['verification', 'User Verification'],
            ['history', 'User Login History'],
          ] as const
        ).map(([k, label]) => (
          <button
            key={k}
            type="button"
            onClick={() => {
              setSubTab(k);
              setPage(1);
            }}
            className={`px-3.5 py-2 rounded-xl text-xs font-extrabold transition cursor-pointer ${
              subTab === k
                ? 'bg-[#7138F5] text-white shadow-sm'
                : 'bg-white border border-slate-200 text-slate-600 hover:bg-slate-50'
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      {/* Search & Advanced Filters Bar */}
      <div className="bg-white rounded-2xl p-4 border border-slate-200/70 shadow-xs flex flex-wrap items-center gap-2.5">
        <div className="relative flex-1 min-w-[200px]">
          <Search className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            value={search}
            onChange={(e) => {
              setSearch(e.target.value);
              setPage(1);
            }}
            placeholder="Enter username, ID or phone..."
            className="w-full pl-9 pr-3 py-2 rounded-xl bg-[#F4F6FC] border border-slate-200 text-xs font-semibold"
          />
        </div>
        <select value={country} onChange={(e) => { setCountry(e.target.value); setPage(1); }} className="px-3 py-2 rounded-xl bg-[#F4F6FC] border border-slate-200 text-xs font-bold">
          <option value="All">All Countries</option>
          <option value="Bangladesh">Bangladesh</option>
          <option value="India">India</option>
          <option value="Saudi Arabia">Saudi Arabia</option>
          <option value="Singapore">Singapore</option>
          <option value="Malaysia">Malaysia</option>
          <option value="Indonesia">Indonesia</option>
          <option value="Pakistan">Pakistan</option>
          <option value="Nigeria">Nigeria</option>
        </select>
        <select value={status} onChange={(e) => { setStatus(e.target.value); setPage(1); }} className="px-3 py-2 rounded-xl bg-[#F4F6FC] border border-slate-200 text-xs font-bold">
          <option value="All">All Status</option>
          <option value="Online">Online</option>
          <option value="Offline">Offline</option>
          <option value="Suspended">Suspended</option>
          <option value="Banned">Banned</option>
        </select>
        <select value={vipFilter} onChange={(e) => { setVipFilter(e.target.value); setPage(1); }} className="px-3 py-2 rounded-xl bg-[#F4F6FC] border border-slate-200 text-xs font-bold">
          <option value="All">All Levels</option>
          <option value="SVIP">SVIP</option>
          <option value="VIP">VIP</option>
          <option value="Normal">Normal</option>
        </select>
        <button type="button" onClick={resetFilters} className="inline-flex items-center gap-1 px-3 py-2 rounded-xl bg-slate-100 hover:bg-slate-200 text-xs font-bold text-slate-700 cursor-pointer">
          <RotateCcw className="w-3.5 h-3.5" /> Reset
        </button>
        <button type="button" onClick={exportCsv} className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-gradient-to-r from-[#7138F5] to-[#2563EB] text-white text-xs font-bold cursor-pointer">
          <Download className="w-3.5 h-3.5" /> Export
        </button>
      </div>

      {/* Main Split: Table (9 cols) + Sticky User Profile Preview (3 cols) */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5 items-start">
        <div className="xl:col-span-9 bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
          <table className="w-full text-left border-collapse min-w-[740px] text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-slate-400 text-[11px] uppercase">
                <th className="py-2.5">#</th>
                <th className="py-2.5">User</th>
                <th className="py-2.5">User ID</th>
                <th className="py-2.5">Country</th>
                <th className="py-2.5">Status</th>
                <th className="py-2.5">VIP</th>
                <th className="py-2.5">Diamonds</th>
                <th className="py-2.5">{subTab === 'history' ? 'Device' : 'Last Seen'}</th>
                <th className="py-2.5 text-right">Action</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {pagedUsers.map((u, idx) => (
                <tr
                  key={u.id}
                  onClick={() => setSelectedId(u.id)}
                  className={`cursor-pointer transition ${selectedId === u.id ? 'bg-purple-50/70' : 'hover:bg-[#F4F6FC]/60'}`}
                >
                  <td className="py-3 font-bold text-slate-400">{(safePage - 1) * pageSize + idx + 1}</td>
                  <td className="py-3">
                    <div className="flex items-center gap-2">
                      <span className="w-8 h-8 rounded-full text-white font-extrabold text-[11px] flex items-center justify-center shrink-0" style={{ backgroundColor: u.avatarColor }}>
                        {u.username.slice(0, 2).toUpperCase()}
                      </span>
                      <span className="font-bold text-[#17103D] flex items-center gap-1">
                        {u.username}
                        {u.verified && <CheckCircle2 className="w-3.5 h-3.5 text-[#2563EB]" />}
                      </span>
                    </div>
                  </td>
                  <td className="py-3 font-mono text-slate-600">{u.userId}</td>
                  <td className="py-3 text-slate-700 font-medium">{u.flag} {u.country}</td>
                  <td className="py-3">
                    <span className={`px-2 py-0.5 rounded-full font-bold text-[10px] ${u.status === 'Online' ? 'bg-emerald-50 text-[#10B981]' : u.status === 'Banned' ? 'bg-red-50 text-[#EF4444]' : u.status === 'Suspended' ? 'bg-amber-50 text-amber-700' : 'bg-slate-100 text-slate-500'}`}>
                      ● {u.status}
                    </span>
                  </td>
                  <td className="py-3">
                    <span className={`px-2 py-0.5 rounded-full font-extrabold text-[10px] ${u.vip === 'SVIP' ? 'bg-pink-100 text-pink-700' : u.vip === 'VIP' ? 'bg-amber-100 text-amber-800' : 'bg-slate-100 text-slate-500'}`}>
                      {u.vip}
                    </span>
                  </td>
                  <td className="py-3 font-extrabold text-[#17103D]">💎 {u.diamonds.toLocaleString()}</td>
                  <td className="py-3 text-slate-500">{subTab === 'history' ? u.device : u.lastSeen}</td>
                  <td className="py-3 text-right" onClick={(e) => e.stopPropagation()}>
                    <div className="inline-flex gap-1">
                      <button type="button" onClick={() => setModalUser(u)} className="p-1.5 rounded-lg bg-blue-50 text-[#2563EB] hover:bg-blue-100 cursor-pointer" title="View">
                        <Eye className="w-3.5 h-3.5" />
                      </button>
                      <button type="button" onClick={() => setModalUser(u)} className="p-1.5 rounded-lg bg-purple-50 text-[#7138F5] hover:bg-purple-100 cursor-pointer" title="Edit">
                        <Edit3 className="w-3.5 h-3.5" />
                      </button>
                      <button
                        type="button"
                        onClick={() => updateUserStatus(u.id, u.status === 'Banned' ? 'Online' : 'Banned')}
                        className="p-1.5 rounded-lg bg-red-50 text-[#EF4444] hover:bg-red-100 cursor-pointer"
                        title={u.status === 'Banned' ? 'Unban' : 'Ban'}
                      >
                        {u.status === 'Banned' ? <UserCheck className="w-3.5 h-3.5" /> : <Ban className="w-3.5 h-3.5" />}
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>

          {/* Working Pagination Footer */}
          <div className="mt-4 pt-3 border-t border-slate-100 flex flex-wrap items-center justify-between gap-2 text-xs">
            <span className="text-slate-500 font-semibold">
              Showing {pagedUsers.length} of {filtered.length} users
            </span>
            <div className="flex items-center gap-1.5">
              <button type="button" disabled={safePage <= 1} onClick={() => setPage(safePage - 1)} className="px-2.5 py-1 rounded-lg bg-slate-100 disabled:opacity-40 font-bold cursor-pointer">
                Prev
              </button>
              {Array.from({ length: totalPages }, (_, i) => i + 1).map((p) => (
                <button key={p} type="button" onClick={() => setPage(p)} className={`w-7 h-7 rounded-lg font-extrabold cursor-pointer ${p === safePage ? 'bg-[#7138F5] text-white' : 'bg-slate-100 text-slate-600'}`}>
                  {p}
                </button>
              ))}
              <button type="button" disabled={safePage >= totalPages} onClick={() => setPage(safePage + 1)} className="px-2.5 py-1 rounded-lg bg-slate-100 disabled:opacity-40 font-bold cursor-pointer">
                Next
              </button>
            </div>
            <div className="flex items-center gap-1.5">
              <span className="text-slate-400">Rows:</span>
              <select value={pageSize} onChange={(e) => { setPageSize(Number(e.target.value)); setPage(1); }} className="px-2 py-1 rounded-lg bg-slate-100 font-bold">
                <option value={5}>5</option>
                <option value={6}>6</option>
                <option value={10}>10</option>
              </select>
            </div>
          </div>
        </div>

        {/* Right Sticky User Profile Preview Card */}
        {previewUser && (
          <div className="xl:col-span-3 bg-white rounded-2xl overflow-hidden border border-slate-200/70 shadow-xs">
            <div className="bg-gradient-to-br from-[#5B21B6] via-[#7138F5] to-[#2563EB] p-4 text-white text-center">
              <div className="text-xs font-extrabold text-left opacity-90 mb-2">User Profile</div>
              <div className="w-16 h-16 mx-auto rounded-full bg-white/20 border-2 border-amber-300 flex items-center justify-center text-xl font-extrabold shadow-lg">
                {previewUser.username.slice(0, 2).toUpperCase()}
              </div>
              <div className="mt-2 font-extrabold text-sm flex items-center justify-center gap-1">
                {previewUser.username}
                {previewUser.verified && <CheckCircle2 className="w-3.5 h-3.5 text-sky-300" />}
              </div>
              <div className="text-[11px] text-white/80 font-mono">{previewUser.userId}</div>
            </div>

            <div className="p-4 space-y-3 text-xs">
              <div className="flex justify-center gap-2">
                <span className="px-2.5 py-0.5 rounded-full bg-purple-100 text-[#7138F5] font-extrabold text-[11px]">{previewUser.vip}</span>
                <span className="px-2.5 py-0.5 rounded-full bg-emerald-50 text-[#10B981] font-extrabold text-[11px]">● {previewUser.status}</span>
              </div>

              <div className="grid grid-cols-2 gap-2">
                <div className="p-2.5 rounded-xl bg-[#F4F6FC] text-center">
                  <div className="font-extrabold text-[#17103D] flex items-center justify-center gap-1">
                    <Diamond className="w-3.5 h-3.5 text-[#2563EB]" />
                    {previewUser.diamonds.toLocaleString()}
                  </div>
                  <div className="text-[10px] text-slate-400">Diamonds</div>
                </div>
                <div className="p-2.5 rounded-xl bg-[#F4F6FC] text-center">
                  <div className="font-extrabold text-[#17103D] flex items-center justify-center gap-1">
                    <Gift className="w-3.5 h-3.5 text-[#EC4899]" />
                    {previewUser.gifts}
                  </div>
                  <div className="text-[10px] text-slate-400">Gifts</div>
                </div>
              </div>

              <div className="flex justify-between text-[11px] text-slate-600 px-1">
                <span>{previewUser.flag} {previewUser.country}</span>
                <span>Joined {previewUser.joined}</span>
              </div>

              <div className="space-y-2 pt-1">
                <button type="button" onClick={() => setModalUser(previewUser)} className="w-full py-2 rounded-xl bg-[#7138F5] text-white font-bold cursor-pointer">
                  View Full Profile
                </button>
                <button type="button" onClick={() => notify(`Direct admin message sent to ${previewUser.username}.`)} className="w-full py-2 rounded-xl bg-[#0284C7] text-white font-bold inline-flex items-center justify-center gap-1.5 cursor-pointer">
                  <MessageSquare className="w-3.5 h-3.5" /> Send Message
                </button>
                <button type="button" onClick={() => addGiftToUser(previewUser.id)} className="w-full py-2 rounded-xl bg-gradient-to-r from-[#F59E0B] to-[#EA580C] text-white font-bold inline-flex items-center justify-center gap-1.5 cursor-pointer">
                  <Gift className="w-3.5 h-3.5" /> Add Gift
                </button>
              </div>

              <div className="grid grid-cols-2 gap-2 pt-2 border-t border-slate-100">
                <button type="button" onClick={() => updateUserStatus(previewUser.id, 'Suspended')} className="py-1.5 rounded-lg bg-amber-50 text-amber-700 font-bold inline-flex items-center justify-center gap-1 cursor-pointer">
                  <PauseCircle className="w-3.5 h-3.5" /> Suspend
                </button>
                <button type="button" onClick={() => updateUserStatus(previewUser.id, previewUser.status === 'Banned' ? 'Online' : 'Banned')} className="py-1.5 rounded-lg bg-red-50 text-[#EF4444] font-bold inline-flex items-center justify-center gap-1 cursor-pointer">
                  <Ban className="w-3.5 h-3.5" /> {previewUser.status === 'Banned' ? 'Unban' : 'Ban'}
                </button>
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Full Profile Modal */}
      {modalUser && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4">
          <div className="bg-white rounded-3xl max-w-md w-full p-6 shadow-2xl space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-lg font-extrabold text-[#17103D]">{modalUser.username} ({modalUser.userId})</h3>
              <button type="button" onClick={() => setModalUser(null)} className="p-1.5 rounded-lg bg-slate-100 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <div className="grid grid-cols-2 gap-2.5 text-xs">
              <div className="p-3 rounded-xl bg-[#F4F6FC]"><div className="text-slate-400">Country</div><div className="font-bold">{modalUser.flag} {modalUser.country}</div></div>
              <div className="p-3 rounded-xl bg-[#F4F6FC]"><div className="text-slate-400">Device</div><div className="font-bold">{modalUser.device}</div></div>
              <div className="p-3 rounded-xl bg-[#F4F6FC]"><div className="text-slate-400">Diamonds</div><div className="font-bold">💎 {modalUser.diamonds.toLocaleString()}</div></div>
              <div className="p-3 rounded-xl bg-[#F4F6FC]"><div className="text-slate-400">Gifts Received</div><div className="font-bold">🎁 {modalUser.gifts}</div></div>
            </div>
            <button type="button" onClick={() => setModalUser(null)} className="w-full py-2.5 rounded-xl bg-[#17103D] text-white text-xs font-bold cursor-pointer">Close</button>
          </div>
        </div>
      )}

      {toast && (
        <div className="fixed bottom-5 right-5 z-50 bg-[#17103D] text-white text-xs font-bold px-4 py-3 rounded-xl shadow-2xl">
          {toast}
        </div>
      )}
    </div>
  );
}

function KpiBanner({
  label,
  value,
  delta,
  gradient,
  icon,
}: {
  label: string;
  value: string;
  delta: string;
  gradient: string;
  icon: React.ReactNode;
}) {
  return (
    <div className={`rounded-2xl p-4 bg-gradient-to-br ${gradient} text-white shadow-md`}>
      <div className="flex items-center gap-3">
        <div className="w-10 h-10 rounded-xl bg-white/20 flex items-center justify-center shrink-0">{icon}</div>
        <div>
          <div className="text-xs font-semibold text-white/85">{label}</div>
          <div className="text-xl font-extrabold leading-tight">{value}</div>
          <div className="text-[11px] font-bold text-white/90">↑ {delta}</div>
        </div>
      </div>
    </div>
  );
}
