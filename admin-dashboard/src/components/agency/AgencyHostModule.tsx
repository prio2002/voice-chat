import { useMemo, useState } from 'react';
import {
  BadgeCheck,
  Ban,
  BarChart3,
  Bell,
  Building2,
  Check,
  ChevronLeft,
  ChevronRight,
  Download,
  Edit3,
  Eye,
  Home,
  Percent,
  Search,
  Send,
  Star,
  TrendingUp,
  Trophy,
  UserCheck,
  UserPlus,
  Users,
  Wallet,
  X,
  Zap,
} from 'lucide-react';

type HostTab = 'all' | 'online' | 'pending' | 'verified' | 'suspended';

interface HostRow {
  id: string;
  name: string;
  initials: string;
  agency: string;
  country: string;
  flag: string;
  status: 'Active' | 'Online' | 'Pending' | 'Suspended';
  kycVerified: boolean;
  level: 'SVIP' | 'VIP' | 'Normal';
  earnings: number;
  performance: number; // 1-5 bars
  commissionRate: number;
}

interface ApplicationRow {
  id: string;
  name: string;
  initials: string;
  country: string;
  flag: string;
  appliedAt: string;
  status: 'Pending' | 'Approved' | 'Rejected';
}

const INITIAL_HOSTS: HostRow[] = [
  { id: 'HST-01', name: 'Riya_Queen', initials: 'RQ', agency: 'Dream Agency', country: 'Bangladesh', flag: '🇧🇩', status: 'Active', kycVerified: true, level: 'SVIP', earnings: 12450, performance: 5, commissionRate: 45 },
  { id: 'HST-02', name: 'Gaming_Boy', initials: 'GB', agency: 'Game Zone', country: 'India', flag: '🇮🇳', status: 'Active', kycVerified: true, level: 'VIP', earnings: 8720, performance: 4, commissionRate: 40 },
  { id: 'HST-03', name: 'Sweet_Dream', initials: 'SD', agency: 'Star Agency', country: 'Saudi Arabia', flag: '🇸🇦', status: 'Active', kycVerified: true, level: 'VIP', earnings: 7850, performance: 4, commissionRate: 40 },
  { id: 'HST-04', name: 'Bangla_Boss', initials: 'BB', agency: 'Bangla Agency', country: 'Bangladesh', flag: '🇧🇩', status: 'Online', kycVerified: true, level: 'SVIP', earnings: 15230, performance: 5, commissionRate: 50 },
  { id: 'HST-05', name: 'Cute_Pakhi', initials: 'CP', agency: 'Love Agency', country: 'Singapore', flag: '🇸🇬', status: 'Active', kycVerified: true, level: 'VIP', earnings: 6790, performance: 4, commissionRate: 38 },
  { id: 'HST-06', name: 'Drama_Star', initials: 'DS', agency: 'Dream Agency', country: 'Malaysia', flag: '🇲🇾', status: 'Active', kycVerified: false, level: 'Normal', earnings: 4320, performance: 3, commissionRate: 35 },
  { id: 'HST-07', name: 'Nadia_Live', initials: 'NL', agency: 'Bangla Agency', country: 'Bangladesh', flag: '🇧🇩', status: 'Pending', kycVerified: false, level: 'Normal', earnings: 1240, performance: 3, commissionRate: 35 },
  { id: 'HST-08', name: 'Ameer_Voice', initials: 'AV', agency: 'Star Agency', country: 'Saudi Arabia', flag: '🇸🇦', status: 'Suspended', kycVerified: true, level: 'VIP', earnings: 3180, performance: 2, commissionRate: 40 },
];

const INITIAL_HOST_APPS: ApplicationRow[] = [
  { id: 'HA-01', name: 'Mimi_Love', initials: 'ML', country: 'Bangladesh', flag: '🇧🇩', appliedAt: 'Dec 30, 2026, 08:24', status: 'Pending' },
  { id: 'HA-02', name: 'Voice_King', initials: 'VK', country: 'India', flag: '🇮🇳', appliedAt: 'Dec 30, 2026, 07:50', status: 'Pending' },
  { id: 'HA-03', name: 'Dream_Girl', initials: 'DG', country: 'Saudi Arabia', flag: '🇸🇦', appliedAt: 'Dec 30, 2026, 06:17', status: 'Pending' },
];

