import { useMemo, useState } from 'react';
import {
  ChevronLeft,
  ChevronRight,
  Coins,
  Edit3,
  Eye,
  Flag,
  Globe,
  Home,
  Languages,
  MapPin,
  Plus,
  Save,
  Search,
  Settings,
  Trash2,
  X,
} from 'lucide-react';

interface CountryRow {
  id: number;
  flag: string;
  name: string;
  region: string;
  currency: string;
  language: string;
  status: 'Active' | 'Inactive';
  diamondRate: string;
  gateway: string;
}

const INITIAL_COUNTRIES: CountryRow[] = [
  { id: 1, flag: '🇺🇸', name: 'United States', region: 'North America', currency: 'USD', language: 'English', status: 'Active', diamondRate: '$0.99 / 100 💎', gateway: 'Google Play / Cards (Disabled)' },
  { id: 2, flag: '🇧🇩', name: 'Bangladesh', region: 'Asia', currency: 'BDT', language: 'Bangla', status: 'Active', diamondRate: '৳115 / 100 💎', gateway: 'Google Play / bKash (Disabled)' },
  { id: 3, flag: '🇮🇳', name: 'India', region: 'Asia', currency: 'INR', language: 'Hindi', status: 'Active', diamondRate: '₹85 / 100 💎', gateway: 'Google Play / UPI (Disabled)' },
  { id: 4, flag: '🇬🇧', name: 'United Kingdom', region: 'Europe', currency: 'GBP', language: 'English', status: 'Active', diamondRate: '£0.79 / 100 💎', gateway: 'Google Play / Cards (Disabled)' },
  { id: 5, flag: '🇨🇦', name: 'Canada', region: 'North America', currency: 'CAD', language: 'English', status: 'Active', diamondRate: 'C$1.35 / 100 💎', gateway: 'Google Play / Cards (Disabled)' },
  { id: 6, flag: '🇸🇦', name: 'Saudi Arabia', region: 'Asia', currency: 'SAR', language: 'Arabic', status: 'Active', diamondRate: 'SAR 3.75 / 100 💎', gateway: 'Google Play (Ready)' },
  { id: 7, flag: '🇳🇬', name: 'Nigeria', region: 'Africa', currency: 'NGN', language: 'English', status: 'Active', diamondRate: '₦1,550 / 100 💎', gateway: 'Google Play (Ready)' },
];

const WORLD_REGIONS = [
  { name: 'North America', count: '35 Countries', share: '18.0%', color: '#0EA5E9' },
  { name: 'Europe', count: '44 Countries', share: '22.6%', color: '#8B5CF6' },
  { name: 'Asia', count: '48 Countries', share: '24.6%', color: '#F59E0B' },
  { name: 'Africa', count: '54 Countries', share: '27.7%', color: '#EC4899' },
  { name: 'South America', count: '12 Countries', share: '6.2%', color: '#22C55E' },
  { name: 'Oceania', count: '7 Countries', share: '3.6%', color: '#14B8A6' },
];

const INITIAL_LANGUAGES = [
  { id: 1, flag: '🇬🇧', name: 'English', code: 'en', active: true },
  { id: 2, flag: '🇧🇩', name: 'Bengali', code: 'bn', active: true },
  { id: 3, flag: '🇮🇳', name: 'Hindi', code: 'hi', active: true },
  { id: 4, flag: '🇸🇦', name: 'Arabic', code: 'ar', active: true },
  { id: 5, flag: '🇨🇳', name: 'Chinese', code: 'zh', active: true },
];

const INITIAL_CURRENCIES = [
  { id: 1, flag: '🇺🇸', name: 'United States Dollar', symbol: 'USD', active: true },
  { id: 2, flag: '🇧🇩', name: 'Bangladeshi Taka', symbol: 'BDT', active: true },
  { id: 3, flag: '🇮🇳', name: 'Indian Rupee', symbol: 'INR', active: true },
  { id: 4, flag: '🇪🇺', name: 'Euro', symbol: 'EUR', active: true },
  { id: 5, flag: '🇬🇧', name: 'British Pound', symbol: 'GBP', active: true },
];

