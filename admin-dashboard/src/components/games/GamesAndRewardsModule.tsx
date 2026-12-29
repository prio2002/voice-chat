import { useState } from 'react';
import {
  BarChart3,
  Check,
  Crown,
  Download,
  Eye,
  Gamepad2,
  Gift,
  Home,
  Plus,
  Settings,
  Star,
  Swords,
  Trophy,
  Users,
  X,
} from 'lucide-react';
import {
  CartesianGrid,
  Line,
  LineChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';

interface LiveSession {
  id: number;
  gameType: string;
  emoji: string;
  players: number;
  entryFee: number;
  prizePool: string;
  status: 'Live' | 'Paused';
}

interface TournamentItem {
  id: string;
  name: string;
  prizePool: number;
  entryFee: number;
  startsAt: string;
  participants: number;
  theme: string;
  emoji: string;
}

const INITIAL_SESSIONS: LiveSession[] = [
  { id: 1, gameType: 'Ludo', emoji: '🎲', players: 2340, entryFee: 50, prizePool: '500 Diamonds', status: 'Live' },
  { id: 2, gameType: '1 vs 1', emoji: '⚔️', players: 1240, entryFee: 25, prizePool: '200 Diamonds', status: 'Live' },
  { id: 3, gameType: 'Tournament', emoji: '🏆', players: 890, entryFee: 100, prizePool: '1,000 Diamonds', status: 'Live' },
  { id: 4, gameType: 'Multiplayer', emoji: '👥', players: 720, entryFee: 30, prizePool: '300 Diamonds', status: 'Live' },
  { id: 5, gameType: 'Ludo League', emoji: '🎯', players: 520, entryFee: 80, prizePool: '800 Diamonds', status: 'Live' },
];

const INITIAL_TOURNAMENTS: TournamentItem[] = [
  {
    id: 'TRN-01',
    name: 'Ludo Championship',
    prizePool: 1000,
    entryFee: 50,
    startsAt: 'Dec 30, 2026',
    participants: 428,
    theme: 'from-purple-50 to-indigo-100/70 border-purple-200',
    emoji: '👑',
  },
  {
    id: 'TRN-02',
    name: '1v1 Battle Cup',
    prizePool: 500,
    entryFee: 25,
    startsAt: 'Dec 30, 2026',
    participants: 312,
    theme: 'from-sky-50 to-blue-100/70 border-blue-200',
    emoji: '⚔️',
  },
  {
    id: 'TRN-03',
    name: 'Multiplayer Cup',
    prizePool: 750,
    entryFee: 40,
    startsAt: 'Jan 2, 2027',
    participants: 264,
    theme: 'from-amber-50 to-orange-100/70 border-amber-200',
    emoji: '👥',
  },
];

const RECENT_MATCHES = [
  { id: 1, game: 'Ludo', emoji: '🎲', winner: 'Riya_Queen', prize: 50, time: '2m ago' },
  { id: 2, game: '1v1', emoji: '⚔️', winner: 'Gaming_Boy', prize: 100, time: '3m ago' },
  { id: 3, game: 'Multiplayer', emoji: '👥', winner: 'Sweet_Dream', prize: 200, time: '5m ago' },
  { id: 4, game: 'Ludo', emoji: '🎲', winner: 'Bangla_Boss', prize: 50, time: '7m ago' },
  { id: 5, game: 'Tournament', emoji: '🏆', winner: 'Cute_Pakhi', prize: 500, time: '10m ago' },
];

const ANALYTICS_DATA = {
  played: [
    { month: 'Jan', ludo: 740, oneVOne: 410, multi: 280 },
    { month: 'Feb', ludo: 910, oneVOne: 560, multi: 430 },
    { month: 'Mar', ludo: 1050, oneVOne: 710, multi: 550 },
    { month: 'Apr', ludo: 1180, oneVOne: 750, multi: 490 },
    { month: 'May', ludo: 1380, oneVOne: 940, multi: 830 },
    { month: 'Jun', ludo: 1560, oneVOne: 1090, multi: 950 },
  ],
  revenue: [
    { month: 'Jan', ludo: 6200, oneVOne: 4100, multi: 2900 },
    { month: 'Feb', ludo: 7400, oneVOne: 5200, multi: 3600 },
    { month: 'Mar', ludo: 8900, oneVOne: 6100, multi: 4400 },
    { month: 'Apr', ludo: 9800, oneVOne: 6900, multi: 5100 },
    { month: 'May', ludo: 11200, oneVOne: 7900, multi: 5800 },
    { month: 'Jun', ludo: 12450, oneVOne: 8760, multi: 6340 },
  ],
  users: [
    { month: 'Jan', ludo: 320, oneVOne: 210, multi: 150 },
    { month: 'Feb', ludo: 410, oneVOne: 270, multi: 195 },
    { month: 'Mar', ludo: 490, oneVOne: 330, multi: 240 },
    { month: 'Apr', ludo: 540, oneVOne: 380, multi: 275 },
    { month: 'May', ludo: 630, oneVOne: 440, multi: 320 },
    { month: 'Jun', ludo: 720, oneVOne: 510, multi: 390 },
  ],
};

const GAME_REPORTS = [
  { gameType: 'Ludo', emoji: '🎲', played: '856,420', revenue: '$12,450', growth: '+18.5%' },
  { gameType: '1v1', emoji: '⚔️', played: '542,180', revenue: '$8,760', growth: '+16.2%' },
  { gameType: 'Multiplayer', emoji: '👥', played: '348,720', revenue: '$6,340', growth: '+14.8%' },
];

export function GamesAndRewardsModule() {
  const [sessions] = useState<LiveSession[]>(INITIAL_SESSIONS);
  const [tournaments, setTournaments] = useState<TournamentItem[]>(INITIAL_TOURNAMENTS);
  const [analyticsTab, setAnalyticsTab] = useState<'played' | 'revenue' | 'users'>('played');
  const [reportPeriod, setReportPeriod] = useState('This Month');
  const [toast, setToast] = useState<string | null>(null);

  // Game Settings Toggles
  const [settings, setSettings] = useState({
    ludo: true,
    oneVOne: true,
    multiplayer: true,
    tournament: true,
    rewards: true,
  });

  // Rewards state
  const [rewards, setRewards] = useState([
    { id: 'win', title: 'Win Reward', diamonds: 50, emoji: '💎', bg: 'bg-blue-50 border-blue-100' },
    { id: 'rank', title: 'Rank Reward', diamonds: 100, emoji: '👑', bg: 'bg-amber-50 border-amber-100' },
    { id: 'daily', title: 'Daily Login', diamonds: 20, emoji: '🎁', bg: 'bg-sky-50 border-sky-100' },
    { id: 'tourney', title: 'Tournament', diamonds: 500, emoji: '🏆', bg: 'bg-rose-50 border-rose-100' },
  ]);

  // Modals
  const [inspectSession, setInspectSession] = useState<LiveSession | null>(null);
  const [showCreateTournament, setShowCreateTournament] = useState(false);
  const [showRewardsModal, setShowRewardsModal] = useState(false);
  const [tourneyForm, setTourneyForm] = useState({
    name: '',
    prizePool: 1000,
    entryFee: 50,
    startsAt: 'Jan 5, 2027',
  });

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 4000);
  };

  const handleCreateTournament = (e: React.FormEvent) => {
    e.preventDefault();
    if (!tourneyForm.name.trim()) return;
    const newItem: TournamentItem = {
      id: `TRN-0${tournaments.length + 1}`,
      name: tourneyForm.name.trim(),
      prizePool: Number(tourneyForm.prizePool) || 500,
      entryFee: Number(tourneyForm.entryFee) || 25,
      startsAt: tourneyForm.startsAt || 'Jan 5, 2027',
      participants: 0,
      theme: 'from-purple-50 to-indigo-100/70 border-purple-200',
      emoji: '🏆',
    };
    setTournaments((prev) => [newItem, ...prev]);
    setShowCreateTournament(false);
    setTourneyForm({ name: '', prizePool: 1000, entryFee: 50, startsAt: 'Jan 5, 2027' });
    notify(`Launched new tournament "${newItem.name}" (${newItem.prizePool} Diamonds prize pool).`);
  };

  const handleExportReport = () => {
    const headers = ['Game Type', 'Games Played', 'Revenue', 'Growth'];
    const rows = GAME_REPORTS.map((r) => [r.gameType, `"${r.played}"`, r.revenue, r.growth]);
    const csv = [headers.join(','), ...rows.map((r) => r.join(','))].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'myvoice-games-report.csv';
    a.click();
    URL.revokeObjectURL(url);
    notify('Exported Game Reports to CSV.');
  };

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#6D28D9] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <Gamepad2 className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Games Management
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Manage games, tournaments, and game activities.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">Games Management</span>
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
            <span className="text-xs font-semibold text-purple-100">Total Games Played</span>
            <Gamepad2 className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">2,548,320</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +18.5%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#06B6D4] to-[#2563EB] shadow-md shadow-blue-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-cyan-100">Active Players</span>
            <Users className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">1,856,720</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +15.2%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Total Tournaments</span>
            <Trophy className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">{245 + tournaments.length}</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.8%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">Game Revenue</span>
            <BarChart3 className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$42,190</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +20.1%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] shadow-md shadow-pink-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-pink-100">Top Player</span>
            <Star className="w-4 h-4 text-amber-300" />
          </div>
          <div className="text-xl font-extrabold truncate">Riya_Queen</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            👑 #1 Ranked
          </div>
        </div>
      </div>

      {/* Row 1: Game Types + Live Game Sessions + Game Analytics */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Game Types (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-4">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Gamepad2 className="w-4 h-4 text-[#7138F5]" />
              Game Types
            </h2>
            <button
              onClick={() => notify('All 4 game engines are healthy and active.')}
              className="px-3 py-1.5 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] cursor-pointer"
            >
              Manage Games →
            </button>
          </div>

          <div className="grid grid-cols-2 sm:grid-cols-4 xl:grid-cols-2 gap-3">
            {(
              [
                { key: 'ludo', name: 'Ludo', emoji: '🎲', active: settings.ludo },
                { key: 'oneVOne', name: '1 vs 1 Battle', emoji: '⚔️', active: settings.oneVOne },
                { key: 'multiplayer', name: 'Multiplayer Game', emoji: '👥', active: settings.multiplayer },
                { key: 'tournament', name: 'Tournament', emoji: '🏆', active: settings.tournament },
              ] as const
            ).map((g) => (
              <button
                key={g.key}
                onClick={() =>
                  setSettings((s) => {
                    const next = !s[g.key];
                    notify(`${g.name} is now ${next ? 'Active' : 'Disabled'}.`);
                    return { ...s, [g.key]: next };
                  })
                }
                className="p-3.5 rounded-2xl border border-slate-200/80 bg-slate-50/60 hover:bg-white hover:shadow-sm transition flex flex-col items-center text-center cursor-pointer"
              >
                <div className="text-3xl mb-2">{g.emoji}</div>
                <div className="text-xs font-extrabold text-[#17103D]">{g.name}</div>
                <div
                  className={`mt-1 inline-flex items-center gap-1 text-[10px] font-bold ${
                    g.active ? 'text-emerald-600' : 'text-rose-500'
                  }`}
                >
                  <span
                    className={`w-1.5 h-1.5 rounded-full ${
                      g.active ? 'bg-emerald-500' : 'bg-rose-500'
                    }`}
                  />
                  {g.active ? 'Active' : 'Paused'}
                </div>
              </button>
            ))}
          </div>
        </div>

        {/* Live Game Sessions (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D]">Live Game Sessions</h2>
            <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-emerald-50 text-emerald-700 text-[11px] font-extrabold">
              <span className="w-1.5 h-1.5 rounded-full bg-emerald-500 animate-pulse" />
              Live
            </span>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">#</th>
                  <th className="py-2">Game Type</th>
                  <th className="py-2">Players</th>
                  <th className="py-2">Prize Pool</th>
                  <th className="py-2 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {sessions.map((s) => (
                  <tr key={s.id} className="hover:bg-slate-50/70">
                    <td className="py-2.5 font-bold text-slate-400">{s.id}</td>
                    <td className="py-2.5 font-bold text-[#17103D]">
                      <span className="mr-1.5">{s.emoji}</span>
                      {s.gameType}
                    </td>
                    <td className="py-2.5 font-semibold text-slate-600">
                      {s.players.toLocaleString()}
                    </td>
                    <td className="py-2.5 font-bold text-blue-600">{s.prizePool}</td>
                    <td className="py-2.5 text-right">
                      <button
                        onClick={() => setInspectSession(s)}
                        title="Inspect Session"
                        className="p-1.5 rounded-lg bg-blue-50 text-blue-600 hover:bg-blue-100 cursor-pointer"
                      >
                        <Eye className="w-3.5 h-3.5" />
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Game Analytics (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D]">Game Analytics</h2>
            <span className="px-2.5 py-1 rounded-lg bg-slate-100 text-[11px] font-bold text-slate-600">
              Last 30 Days
            </span>
          </div>

          <div className="flex items-center gap-1.5">
            {(
              [
                { id: 'played', label: 'Games Played' },
                { id: 'revenue', label: 'Revenue' },
                { id: 'users', label: 'Users' },
              ] as const
            ).map((t) => (
              <button
                key={t.id}
                onClick={() => setAnalyticsTab(t.id)}
                className={`px-3 py-1 rounded-lg text-[11px] font-bold transition cursor-pointer ${
                  analyticsTab === t.id
                    ? 'bg-[#7138F5] text-white'
                    : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
                }`}
              >
                {t.label}
              </button>
            ))}
          </div>

          <div className="flex items-center gap-3 text-[10px] font-bold text-slate-500">
            <span className="flex items-center gap-1">
              <span className="w-2 h-2 rounded-full bg-[#7138F5]" /> Ludo
            </span>
            <span className="flex items-center gap-1">
              <span className="w-2 h-2 rounded-full bg-[#2563EB]" /> 1v1
            </span>
            <span className="flex items-center gap-1">
              <span className="w-2 h-2 rounded-full bg-[#10B981]" /> Multiplayer
            </span>
          </div>

          <div className="h-44 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={ANALYTICS_DATA[analyticsTab]} margin={{ top: 5, right: 6, left: -20, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
                <XAxis dataKey="month" tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <YAxis tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <Tooltip contentStyle={{ borderRadius: 10, fontSize: 11 }} />
                <Line type="monotone" dataKey="ludo" stroke="#7138F5" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="oneVOne" stroke="#2563EB" strokeWidth={2.5} dot={{ r: 3 }} />
                <Line type="monotone" dataKey="multi" stroke="#10B981" strokeWidth={2.5} dot={{ r: 3 }} />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </div>
      </div>

      {/* Row 2: Tournaments + Game Settings + Recent Matches */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Tournaments (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-4">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Trophy className="w-4 h-4 text-amber-500" />
              Tournaments
            </h2>
            <button
              onClick={() => setShowCreateTournament(true)}
              className="inline-flex items-center gap-1 text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
            >
              <Plus className="w-3.5 h-3.5" /> New Tournament
            </button>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
            {tournaments.slice(0, 3).map((t) => (
              <div
                key={t.id}
                className={`rounded-2xl p-3.5 border bg-gradient-to-b ${t.theme} flex flex-col justify-between text-center`}
              >
                <div>
                  <div className="text-2xl mb-1">{t.emoji}</div>
                  <div className="text-xs font-extrabold text-[#17103D]">{t.name}</div>
                  <div className="text-[10px] text-slate-500 mt-1">Prize Pool</div>
                  <div className="text-base font-black text-[#17103D] mt-0.5">
                    💎 {t.prizePool.toLocaleString()}
                  </div>
                  <div className="text-[10px] text-slate-500 mt-1">Starts: {t.startsAt}</div>
                </div>
                <button
                  onClick={() => notify(`Opened management bracket for "${t.name}" (${t.participants} players).`)}
                  className="mt-3 w-full py-1.5 rounded-xl bg-[#7138F5] text-white text-[11px] font-bold hover:bg-[#5E28DC] cursor-pointer"
                >
                  ★ Manage
                </button>
              </div>
            ))}
          </div>
        </div>

        {/* Game Settings (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Settings className="w-4 h-4 text-[#7138F5]" />
            Game Settings
          </h2>

          <div className="space-y-2.5">
            {(
              [
                { key: 'ludo', label: 'Ludo Game', emoji: '🎲' },
                { key: 'oneVOne', label: '1v1 Game', emoji: '⚔️' },
                { key: 'multiplayer', label: 'Multiplayer Game', emoji: '👥' },
                { key: 'tournament', label: 'Tournament', emoji: '🏆' },
                { key: 'rewards', label: 'Game Rewards', emoji: '🎁' },
              ] as const
            ).map((item) => {
              const checked = settings[item.key];
              return (
                <div key={item.key} className="flex items-center justify-between text-xs">
                  <span className="font-bold text-slate-700">
                    <span className="mr-1.5">{item.emoji}</span>
                    {item.label}
                  </span>
                  <button
                    type="button"
                    onClick={() => setSettings((s) => ({ ...s, [item.key]: !s[item.key] }))}
                    className={`w-10 h-5 rounded-full transition-colors p-0.5 cursor-pointer ${
                      checked ? 'bg-emerald-500' : 'bg-slate-300'
                    }`}
                  >
                    <div
                      className={`w-4 h-4 rounded-full bg-white shadow transition-transform ${
                        checked ? 'translate-x-5' : 'translate-x-0'
                      }`}
                    />
                  </button>
                </div>
              );
            })}
          </div>

          <button
            onClick={() => notify('Saved all Game Settings successfully.')}
            className="w-full py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] flex items-center justify-center gap-1.5 cursor-pointer"
          >
            <Check className="w-3.5 h-3.5" /> Save Settings
          </button>
        </div>

        {/* Recent Matches (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Swords className="w-4 h-4 text-[#7138F5]" />
              Recent Matches
            </h2>
            <button
              onClick={handleExportReport}
              className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
            >
              Export →
            </button>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">#</th>
                  <th className="py-2">Game</th>
                  <th className="py-2">Winner</th>
                  <th className="py-2">Prize</th>
                  <th className="py-2 text-right">Time</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {RECENT_MATCHES.map((m) => (
                  <tr key={m.id} className="hover:bg-slate-50/70">
                    <td className="py-2 font-bold text-slate-400">{m.id}</td>
                    <td className="py-2 font-bold text-[#17103D]">
                      <span className="mr-1">{m.emoji}</span>
                      {m.game}
                    </td>
                    <td className="py-2 font-semibold text-slate-700">{m.winner}</td>
                    <td className="py-2 font-bold text-blue-600">{m.prize} 💎</td>
                    <td className="py-2 text-right text-slate-400">{m.time}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      {/* Row 3: Game Rewards + Game Reports + Promo Banner */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Game Rewards (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Gift className="w-4 h-4 text-[#7138F5]" />
              Game Rewards
            </h2>
            <button
              onClick={() => setShowRewardsModal(true)}
              className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
            >
              Manage Rewards →
            </button>
          </div>
          <div className="grid grid-cols-2 sm:grid-cols-4 xl:grid-cols-2 gap-2.5">
            {rewards.map((r) => (
              <div
                key={r.id}
                className={`p-3 rounded-xl border text-center ${r.bg}`}
              >
                <div className="text-2xl mb-1">{r.emoji}</div>
                <div className="text-[11px] font-bold text-slate-700">{r.title}</div>
                <div className="text-xs font-black text-[#17103D] mt-0.5">
                  +{r.diamonds} 💎
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Game Reports (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between gap-2">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <BarChart3 className="w-4 h-4 text-[#7138F5]" />
              Game Reports
            </h2>
            <div className="flex items-center gap-1.5">
              <select
                value={reportPeriod}
                onChange={(e) => setReportPeriod(e.target.value)}
                className="text-[11px] font-bold text-slate-600 bg-slate-100 rounded-lg px-2 py-1"
              >
                <option>This Month</option>
                <option>Last Month</option>
                <option>This Year</option>
              </select>
              <button
                onClick={handleExportReport}
                title="Export CSV"
                className="p-1.5 rounded-lg bg-slate-100 text-slate-600 hover:bg-slate-200 cursor-pointer"
              >
                <Download className="w-3.5 h-3.5" />
              </button>
            </div>
          </div>

          <table className="w-full text-left border-collapse text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                <th className="py-2">Game Type</th>
                <th className="py-2">Played</th>
                <th className="py-2">Revenue</th>
                <th className="py-2 text-right">Growth</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {GAME_REPORTS.map((rep) => (
                <tr key={rep.gameType}>
                  <td className="py-2.5 font-bold text-[#17103D]">
                    <span className="mr-1.5">{rep.emoji}</span>
                    {rep.gameType}
                  </td>
                  <td className="py-2.5 text-slate-600 font-semibold">{rep.played}</td>
                  <td className="py-2.5 font-bold text-[#17103D]">{rep.revenue}</td>
                  <td className="py-2.5 text-right font-extrabold text-emerald-600">
                    ↑ {rep.growth}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* Fun Star Game Tournament Promo Banner (4 cols) */}
        <div className="xl:col-span-4 rounded-2xl p-5 text-white bg-gradient-to-br from-[#6D28D9] via-[#5B21B6] to-[#312E81] shadow-lg flex items-center justify-between gap-4 relative overflow-hidden">
          <div className="w-16 h-16 rounded-2xl bg-amber-400/20 border border-amber-300/30 flex items-center justify-center shrink-0">
            <Crown className="w-9 h-9 text-amber-300" />
          </div>
          <div className="flex-1 min-w-0">
            <div className="text-lg font-black leading-tight">Fun Star Game Tournament</div>
            <p className="text-xs text-purple-200 mt-1">Play · Win · Earn Diamonds</p>
            <button
              onClick={() => setShowCreateTournament(true)}
              className="mt-3 px-4 py-2 rounded-xl bg-gradient-to-r from-amber-300 to-yellow-400 text-[#17103D] text-xs font-extrabold hover:brightness-105 transition cursor-pointer"
            >
              Start Tournament →
            </button>
          </div>
        </div>
      </div>

      {/* Inspect Live Session Modal */}
      {inspectSession && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">
                {inspectSession.emoji} {inspectSession.gameType} — Live Session
              </h3>
              <button onClick={() => setInspectSession(null)} className="text-slate-400 hover:text-slate-700 cursor-pointer">
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="grid grid-cols-2 gap-3 text-xs">
              <div className="p-3 rounded-xl bg-slate-50 border border-slate-200/70">
                <div className="text-slate-400">Active Players</div>
                <div className="text-base font-extrabold text-[#17103D]">
                  {inspectSession.players.toLocaleString()}
                </div>
              </div>
              <div className="p-3 rounded-xl bg-slate-50 border border-slate-200/70">
                <div className="text-slate-400">Entry Fee</div>
                <div className="text-base font-extrabold text-blue-600">
                  💎 {inspectSession.entryFee}
                </div>
              </div>
              <div className="p-3 rounded-xl bg-slate-50 border border-slate-200/70 col-span-2">
                <div className="text-slate-400">Prize Pool</div>
                <div className="text-base font-extrabold text-[#7138F5]">
                  {inspectSession.prizePool}
                </div>
              </div>
            </div>
            <div className="flex justify-end">
              <button
                onClick={() => setInspectSession(null)}
                className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer"
              >
                Close Monitor
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Create Tournament Modal */}
      {showCreateTournament && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <form
            onSubmit={handleCreateTournament}
            className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4"
          >
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">Start New Tournament</h3>
              <button type="button" onClick={() => setShowCreateTournament(false)} className="text-slate-400 hover:text-slate-700 cursor-pointer">
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="space-y-3">
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Tournament Name</label>
                <input
                  required
                  type="text"
                  value={tourneyForm.name}
                  onChange={(e) => setTourneyForm((f) => ({ ...f, name: e.target.value }))}
                  placeholder="e.g. Dhaka Ludo Masters"
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
                />
              </div>
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block text-[11px] font-bold text-slate-600 mb-1">Prize Pool (Diamonds)</label>
                  <input
                    required
                    type="number"
                    min={100}
                    value={tourneyForm.prizePool}
                    onChange={(e) => setTourneyForm((f) => ({ ...f, prizePool: Number(e.target.value) }))}
                    className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
                  />
                </div>
                <div>
                  <label className="block text-[11px] font-bold text-slate-600 mb-1">Entry Fee (Diamonds)</label>
                  <input
                    required
                    type="number"
                    min={0}
                    value={tourneyForm.entryFee}
                    onChange={(e) => setTourneyForm((f) => ({ ...f, entryFee: Number(e.target.value) }))}
                    className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
                  />
                </div>
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Start Date</label>
                <input
                  type="text"
                  value={tourneyForm.startsAt}
                  onChange={(e) => setTourneyForm((f) => ({ ...f, startsAt: e.target.value }))}
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
                />
              </div>
            </div>
            <div className="flex justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setShowCreateTournament(false)}
                className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold text-slate-600 cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] cursor-pointer"
              >
                Launch Tournament
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Manage Rewards Modal */}
      {showRewardsModal && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">Configure Game Rewards</h3>
              <button onClick={() => setShowRewardsModal(false)} className="text-slate-400 hover:text-slate-700 cursor-pointer">
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="space-y-2.5">
              {rewards.map((r, idx) => (
                <div key={r.id} className="flex items-center justify-between gap-3">
                  <span className="text-xs font-bold text-slate-700">
                    {r.emoji} {r.title}
                  </span>
                  <input
                    type="number"
                    min={0}
                    value={r.diamonds}
                    onChange={(e) =>
                      setRewards((prev) =>
                        prev.map((item, i) =>
                          i === idx ? { ...item, diamonds: Number(e.target.value) } : item
                        )
                      )
                    }
                    className="w-24 px-3 py-1.5 rounded-xl border border-slate-200 text-xs font-bold text-right"
                  />
                </div>
              ))}
            </div>
            <div className="flex justify-end gap-2 pt-2">
              <button
                onClick={() => {
                  setShowRewardsModal(false);
                  notify('Updated Game Rewards diamond amounts.');
                }}
                className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer"
              >
                Save Rewards
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