const INITIAL_AGENCY_APPS: ApplicationRow[] = [
  { id: 'AA-01', name: 'Alpha Agency', initials: 'AA', country: 'Bangladesh', flag: '🇧🇩', appliedAt: 'Dec 30, 2026, 09:12', status: 'Pending' },
  { id: 'AA-02', name: 'Global Agency', initials: 'GA', country: 'India', flag: '🇮🇳', appliedAt: 'Dec 30, 2026, 08:47', status: 'Pending' },
  { id: 'AA-03', name: 'Star Team', initials: 'ST', country: 'Pakistan', flag: '🇵🇰', appliedAt: 'Dec 30, 2026, 07:33', status: 'Pending' },
];

const TOP_AGENCIES = [
  { rank: 1, name: 'Dream Agency', revenue: '$48,720', growth: '+16.5%', badge: '👑' },
  { rank: 2, name: 'Game Zone', revenue: '$42,150', growth: '+14.2%', badge: '🎮' },
  { rank: 3, name: 'Star Agency', revenue: '$38,920', growth: '+12.8%', badge: '⭐' },
  { rank: 4, name: 'Bangla Agency', revenue: '$34,780', growth: '+10.7%', badge: '🇧🇩' },
  { rank: 5, name: 'Love Agency', revenue: '$29,640', growth: '+9.1%', badge: '💖' },
];