export function CountryLocalizationModule() {
  const [countries, setCountries] = useState<CountryRow[]>(INITIAL_COUNTRIES);
  const [languages, setLanguages] = useState(INITIAL_LANGUAGES);
  const [currencies, setCurrencies] = useState(INITIAL_CURRENCIES);

  // Filters & Pagination
  const [search, setSearch] = useState('');
  const [regionFilter, setRegionFilter] = useState('All');
  const [statusFilter, setStatusFilter] = useState('All');
  const [page, setPage] = useState(1);
  const pageSize = 5;

  // Localization Settings
  const [locTab, setLocTab] = useState<'General' | 'Date & Time' | 'Number Format' | 'Text Options'>('General');
  const [locSettings, setLocSettings] = useState({
    defaultCountry: 'Bangladesh',
    defaultLanguage: 'English',
    defaultCurrency: 'BDT',
    defaultTimezone: 'UTC+6 (Dhaka)',
    dateFormat: 'DD/MM/YYYY',
    timeFormat: '12-hour (AM/PM)',
    numberSeparator: '1,234.56',
    rtlSupport: true,
    autoDetectLocale: true,
  });

  // Modals & Toast
  const [toast, setToast] = useState<string | null>(null);
  const [inspectCountry, setInspectCountry] = useState<CountryRow | null>(null);
  const [showAddCountry, setShowAddCountry] = useState(false);
  const [countryForm, setCountryForm] = useState({
    name: '',
    flag: '🇵🇰',
    region: 'Asia',
    currency: 'PKR',
    language: 'Urdu',
  });

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 4000);
  };

  const filteredCountries = useMemo(() => {
    return countries.filter((c) => {
      const q = search.trim().toLowerCase();
      if (q && !c.name.toLowerCase().includes(q) && !c.currency.toLowerCase().includes(q)) return false;
      if (regionFilter !== 'All' && c.region !== regionFilter) return false;
      if (statusFilter !== 'All' && c.status !== statusFilter) return false;
      return true;
    });
  }, [countries, search, regionFilter, statusFilter]);

  const totalPages = Math.max(1, Math.ceil(filteredCountries.length / pageSize));
  const paginatedCountries = filteredCountries.slice((page - 1) * pageSize, page * pageSize);

  const handleAddCountry = (e: React.FormEvent) => {
    e.preventDefault();
    if (!countryForm.name.trim()) return;
    const item: CountryRow = {
      id: countries.length + 1,
      flag: countryForm.flag || '🌍',
      name: countryForm.name.trim(),
      region: countryForm.region,
      currency: countryForm.currency.toUpperCase(),
      language: countryForm.language,
      status: 'Active',
      diamondRate: 'Standard Tier',
      gateway: 'Google Play (Ready)',
    };
    setCountries((prev) => [item, ...prev]);
    setCountryForm({ name: '', flag: '🇵🇰', region: 'Asia', currency: 'PKR', language: 'Urdu' });
    setShowAddCountry(false);
    notify(`Added country "${item.name}" (${item.currency}).`);
  };

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#6D28D9] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <Globe className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Country &amp; Localization Management
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Manage countries, languages, currency and regional settings.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">Country &amp; Localization Management</span>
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
        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#06B6D4] to-[#2563EB] shadow-md shadow-blue-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-cyan-100">Total Countries</span>
            <Globe className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">195</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +0.0%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Total Languages</span>
            <Languages className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">42</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +2.4%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#8B5CF6] to-[#6D28D9] shadow-md shadow-purple-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-purple-100">Total Currencies</span>
            <Coins className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">180</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +1.9%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">Total Regions</span>
            <Flag className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">8</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +0.0%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] shadow-md shadow-pink-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-pink-100">Regional Admins</span>
            <MapPin className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">24</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +4.3%
          </div>
        </div>
      </div>

      {/* Row 1: Country Management (7 cols) + World Regions (5 cols) */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Country Management (7 cols) */}
        <div className="xl:col-span-7 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Flag className="w-4 h-4 text-[#7138F5]" />
              Country Management
            </h2>
            <button
              onClick={() => setShowAddCountry(true)}
              className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] cursor-pointer"
            >
              <Plus className="w-3.5 h-3.5" /> Add Country
            </button>
          </div>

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
                placeholder="Search country..."
                className="w-full pl-8 pr-3 py-2 rounded-xl border border-slate-200 text-xs focus:outline-none focus:border-[#7138F5]"
              />
            </div>
            <select
              value={regionFilter}
              onChange={(e) => {
                setRegionFilter(e.target.value);
                setPage(1);
              }}
              className="px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold bg-white"
            >
              <option value="All">All Regions</option>
              {WORLD_REGIONS.map((r) => (
                <option key={r.name} value={r.name}>{r.name}</option>
              ))}
            </select>
            <select
              value={statusFilter}
              onChange={(e) => {
                setStatusFilter(e.target.value);
                setPage(1);
              }}
              className="px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold bg-white"
            >
              <option value="All">All Status</option>
              <option value="Active">Active</option>
              <option value="Inactive">Inactive</option>
            </select>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">#</th>
                  <th className="py-2">Country</th>
                  <th className="py-2">Region</th>
                  <th className="py-2">Currency</th>
                  <th className="py-2">Language</th>
                  <th className="py-2">Status</th>
                  <th className="py-2 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {paginatedCountries.map((c, idx) => (
                  <tr key={c.id} className="hover:bg-slate-50/70">
                    <td className="py-2.5 font-bold text-slate-400">{(page - 1) * pageSize + idx + 1}</td>
                    <td className="py-2.5 font-bold text-[#17103D]">
                      <span className="mr-1.5">{c.flag}</span>
                      {c.name}
                    </td>
                    <td className="py-2.5 text-slate-600">{c.region}</td>
                    <td className="py-2.5 font-bold text-slate-700">{c.currency}</td>
                    <td className="py-2.5 text-slate-600">{c.language}</td>
                    <td className="py-2.5">
                      <span className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${c.status === 'Active' ? 'bg-emerald-50 text-emerald-700' : 'bg-rose-50 text-rose-700'}`}>
                        ● {c.status}
                      </span>
                    </td>
                    <td className="py-2.5 text-right">
                      <div className="inline-flex items-center gap-1">
                        <button onClick={() => setInspectCountry(c)} title="Pricing & Gateways" className="p-1 rounded-md text-blue-600 hover:bg-blue-50 cursor-pointer">
                          <Eye className="w-3.5 h-3.5" />
                        </button>
                        <button
                          onClick={() => {
                            setCountries((prev) =>
                              prev.map((x) =>
                                x.id === c.id ? { ...x, status: x.status === 'Active' ? 'Inactive' : 'Active' } : x
                              )
                            );
                            notify(`Toggled ${c.name} availability.`);
                          }}
                          title="Toggle Active/Inactive"
                          className="p-1 rounded-md text-purple-600 hover:bg-purple-50 cursor-pointer"
                        >
                          <Edit3 className="w-3.5 h-3.5" />
                        </button>
                        <button
                          onClick={() => {
                            setCountries((prev) => prev.filter((x) => x.id !== c.id));
                            notify(`Removed ${c.name} from list.`);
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

          <div className="flex items-center justify-between pt-2 border-t border-slate-100 text-xs text-slate-500">
            <span>Showing {(page - 1) * pageSize + 1}–{Math.min(page * pageSize, filteredCountries.length)} of {filteredCountries.length}</span>
            <div className="flex items-center gap-1.5">
              <button disabled={page <= 1} onClick={() => setPage((p) => Math.max(1, p - 1))} className="p-1 rounded-lg border border-slate-200 disabled:opacity-40 cursor-pointer">
                <ChevronLeft className="w-3.5 h-3.5" />
              </button>
              <span className="px-2.5 py-0.5 rounded-lg bg-[#7138F5] text-white font-bold">{page} / {totalPages}</span>
              <button disabled={page >= totalPages} onClick={() => setPage((p) => Math.min(totalPages, p + 1))} className="p-1 rounded-lg border border-slate-200 disabled:opacity-40 cursor-pointer">
                <ChevronRight className="w-3.5 h-3.5" />
              </button>
            </div>
          </div>
        </div>

        {/* World Regions (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-4">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Globe className="w-4 h-4 text-[#7138F5]" />
              World Regions
            </h2>
            {regionFilter !== 'All' && (
              <button onClick={() => setRegionFilter('All')} className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer">
                Reset Filter
              </button>
            )}
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 items-center">
            {/* Stylized World Regions Map Graphic */}
            <div className="rounded-2xl bg-slate-50 border border-slate-200/70 p-3 flex items-center justify-center">
              <svg viewBox="0 0 280 160" className="w-full h-36">
                {/* North America */}
                <path d="M22,28 Q45,15 80,25 L88,52 Q65,68 42,64 Z" fill="#0EA5E9" opacity="0.9" />
                {/* South America */}
                <path d="M62,74 Q82,78 90,104 L76,142 Q58,128 56,96 Z" fill="#22C55E" opacity="0.9" />
                {/* Europe */}
                <path d="M120,24 Q148,18 162,36 L152,58 Q128,56 118,42 Z" fill="#8B5CF6" opacity="0.9" />
                {/* Africa */}
                <path d="M122,64 Q152,60 168,84 L154,132 Q130,126 118,90 Z" fill="#EC4899" opacity="0.9" />
                {/* Asia */}
                <path d="M164,22 Q218,16 254,48 L236,86 Q192,88 168,62 Z" fill="#F59E0B" opacity="0.9" />
                {/* Oceania */}
                <path d="M214,104 Q244,102 254,122 L236,136 Q216,132 210,118 Z" fill="#14B8A6" opacity="0.9" />
              </svg>
            </div>

            <div className="space-y-2 text-xs">
              {WORLD_REGIONS.map((r) => (
                <button
                  key={r.name}
                  onClick={() => {
                    setRegionFilter(regionFilter === r.name ? 'All' : r.name);
                    setPage(1);
                  }}
                  className={`w-full flex items-center justify-between p-1.5 rounded-lg transition cursor-pointer ${
                    regionFilter === r.name ? 'bg-purple-50 ring-1 ring-[#7138F5]' : 'hover:bg-slate-50'
                  }`}
                >
                  <div className="flex items-center gap-2 text-left">
                    <span className="w-2.5 h-2.5 rounded-full shrink-0" style={{ backgroundColor: r.color }} />
                    <div>
                      <div className="font-bold text-[#17103D]">{r.name}</div>
                      <div className="text-[10px] text-slate-400">({r.count})</div>
                    </div>
                  </div>
                  <span className="font-extrabold text-[#17103D]">{r.share}</span>
                </button>
              ))}
            </div>
          </div>
        </div>
      </div>

      {/* Row 2: Language Management + Currency Management + Localization Settings */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Language Management (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Languages className="w-4 h-4 text-[#7138F5]" />
            Language Management
          </h2>
          <table className="w-full text-left border-collapse text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                <th className="py-2">Language</th>
                <th className="py-2">Code</th>
                <th className="py-2 text-right">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {languages.map((lang) => (
                <tr key={lang.id}>
                  <td className="py-2.5 font-bold text-[#17103D]">{lang.flag} {lang.name}</td>
                  <td className="py-2.5 font-mono text-slate-500">{lang.code}</td>
                  <td className="py-2.5 text-right">
                    <button
                      onClick={() => {
                        setLanguages((prev) => prev.map((l) => (l.id === lang.id ? { ...l, active: !l.active } : l)));
                        notify(`Updated ${lang.name} language status.`);
                      }}
                      className={`px-2.5 py-0.5 rounded-full text-[10px] font-bold cursor-pointer ${
                        lang.active ? 'bg-emerald-50 text-emerald-700' : 'bg-slate-100 text-slate-500'
                      }`}
                    >
                      ● {lang.active ? 'Active' : 'Disabled'}
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* Currency Management (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Coins className="w-4 h-4 text-[#7138F5]" />
            Currency Management
          </h2>
          <table className="w-full text-left border-collapse text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                <th className="py-2">Currency</th>
                <th className="py-2">Symbol</th>
                <th className="py-2 text-right">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {currencies.map((cur) => (
                <tr key={cur.id}>
                  <td className="py-2.5 font-bold text-[#17103D]">{cur.flag} {cur.name}</td>
                  <td className="py-2.5 font-bold text-slate-600">{cur.symbol}</td>
                  <td className="py-2.5 text-right">
                    <button
                      onClick={() => {
                        setCurrencies((prev) => prev.map((c) => (c.id === cur.id ? { ...c, active: !c.active } : c)));
                        notify(`Updated ${cur.symbol} currency status.`);
                      }}
                      className={`px-2.5 py-0.5 rounded-full text-[10px] font-bold cursor-pointer ${
                        cur.active ? 'bg-emerald-50 text-emerald-700' : 'bg-slate-100 text-slate-500'
                      }`}
                    >
                      ● {cur.active ? 'Active' : 'Disabled'}
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* Localization Settings (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between space-y-3">
          <div className="space-y-3">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Settings className="w-4 h-4 text-[#7138F5]" />
              Localization Settings
            </h2>

            <div className="flex items-center gap-1 flex-wrap bg-slate-100 p-1 rounded-xl">
              {(['General', 'Date & Time', 'Number Format', 'Text Options'] as const).map((t) => (
                <button
                  key={t}
                  onClick={() => setLocTab(t)}
                  className={`px-2 py-1 rounded-lg text-[10px] font-bold cursor-pointer ${
                    locTab === t ? 'bg-[#7138F5] text-white' : 'text-slate-600'
                  }`}
                >
                  {t}
                </button>
              ))}
            </div>

            {locTab === 'General' && (
              <div className="space-y-2 text-xs">
                <div className="flex items-center justify-between">
                  <span className="font-semibold text-slate-600">Default Country</span>
                  <select value={locSettings.defaultCountry} onChange={(e) => setLocSettings((s) => ({ ...s, defaultCountry: e.target.value }))} className="w-40 px-2.5 py-1.5 rounded-lg border border-slate-200 bg-white font-semibold">
                    <option>Bangladesh</option>
                    <option>United States</option>
                    <option>India</option>
                  </select>
                </div>
                <div className="flex items-center justify-between">
                  <span className="font-semibold text-slate-600">Default Language</span>
                  <select value={locSettings.defaultLanguage} onChange={(e) => setLocSettings((s) => ({ ...s, defaultLanguage: e.target.value }))} className="w-40 px-2.5 py-1.5 rounded-lg border border-slate-200 bg-white font-semibold">
                    <option>English</option>
                    <option>Bengali</option>
                    <option>Hindi</option>
                  </select>
                </div>
                <div className="flex items-center justify-between">
                  <span className="font-semibold text-slate-600">Default Currency</span>
                  <select value={locSettings.defaultCurrency} onChange={(e) => setLocSettings((s) => ({ ...s, defaultCurrency: e.target.value }))} className="w-40 px-2.5 py-1.5 rounded-lg border border-slate-200 bg-white font-semibold">
                    <option>BDT</option>
                    <option>USD</option>
                    <option>INR</option>
                  </select>
                </div>
                <div className="flex items-center justify-between">
                  <span className="font-semibold text-slate-600">Default Timezone</span>
                  <select value={locSettings.defaultTimezone} onChange={(e) => setLocSettings((s) => ({ ...s, defaultTimezone: e.target.value }))} className="w-40 px-2.5 py-1.5 rounded-lg border border-slate-200 bg-white font-semibold">
                    <option>UTC+6 (Dhaka)</option>
                    <option>UTC-5 (New York)</option>
                    <option>UTC+5:30 (Kolkata)</option>
                  </select>
                </div>
              </div>
            )}

            {locTab === 'Date & Time' && (
              <div className="space-y-2 text-xs">
                <div className="flex items-center justify-between">
                  <span className="font-semibold text-slate-600">Date Format</span>
                  <select value={locSettings.dateFormat} onChange={(e) => setLocSettings((s) => ({ ...s, dateFormat: e.target.value }))} className="w-40 px-2.5 py-1.5 rounded-lg border border-slate-200 bg-white font-semibold">
                    <option>DD/MM/YYYY</option>
                    <option>MM/DD/YYYY</option>
                    <option>YYYY-MM-DD</option>
                  </select>
                </div>
                <div className="flex items-center justify-between">
                  <span className="font-semibold text-slate-600">Time Format</span>
                  <select value={locSettings.timeFormat} onChange={(e) => setLocSettings((s) => ({ ...s, timeFormat: e.target.value }))} className="w-40 px-2.5 py-1.5 rounded-lg border border-slate-200 bg-white font-semibold">
                    <option>12-hour (AM/PM)</option>
                    <option>24-hour</option>
                  </select>
                </div>
              </div>
            )}

            {locTab === 'Number Format' && (
              <div className="space-y-2 text-xs">
                <div className="flex items-center justify-between">
                  <span className="font-semibold text-slate-600">Decimal &amp; Thousands</span>
                  <select value={locSettings.numberSeparator} onChange={(e) => setLocSettings((s) => ({ ...s, numberSeparator: e.target.value }))} className="w-40 px-2.5 py-1.5 rounded-lg border border-slate-200 bg-white font-semibold">
                    <option>1,234.56</option>
                    <option>1.234,56</option>
                  </select>
                </div>
              </div>
            )}

            {locTab === 'Text Options' && (
              <div className="space-y-2.5 text-xs">
                <label className="flex items-center justify-between cursor-pointer">
                  <span className="font-semibold text-slate-600">Enable RTL (Arabic / Urdu)</span>
                  <input type="checkbox" checked={locSettings.rtlSupport} onChange={(e) => setLocSettings((s) => ({ ...s, rtlSupport: e.target.checked }))} className="accent-[#7138F5]" />
                </label>
                <label className="flex items-center justify-between cursor-pointer">
                  <span className="font-semibold text-slate-600">Auto-detect User Locale</span>
                  <input type="checkbox" checked={locSettings.autoDetectLocale} onChange={(e) => setLocSettings((s) => ({ ...s, autoDetectLocale: e.target.checked }))} className="accent-[#7138F5]" />
                </label>
              </div>
            )}
          </div>

          <button
            onClick={() => notify('Saved Global Localization & Regional Settings.')}
            className="w-full py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] flex items-center justify-center gap-1.5 cursor-pointer"
          >
            <Save className="w-3.5 h-3.5" /> Save Settings
          </button>
        </div>
      </div>

      {/* Country Pricing & Gateway Details Modal */}
      {inspectCountry && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">
                {inspectCountry.flag} {inspectCountry.name} — Regional Config
              </h3>
              <button onClick={() => setInspectCountry(null)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <div className="grid grid-cols-2 gap-3 text-xs">
              <div className="p-3 rounded-xl bg-slate-50"><div className="text-slate-400">Currency</div><div className="font-bold">{inspectCountry.currency}</div></div>
              <div className="p-3 rounded-xl bg-slate-50"><div className="text-slate-400">Diamond Rate</div><div className="font-bold text-[#7138F5]">{inspectCountry.diamondRate}</div></div>
              <div className="p-3 rounded-xl bg-slate-50 col-span-2"><div className="text-slate-400">Local Payment Gateway</div><div className="font-bold">{inspectCountry.gateway}</div></div>
            </div>
            <div className="flex justify-end">
              <button onClick={() => setInspectCountry(null)} className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer">Close</button>
            </div>
          </div>
        </div>
      )}

      {/* Add Country Modal */}
      {showAddCountry && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <form onSubmit={handleAddCountry} className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">Add Supported Country</h3>
              <button type="button" onClick={() => setShowAddCountry(false)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <div className="grid grid-cols-2 gap-3 text-xs">
              <input required type="text" value={countryForm.name} onChange={(e) => setCountryForm((f) => ({ ...f, name: e.target.value }))} placeholder="Country Name" className="px-3 py-2 rounded-xl border border-slate-200" />
              <input type="text" value={countryForm.flag} onChange={(e) => setCountryForm((f) => ({ ...f, flag: e.target.value }))} placeholder="Flag Emoji" className="px-3 py-2 rounded-xl border border-slate-200" />
              <input required type="text" value={countryForm.currency} onChange={(e) => setCountryForm((f) => ({ ...f, currency: e.target.value }))} placeholder="Currency (e.g. PKR)" className="px-3 py-2 rounded-xl border border-slate-200" />
              <input required type="text" value={countryForm.language} onChange={(e) => setCountryForm((f) => ({ ...f, language: e.target.value }))} placeholder="Language (e.g. Urdu)" className="px-3 py-2 rounded-xl border border-slate-200" />
            </div>
            <div className="flex justify-end gap-2">
              <button type="button" onClick={() => setShowAddCountry(false)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Cancel</button>
              <button type="submit" className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer">Add Country</button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
}