export function AgencyHostModule() {
  const [hosts, setHosts] = useState<HostRow[]>(INITIAL_HOSTS);
  const [hostApps, setHostApps] = useState<ApplicationRow[]>(INITIAL_HOST_APPS);
  const [agencyApps, setAgencyApps] = useState<ApplicationRow[]>(INITIAL_AGENCY_APPS);

  // Filters & Pagination
  const [tab, setTab] = useState<HostTab>('all');
  const [search, setSearch] = useState('');
  const [agencyFilter, setAgencyFilter] = useState('All');
  const [countryFilter, setCountryFilter] = useState('All');
  const [page, setPage] = useState(1);
  const pageSize = 6;

  // Modals & Toast
  const [toast, setToast] = useState<string | null>(null);
  const [selectedHost, setSelectedHost] = useState<HostRow | null>(null);
  const [showAddHost, setShowAddHost] = useState(false);
  const [showAddAgency, setShowAddAgency] = useState(false);
  const [showCommissionModal, setShowCommissionModal] = useState(false);

  // Commission state
  const [commissionConfig, setCommissionConfig] = useState({
    defaultHostShare: 45,
    defaultAgencyShare: 15,
    svipBonusShare: 5,
  });

  // Add Host / Agency form
  const [newHostForm, setNewHostForm] = useState({ name: '', agency: 'Dream Agency', country: 'Bangladesh', level: 'VIP' as HostRow['level'] });
  const [newAgencyName, setNewAgencyName] = useState('');

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 4000);
  };

  const filteredHosts = useMemo(() => {
    return hosts.filter((h) => {
      if (tab === 'online' && h.status !== 'Online' && h.status !== 'Active') return false;
      if (tab === 'pending' && h.status !== 'Pending') return false;
      if (tab === 'verified' && !h.kycVerified) return false;
      if (tab === 'suspended' && h.status !== 'Suspended') return false;

      const q = search.trim().toLowerCase();
      if (q && !h.name.toLowerCase().includes(q) && !h.agency.toLowerCase().includes(q)) return false;
      if (agencyFilter !== 'All' && h.agency !== agencyFilter) return false;
      if (countryFilter !== 'All' && h.country !== countryFilter) return false;
      return true;
    });
  }, [hosts, tab, search, agencyFilter, countryFilter]);

  const totalPages = Math.max(1, Math.ceil(filteredHosts.length / pageSize));
  const paginatedHosts = filteredHosts.slice((page - 1) * pageSize, page * pageSize);

  const toggleSuspendHost = (host: HostRow) => {
    const nextStatus = host.status === 'Suspended' ? 'Active' : 'Suspended';
    setHosts((prev) => prev.map((h) => (h.id === host.id ? { ...h, status: nextStatus } : h)));
    notify(`${nextStatus === 'Suspended' ? 'Suspended' : 'Reactivated'} host ${host.name}.`);
  };

  const verifyHostKyc = (host: HostRow) => {
    setHosts((prev) =>
      prev.map((h) =>
        h.id === host.id ? { ...h, kycVerified: true, status: h.status === 'Pending' ? 'Active' : h.status } : h
      )
    );
    if (selectedHost?.id === host.id) {
      setSelectedHost({ ...host, kycVerified: true, status: 'Active' });
    }
    notify(`Verified KYC for host ${host.name} (${host.id}).`);
  };

  const handleAppDecision = (
    type: 'host' | 'agency',
    id: string,
    decision: 'Approved' | 'Rejected'
  ) => {
    if (type === 'host') {
      setHostApps((prev) => prev.map((a) => (a.id === id ? { ...a, status: decision } : a)));
      notify(`Host application ${id} marked as ${decision}.`);
    } else {
      setAgencyApps((prev) => prev.map((a) => (a.id === id ? { ...a, status: decision } : a)));
      notify(`Agency application ${id} marked as ${decision}.`);
    }
  };

  const handleCreateHost = (e: React.FormEvent) => {
    e.preventDefault();
    if (!newHostForm.name.trim()) return;
    const flagMap: Record<string, string> = {
      Bangladesh: '🇧🇩',
      India: '🇮🇳',
      'Saudi Arabia': '🇸🇦',
      Singapore: '🇸🇬',
      Malaysia: '🇲🇾',
    };
    const created: HostRow = {
      id: `HST-${Math.floor(10 + Math.random() * 89)}`,
      name: newHostForm.name.trim(),
      initials: newHostForm.name.trim().slice(0, 2).toUpperCase(),
      agency: newHostForm.agency,
      country: newHostForm.country,
      flag: flagMap[newHostForm.country] ?? '🌍',
      status: 'Active',
      kycVerified: true,
      level: newHostForm.level,
      earnings: 0,
      performance: 4,
      commissionRate: commissionConfig.defaultHostShare,
    };
    setHosts((prev) => [created, ...prev]);
    setShowAddHost(false);
    setNewHostForm({ name: '', agency: 'Dream Agency', country: 'Bangladesh', level: 'VIP' });
    notify(`Added new host "${created.name}" to ${created.agency}.`);
  };

  const handleExportCsv = () => {
    const headers = ['Host ID', 'Host Name', 'Agency', 'Country', 'Status', 'KYC Verified', 'Level', 'Earnings ($)'];
    const rows = filteredHosts.map((h) => [
      h.id,
      h.name,
      `"${h.agency}"`,
      h.country,
      h.status,
      h.kycVerified ? 'Yes' : 'No',
      h.level,
      h.earnings,
    ]);
    const csv = [headers.join(','), ...rows.map((r) => r.join(','))].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'myvoice-hosts-agencies.csv';
    a.click();
    URL.revokeObjectURL(url);
    notify(`Exported ${filteredHosts.length} hosts to CSV.`);
  };

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#6D28D9] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <Users className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Host &amp; Agency Management
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Manage hosts, agencies, commissions and performance.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">Host &amp; Agency Management</span>
        </div>
      </div>

      {/* Audit Toast */}
      {toast && (
        <div className="flex items-center justify-between px-4 py-2.5 rounded-xl bg-purple-50 border border-purple-200 text-xs font-semibold text-[#7138F5]">
          <span>✓ {toast}</span>
          <button onClick={() => setToast(null)} className="text-purple-400 hover:text-purple-700 cursor-pointer">
            <X className="w-4 h-4" />
          </button>
        </div>
      )}

      {/* 5 Vibrant Gradient KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#7C3AED] to-[#5B21B6] shadow-md shadow-purple-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-purple-100">Total Hosts</span>
            <Users className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">12,480</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.5%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#06B6D4] to-[#2563EB] shadow-md shadow-blue-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-cyan-100">Total Agencies</span>
            <Building2 className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">248</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +8.2%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Active Hosts</span>
            <Star className="w-4 h-4 text-amber-300" />
          </div>
          <div className="text-2xl font-extrabold">10,240</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +10.1%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">Host Earnings</span>
            <Wallet className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$482,320</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +15.3%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] shadow-md shadow-pink-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-pink-100">Agency Revenue</span>
            <TrendingUp className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$156,870</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.7%
          </div>
        </div>
      </div>

      {/* Middle 12-Col Grid: Hosts Table (8) + Performance & Top Agencies (4) */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Left 8 cols: Hosts Table */}
        <div className="xl:col-span-8 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-4">
          {/* 5 Sub-Tabs */}
          <div className="flex items-center gap-1.5 flex-wrap">
            {(
              [
                { id: 'all', label: 'All Hosts (10,240)' },
                { id: 'online', label: 'Online (3,248)' },
                { id: 'pending', label: 'Pending (468)' },
                { id: 'verified', label: 'Verified (8,720)' },
                { id: 'suspended', label: 'Suspended (214)' },
              ] as const
            ).map((t) => (
              <button
                key={t.id}
                onClick={() => {
                  setTab(t.id);
                  setPage(1);
                }}
                className={`px-3.5 py-1.5 rounded-xl text-xs font-bold transition cursor-pointer ${
                  tab === t.id
                    ? 'bg-[#7138F5] text-white shadow-xs'
                    : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
                }`}
              >
                {t.label}
              </button>
            ))}
          </div>

          {/* Filter Bar */}
          <div className="flex flex-wrap items-center gap-2">
            <div className="relative flex-1 min-w-[160px]">
              <Search className="w-3.5 h-3.5 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
              <input
                type="text"
                value={search}
                onChange={(e) => {
                  setSearch(e.target.value);
                  setPage(1);
                }}
                placeholder="Search host or agency..."
                className="w-full pl-8 pr-3 py-2 rounded-xl border border-slate-200 text-xs focus:outline-none focus:border-[#7138F5]"
              />
            </div>

            <select
              value={agencyFilter}
              onChange={(e) => {
                setAgencyFilter(e.target.value);
                setPage(1);
              }}
              className="px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold text-slate-700 bg-white"
            >
              <option value="All">Agency: All</option>
              <option value="Dream Agency">Dream Agency</option>
              <option value="Game Zone">Game Zone</option>
              <option value="Star Agency">Star Agency</option>
              <option value="Bangla Agency">Bangla Agency</option>
              <option value="Love Agency">Love Agency</option>
            </select>

            <select
              value={countryFilter}
              onChange={(e) => {
                setCountryFilter(e.target.value);
                setPage(1);
              }}
              className="px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold text-slate-700 bg-white"
            >
              <option value="All">Country: All</option>
              <option value="Bangladesh">🇧🇩 Bangladesh</option>
              <option value="India">🇮🇳 India</option>
              <option value="Saudi Arabia">🇸🇦 Saudi Arabia</option>
              <option value="Singapore">🇸🇬 Singapore</option>
              <option value="Malaysia">🇲🇾 Malaysia</option>
            </select>

            <button
              onClick={handleExportCsv}
              className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl border border-slate-200 text-xs font-bold text-slate-700 hover:bg-slate-50 cursor-pointer"
            >
              <Download className="w-3.5 h-3.5" /> Export
            </button>
          </div>

          {/* Hosts Table */}
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold uppercase text-slate-400">
                  <th className="py-2.5 px-2">#</th>
                  <th className="py-2.5 px-2">Host</th>
                  <th className="py-2.5 px-2">Agency</th>
                  <th className="py-2.5 px-2">Country</th>
                  <th className="py-2.5 px-2">Status</th>
                  <th className="py-2.5 px-2">Level</th>
                  <th className="py-2.5 px-2">Earnings</th>
                  <th className="py-2.5 px-2">Performance</th>
                  <th className="py-2.5 px-2 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {paginatedHosts.map((h, idx) => (
                  <tr key={h.id} className="hover:bg-slate-50/70">
                    <td className="py-3 px-2 font-bold text-slate-400">
                      {(page - 1) * pageSize + idx + 1}
                    </td>
                    <td className="py-3 px-2">
                      <div className="flex items-center gap-2">
                        <span className="w-7 h-7 rounded-full bg-purple-100 text-[#7138F5] text-[10px] font-extrabold flex items-center justify-center shrink-0">
                          {h.initials}
                        </span>
                        <span className="font-bold text-[#17103D] flex items-center gap-1">
                          {h.name}
                          {h.kycVerified && (
                            <BadgeCheck className="w-3.5 h-3.5 text-blue-500 shrink-0" />
                          )}
                        </span>
                      </div>
                    </td>
                    <td className="py-3 px-2 text-slate-600 font-medium">{h.agency}</td>
                    <td className="py-3 px-2 text-slate-600">
                      {h.flag} {h.country}
                    </td>
                    <td className="py-3 px-2">
                      <span
                        className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[10px] font-bold ${
                          h.status === 'Active' || h.status === 'Online'
                            ? 'bg-emerald-50 text-emerald-700'
                            : h.status === 'Pending'
                            ? 'bg-amber-50 text-amber-700'
                            : 'bg-rose-50 text-rose-700'
                        }`}
                      >
                        <span
                          className={`w-1.5 h-1.5 rounded-full ${
                            h.status === 'Active' || h.status === 'Online'
                              ? 'bg-emerald-500'
                              : h.status === 'Pending'
                              ? 'bg-amber-500'
                              : 'bg-rose-500'
                          }`}
                        />
                        {h.status}
                      </span>
                    </td>
                    <td className="py-3 px-2">
                      <span
                        className={`px-2 py-0.5 rounded-full text-[10px] font-extrabold ${
                          h.level === 'SVIP'
                            ? 'bg-purple-100 text-[#7138F5]'
                            : h.level === 'VIP'
                            ? 'bg-amber-100 text-amber-700'
                            : 'bg-slate-100 text-slate-600'
                        }`}
                      >
                        {h.level}
                      </span>
                    </td>
                    <td className="py-3 px-2 font-extrabold text-[#17103D]">
                      ${h.earnings.toLocaleString()}
                    </td>
                    <td className="py-3 px-2">
                      <div className="flex items-end gap-0.5 h-4">
                        {[1, 2, 3, 4, 5].map((bar) => (
                          <span
                            key={bar}
                            style={{ height: `${bar * 20}%` }}
                            className={`w-1.5 rounded-xs ${
                              bar <= h.performance ? 'bg-emerald-500' : 'bg-slate-200'
                            }`}
                          />
                        ))}
                      </div>
                    </td>
                    <td className="py-3 px-2">
                      <div className="flex items-center justify-end gap-1">
                        <button
                          onClick={() => setSelectedHost(h)}
                          title="View & Verify KYC"
                          className="p-1.5 rounded-lg text-blue-600 hover:bg-blue-50 cursor-pointer"
                        >
                          <Eye className="w-3.5 h-3.5" />
                        </button>
                        <button
                          onClick={() => setShowCommissionModal(true)}
                          title="Edit Commission"
                          className="p-1.5 rounded-lg text-purple-600 hover:bg-purple-50 cursor-pointer"
                        >
                          <Edit3 className="w-3.5 h-3.5" />
                        </button>
                        <button
                          onClick={() => toggleSuspendHost(h)}
                          title={h.status === 'Suspended' ? 'Reactivate Host' : 'Suspend Host'}
                          className="p-1.5 rounded-lg text-rose-600 hover:bg-rose-50 cursor-pointer"
                        >
                          <Ban className="w-3.5 h-3.5" />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* Pagination */}
          <div className="flex items-center justify-between pt-2 border-t border-slate-100 text-xs text-slate-500">
            <span>
              Showing {(page - 1) * pageSize + 1}–{Math.min(page * pageSize, filteredHosts.length)} of{' '}
              {filteredHosts.length} hosts
            </span>
            <div className="flex items-center gap-1.5">
              <button
                disabled={page <= 1}
                onClick={() => setPage((p) => Math.max(1, p - 1))}
                className="p-1.5 rounded-lg border border-slate-200 disabled:opacity-40 cursor-pointer"
              >
                <ChevronLeft className="w-3.5 h-3.5" />
              </button>
              <span className="px-2.5 py-1 rounded-lg bg-[#7138F5] text-white font-bold">
                {page} / {totalPages}
              </span>
              <button
                disabled={page >= totalPages}
                onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
                className="p-1.5 rounded-lg border border-slate-200 disabled:opacity-40 cursor-pointer"
              >
                <ChevronRight className="w-3.5 h-3.5" />
              </button>
            </div>
          </div>
        </div>

        {/* Right 4 cols: Host Performance + Top Agencies */}
        <div className="xl:col-span-4 space-y-5">
          {/* Host Performance Card */}
          <div className="rounded-2xl p-5 text-white bg-gradient-to-br from-[#6D28D9] via-[#4C1D95] to-[#1E1B4B] shadow-lg space-y-4">
            <div className="flex items-center justify-between">
              <h2 className="text-base font-extrabold flex items-center gap-2">
                <Trophy className="w-4 h-4 text-amber-300" />
                Host Performance
              </h2>
              <span className="text-xs font-bold text-purple-200">Live</span>
            </div>

            <div className="flex items-center gap-4">
              {/* Circular Success Rate Ring */}
              <div className="relative w-24 h-24 rounded-full bg-gradient-to-tr from-emerald-400 via-cyan-400 to-purple-400 p-2 shrink-0 flex items-center justify-center">
                <div className="w-full h-full rounded-full bg-[#2E1065] flex flex-col items-center justify-center text-center">
                  <span className="text-lg font-black">92.5%</span>
                  <span className="text-[9px] text-purple-200">Success Rate</span>
                </div>
              </div>

              <div className="space-y-2 text-xs flex-1">
                <div>
                  <div className="text-purple-200 text-[10px]">Total Live Hours</div>
                  <div className="font-extrabold text-sm">
                    208,450 <span className="text-emerald-300 text-[10px]">↑ +18.7%</span>
                  </div>
                </div>
                <div>
                  <div className="text-purple-200 text-[10px]">Avg. Earnings / Hr</div>
                  <div className="font-extrabold text-sm">
                    $4.72 <span className="text-emerald-300 text-[10px]">↑ +12.3%</span>
                  </div>
                </div>
                <div>
                  <div className="text-purple-200 text-[10px]">Top Host</div>
                  <div className="font-extrabold text-amber-300">Riya_Queen ($12,450)</div>
                </div>
              </div>
            </div>
          </div>

          {/* Top Agencies Card */}
          <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
            <div className="flex items-center justify-between">
              <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
                <Building2 className="w-4 h-4 text-[#7138F5]" />
                Top Agencies
              </h2>
              <button
                onClick={() => setShowAddAgency(true)}
                className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
              >
                + Add →
              </button>
            </div>
            <div className="space-y-2">
              {TOP_AGENCIES.map((ag) => (
                <div
                  key={ag.rank}
                  className="flex items-center justify-between p-2 rounded-xl hover:bg-slate-50 text-xs"
                >
                  <div className="flex items-center gap-2">
                    <span className="w-5 font-extrabold text-slate-400">{ag.rank}</span>
                    <span>{ag.badge}</span>
                    <span className="font-bold text-[#17103D]">{ag.name}</span>
                  </div>
                  <div className="flex items-center gap-2">
                    <span className="font-extrabold text-[#17103D]">{ag.revenue}</span>
                    <span className="text-[11px] font-bold text-emerald-600">{ag.growth}</span>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>

      {/* Bottom 12-Col Grid: Host Applications + Agency Applications + Quick Actions */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Host Applications (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Send className="w-4 h-4 text-[#7138F5]" />
              Host Applications
            </h2>
            <span className="text-xs font-bold text-amber-600">
              {hostApps.filter((a) => a.status === 'Pending').length} Pending
            </span>
          </div>
          <div className="space-y-2.5">
            {hostApps.map((app) => (
              <div
                key={app.id}
                className="flex items-center justify-between gap-2 p-2.5 rounded-xl bg-slate-50/70 text-xs"
              >
                <div className="min-w-0">
                  <div className="font-bold text-[#17103D] truncate">
                    {app.flag} {app.name}
                  </div>
                  <div className="text-[10px] text-slate-400">{app.appliedAt}</div>
                </div>
                {app.status === 'Pending' ? (
                  <div className="flex items-center gap-1 shrink-0">
                    <button
                      onClick={() => handleAppDecision('host', app.id, 'Approved')}
                      title="Approve"
                      className="p-1.5 rounded-lg bg-emerald-100 text-emerald-700 hover:bg-emerald-200 cursor-pointer"
                    >
                      <Check className="w-3.5 h-3.5" />
                    </button>
                    <button
                      onClick={() => handleAppDecision('host', app.id, 'Rejected')}
                      title="Reject"
                      className="p-1.5 rounded-lg bg-rose-100 text-rose-700 hover:bg-rose-200 cursor-pointer"
                    >
                      <X className="w-3.5 h-3.5" />
                    </button>
                  </div>
                ) : (
                  <span
                    className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${
                      app.status === 'Approved'
                        ? 'bg-emerald-50 text-emerald-700'
                        : 'bg-rose-50 text-rose-700'
                    }`}
                  >
                    {app.status}
                  </span>
                )}
              </div>
            ))}
          </div>
        </div>

        {/* Agency Applications (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Building2 className="w-4 h-4 text-[#7138F5]" />
              Agency Applications
            </h2>
            <span className="text-xs font-bold text-amber-600">
              {agencyApps.filter((a) => a.status === 'Pending').length} Pending
            </span>
          </div>
          <div className="space-y-2.5">
            {agencyApps.map((app) => (
              <div
                key={app.id}
                className="flex items-center justify-between gap-2 p-2.5 rounded-xl bg-slate-50/70 text-xs"
              >
                <div className="min-w-0">
                  <div className="font-bold text-[#17103D] truncate">
                    {app.flag} {app.name}
                  </div>
                  <div className="text-[10px] text-slate-400">{app.appliedAt}</div>
                </div>
                {app.status === 'Pending' ? (
                  <div className="flex items-center gap-1 shrink-0">
                    <button
                      onClick={() => handleAppDecision('agency', app.id, 'Approved')}
                      title="Approve"
                      className="p-1.5 rounded-lg bg-emerald-100 text-emerald-700 hover:bg-emerald-200 cursor-pointer"
                    >
                      <Check className="w-3.5 h-3.5" />
                    </button>
                    <button
                      onClick={() => handleAppDecision('agency', app.id, 'Rejected')}
                      title="Reject"
                      className="p-1.5 rounded-lg bg-rose-100 text-rose-700 hover:bg-rose-200 cursor-pointer"
                    >
                      <X className="w-3.5 h-3.5" />
                    </button>
                  </div>
                ) : (
                  <span
                    className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${
                      app.status === 'Approved'
                        ? 'bg-emerald-50 text-emerald-700'
                        : 'bg-rose-50 text-rose-700'
                    }`}
                  >
                    {app.status}
                  </span>
                )}
              </div>
            ))}
          </div>
        </div>

        {/* Quick Actions (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Zap className="w-4 h-4 text-[#7138F5]" />
            Quick Actions
          </h2>
          <div className="grid grid-cols-2 sm:grid-cols-3 gap-2.5">
            <button
              onClick={() => setShowAddHost(true)}
              className="p-3 rounded-xl text-white bg-gradient-to-br from-[#8B5CF6] to-[#6D28D9] flex flex-col items-center gap-1 text-[11px] font-bold hover:opacity-95 cursor-pointer"
            >
              <UserPlus className="w-4 h-4" /> Add Host
            </button>
            <button
              onClick={() => setShowAddAgency(true)}
              className="p-3 rounded-xl text-white bg-gradient-to-br from-[#3B82F6] to-[#2563EB] flex flex-col items-center gap-1 text-[11px] font-bold hover:opacity-95 cursor-pointer"
            >
              <Building2 className="w-4 h-4" /> Add Agency
            </button>
            <button
              onClick={() => setShowCommissionModal(true)}
              className="p-3 rounded-xl text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] flex flex-col items-center gap-1 text-[11px] font-bold hover:opacity-95 cursor-pointer"
            >
              <Percent className="w-4 h-4" /> Set Commission
            </button>
            <button
              onClick={handleExportCsv}
              className="p-3 rounded-xl text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] flex flex-col items-center gap-1 text-[11px] font-bold hover:opacity-95 cursor-pointer"
            >
              <BarChart3 className="w-4 h-4" /> View Reports
            </button>
            <button
              onClick={() => notify('Broadcasted announcement to all active Hosts & Agencies.')}
              className="p-3 rounded-xl text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] flex flex-col items-center gap-1 text-[11px] font-bold hover:opacity-95 cursor-pointer"
            >
              <Bell className="w-4 h-4" /> Send Notice
            </button>
            <button
              onClick={handleExportCsv}
              className="p-3 rounded-xl text-white bg-gradient-to-br from-[#6366F1] to-[#4F46E5] flex flex-col items-center gap-1 text-[11px] font-bold hover:opacity-95 cursor-pointer"
            >
              <Download className="w-4 h-4" /> Export Data
            </button>
          </div>
        </div>
      </div>

      {/* Host Profile & KYC Verification Modal */}
      {selectedHost && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">
                Host Details &amp; KYC ({selectedHost.id})
              </h3>
              <button onClick={() => setSelectedHost(null)} className="text-slate-400 hover:text-slate-700 cursor-pointer">
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="grid grid-cols-2 gap-3 text-xs">
              <div className="p-3 rounded-xl bg-slate-50">
                <div className="text-slate-400">Host</div>
                <div className="font-bold text-[#17103D]">{selectedHost.name}</div>
              </div>
              <div className="p-3 rounded-xl bg-slate-50">
                <div className="text-slate-400">Agency</div>
                <div className="font-bold text-[#17103D]">{selectedHost.agency}</div>
              </div>
              <div className="p-3 rounded-xl bg-slate-50">
                <div className="text-slate-400">Earnings</div>
                <div className="font-bold text-emerald-600">${selectedHost.earnings.toLocaleString()}</div>
              </div>
              <div className="p-3 rounded-xl bg-slate-50">
                <div className="text-slate-400">KYC Status</div>
                <div className={`font-bold ${selectedHost.kycVerified ? 'text-blue-600' : 'text-amber-600'}`}>
                  {selectedHost.kycVerified ? '✓ Verified' : 'Pending KYC'}
                </div>
              </div>
            </div>
            <div className="flex justify-end gap-2 pt-2">
              {!selectedHost.kycVerified && (
                <button
                  onClick={() => verifyHostKyc(selectedHost)}
                  className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-blue-600 text-white text-xs font-bold cursor-pointer"
                >
                  <UserCheck className="w-3.5 h-3.5" /> Verify KYC
                </button>
              )}
              <button
                onClick={() => setSelectedHost(null)}
                className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold text-slate-600 cursor-pointer"
              >
                Close
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Add Host Modal */}
      {showAddHost && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <form onSubmit={handleCreateHost} className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">Add New Host</h3>
              <button type="button" onClick={() => setShowAddHost(false)} className="text-slate-400 cursor-pointer">
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="space-y-3 text-xs">
              <input
                required
                type="text"
                value={newHostForm.name}
                onChange={(e) => setNewHostForm((f) => ({ ...f, name: e.target.value }))}
                placeholder="Host Username (e.g. Dhaka_Voice)"
                className="w-full px-3 py-2 rounded-xl border border-slate-200"
              />
              <select
                value={newHostForm.agency}
                onChange={(e) => setNewHostForm((f) => ({ ...f, agency: e.target.value }))}
                className="w-full px-3 py-2 rounded-xl border border-slate-200 bg-white"
              >
                <option>Dream Agency</option>
                <option>Game Zone</option>
                <option>Star Agency</option>
                <option>Bangla Agency</option>
                <option>Love Agency</option>
              </select>
              <select
                value={newHostForm.country}
                onChange={(e) => setNewHostForm((f) => ({ ...f, country: e.target.value }))}
                className="w-full px-3 py-2 rounded-xl border border-slate-200 bg-white"
              >
                <option>Bangladesh</option>
                <option>India</option>
                <option>Saudi Arabia</option>
                <option>Singapore</option>
                <option>Malaysia</option>
              </select>
            </div>
            <div className="flex justify-end gap-2">
              <button type="button" onClick={() => setShowAddHost(false)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Cancel</button>
              <button type="submit" className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer">Add Host</button>
            </div>
          </form>
        </div>
      )}

      {/* Add Agency Modal */}
      {showAddAgency && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <form
            onSubmit={(e) => {
              e.preventDefault();
              if (!newAgencyName.trim()) return;
              notify(`Created new agency "${newAgencyName.trim()}".`);
              setNewAgencyName('');
              setShowAddAgency(false);
            }}
            className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4"
          >
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">Add New Agency</h3>
              <button type="button" onClick={() => setShowAddAgency(false)} className="text-slate-400 cursor-pointer">
                <X className="w-4 h-4" />
              </button>
            </div>
            <input
              required
              type="text"
              value={newAgencyName}
              onChange={(e) => setNewAgencyName(e.target.value)}
              placeholder="Agency Name (e.g. Royal Audio Agency)"
              className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
            />
            <div className="flex justify-end gap-2">
              <button type="button" onClick={() => setShowAddAgency(false)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Cancel</button>
              <button type="submit" className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer">Create Agency</button>
            </div>
          </form>
        </div>
      )}

      {/* Commission Settings Modal */}
      {showCommissionModal && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">Commission Settings</h3>
              <button onClick={() => setShowCommissionModal(false)} className="text-slate-400 cursor-pointer">
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="space-y-3 text-xs">
              <div className="flex items-center justify-between">
                <span className="font-bold text-slate-700">Host Commission (%)</span>
                <input
                  type="number"
                  min={10}
                  max={80}
                  value={commissionConfig.defaultHostShare}
                  onChange={(e) => setCommissionConfig((c) => ({ ...c, defaultHostShare: Number(e.target.value) }))}
                  className="w-20 px-3 py-1.5 rounded-xl border border-slate-200 text-right font-bold"
                />
              </div>
              <div className="flex items-center justify-between">
                <span className="font-bold text-slate-700">Agency Commission (%)</span>
                <input
                  type="number"
                  min={5}
                  max={40}
                  value={commissionConfig.defaultAgencyShare}
                  onChange={(e) => setCommissionConfig((c) => ({ ...c, defaultAgencyShare: Number(e.target.value) }))}
                  className="w-20 px-3 py-1.5 rounded-xl border border-slate-200 text-right font-bold"
                />
              </div>
              <div className="flex items-center justify-between">
                <span className="font-bold text-slate-700">SVIP Bonus Share (%)</span>
                <input
                  type="number"
                  min={0}
                  max={20}
                  value={commissionConfig.svipBonusShare}
                  onChange={(e) => setCommissionConfig((c) => ({ ...c, svipBonusShare: Number(e.target.value) }))}
                  className="w-20 px-3 py-1.5 rounded-xl border border-slate-200 text-right font-bold"
                />
              </div>
            </div>
            <div className="flex justify-end gap-2">
              <button
                onClick={() => {
                  setShowCommissionModal(false);
                  notify('Saved versioned Host & Agency Commission Rules.');
                }}
                className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer"
              >
                Save Rules
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
