import { useMemo, useState } from 'react';
import {
  Activity,
  Ban,
  ChevronLeft,
  ChevronRight,
  Download,
  Edit3,
  Eye,
  Flame,
  Gamepad2,
  Gift,
  Heart,
  Home,
  Lock,
  MessageCircle,
  Mic,
  MicOff,
  Music,
  PartyPopper,
  Plus,
  Power,
  Radio,
  Search,
  Settings,
  ShieldAlert,
  Sparkles,
  Unlock,
  UserCheck,
  Users,
  X,
} from 'lucide-react';
import {
  Area,
  AreaChart,
  CartesianGrid,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';

type RoomCategory = 'Music' | 'Game' | 'Talk' | 'Party' | 'Dating' | 'Others';
type RoomStatus = 'Live' | 'Locked' | 'Closed';
type SubTab = 'all' | 'monitoring' | 'reports' | 'settings';

interface VoiceRoom {
  id: string;
  title: string;
  host: string;
  hostAvatar: string;
  category: RoomCategory;
  country: string;
  flag: string;
  participants: number;
  speakers: number;
  giftsTotal: string;
  status: RoomStatus;
  mutedAll: boolean;
  featured: boolean;
  cover: string;
  createdAt: string;
  announcement: string;
}

interface RoomReport {
  id: string;
  roomId: string;
  roomTitle: string;
  reporter: string;
  reason: string;
  severity: 'High' | 'Medium' | 'Low';
  status: 'Pending' | 'Resolved' | 'Dismissed';
  reportedAt: string;
}

const COVER_OPTIONS = [
  { label: 'Music Stage', path: './images/rooms/music.jpg' },
  { label: 'Ludo Arena', path: './images/rooms/gaming.jpg' },
  { label: 'Party Lights', path: './images/rooms/party.jpg' },
  { label: 'Chill Adda', path: './images/rooms/adda.jpg' },
  { label: 'Butterfly Lounge', path: './images/rooms/butterfly.jpg' },
  { label: 'Morning Coffee', path: './images/rooms/morning.jpg' },
];

const INITIAL_ROOMS: VoiceRoom[] = [
  {
    id: 'RM-90101',
    title: 'Music Paradise',
    host: 'Riya_Queen',
    hostAvatar: 'RQ',
    category: 'Music',
    country: 'Bangladesh',
    flag: '🇧🇩',
    participants: 3820,
    speakers: 8,
    giftsTotal: '5.2M',
    status: 'Live',
    mutedAll: false,
    featured: true,
    cover: './images/rooms/music.jpg',
    createdAt: '2026-12-21 09:15',
    announcement: 'Live acoustic & Bangla melody night! Send roses to join the stage.',
  },
  {
    id: 'RM-90102',
    title: 'Ludo King',
    host: 'Gaming_Boy',
    hostAvatar: 'GB',
    category: 'Game',
    country: 'India',
    flag: '🇮🇳',
    participants: 2540,
    speakers: 6,
    giftsTotal: '1.8M',
    status: 'Live',
    mutedAll: false,
    featured: true,
    cover: './images/rooms/gaming.jpg',
    createdAt: '2026-12-21 10:02',
    announcement: '4-Player Ludo Tournament! Winner gets 5,000 Diamonds.',
  },
  {
    id: 'RM-90103',
    title: 'Friend Circle',
    host: 'Sweet_Dream',
    hostAvatar: 'SD',
    category: 'Party',
    country: 'Pakistan',
    flag: '🇵🇰',
    participants: 1910,
    speakers: 7,
    giftsTotal: '1.6M',
    status: 'Live',
    mutedAll: false,
    featured: true,
    cover: './images/rooms/party.jpg',
    createdAt: '2026-12-21 11:20',
    announcement: 'Welcome new friends! Respect all speakers and enjoy the vibe.',
  },
  {
    id: 'RM-90104',
    title: 'Chill Zone',
    host: 'Bangla_Boss',
    hostAvatar: 'BB',
    category: 'Talk',
    country: 'Bangladesh',
    flag: '🇧🇩',
    participants: 1530,
    speakers: 5,
    giftsTotal: '1.3M',
    status: 'Live',
    mutedAll: false,
    featured: true,
    cover: './images/rooms/adda.jpg',
    createdAt: '2026-12-21 12:05',
    announcement: 'Late night Dhaka adda & storytelling session.',
  },
  {
    id: 'RM-90105',
    title: 'Butterfly Dating Lounge',
    host: 'Nadia_Star',
    hostAvatar: 'NS',
    category: 'Dating',
    country: 'Indonesia',
    flag: '🇮🇩',
    participants: 980,
    speakers: 6,
    giftsTotal: '890K',
    status: 'Live',
    mutedAll: false,
    featured: false,
    cover: './images/rooms/butterfly.jpg',
    createdAt: '2026-12-21 13:10',
    announcement: 'CP Arena blind-date voice show! Be polite and have fun.',
  },
  {
    id: 'RM-90106',
    title: 'Morning Coffee & Poetry',
    host: 'Tanvir_Live',
    hostAvatar: 'TL',
    category: 'Talk',
    country: 'Bangladesh',
    flag: '🇧🇩',
    participants: 640,
    speakers: 4,
    giftsTotal: '420K',
    status: 'Locked',
    mutedAll: false,
    featured: false,
    cover: './images/rooms/morning.jpg',
    createdAt: '2026-12-21 08:30',
    announcement: 'VIP-only poetry recital room.',
  },
  {
    id: 'RM-90107',
    title: 'Riyadh Night Vibes',
    host: 'Ameer_KSA',
    hostAvatar: 'AK',
    category: 'Music',
    country: 'Saudi Arabia',
    flag: '🇸🇦',
    participants: 1120,
    speakers: 7,
    giftsTotal: '2.1M',
    status: 'Live',
    mutedAll: false,
    featured: false,
    cover: './images/rooms/party.jpg',
    createdAt: '2026-12-21 14:00',
    announcement: 'Arabic oud & chill lounge.',
  },
  {
    id: 'RM-90108',
    title: 'Weekend Quiz & Trivia',
    host: 'Quiz_Master',
    hostAvatar: 'QM',
    category: 'Others',
    country: 'India',
    flag: '🇮🇳',
    participants: 0,
    speakers: 0,
    giftsTotal: '310K',
    status: 'Closed',
    mutedAll: true,
    featured: false,
    cover: './images/rooms/gaming.jpg',
    createdAt: '2026-12-20 21:45',
    announcement: 'Session ended. Next trivia starts tomorrow at 8 PM.',
  },
];

const INITIAL_REPORTS: RoomReport[] = [
  {
    id: 'RPT-401',
    roomId: 'RM-90103',
    roomTitle: 'Friend Circle',
    reporter: 'User_8821',
    reason: 'Loud background spam music on speaker seat #4',
    severity: 'Medium',
    status: 'Pending',
    reportedAt: '12 mins ago',
  },
  {
    id: 'RPT-402',
    roomId: 'RM-90105',
    roomTitle: 'Butterfly Dating Lounge',
    reporter: 'User_4410',
    reason: 'External payment link shared in room chat',
    severity: 'High',
    status: 'Pending',
    reportedAt: '28 mins ago',
  },
  {
    id: 'RPT-403',
    roomId: 'RM-90102',
    roomTitle: 'Ludo King',
    reporter: 'User_1902',
    reason: 'Abusive language during Ludo match',
    severity: 'Low',
    status: 'Resolved',
    reportedAt: '2 hours ago',
  },
];

const MONITORING_CHART_DATA = [
  { time: '9am', users: 1850, rooms: 28 },
  { time: '11am', users: 3420, rooms: 39 },
  { time: '1pm', users: 4980, rooms: 48 },
  { time: '3pm', users: 6840, rooms: 54 },
  { time: '5pm', users: 9120, rooms: 61 },
  { time: '7pm', users: 11850, rooms: 68 },
  { time: '9pm', users: 10420, rooms: 62 },
];

const CATEGORY_TILES: {
  name: RoomCategory;
  count: number;
  gradient: string;
  icon: typeof MessageCircle;
}[] = [
  { name: 'Talk', count: 68, gradient: 'from-blue-500 to-indigo-600', icon: MessageCircle },
  { name: 'Music', count: 52, gradient: 'from-violet-500 to-purple-600', icon: Music },
  { name: 'Game', count: 47, gradient: 'from-emerald-500 to-teal-600', icon: Gamepad2 },
  { name: 'Party', count: 36, gradient: 'from-pink-500 to-rose-500', icon: PartyPopper },
  { name: 'Dating', count: 28, gradient: 'from-amber-500 to-orange-500', icon: Heart },
  { name: 'Others', count: 17, gradient: 'from-slate-500 to-slate-700', icon: Sparkles },
];

const formatCompact = (n: number) => {
  if (n >= 1000) return `${(n / 1000).toFixed(1)}K`;
  return String(n);
};

export function VoiceRoomManagementModule() {
  const [rooms, setRooms] = useState<VoiceRoom[]>(INITIAL_ROOMS);
  const [reports, setReports] = useState<RoomReport[]>(INITIAL_REPORTS);
  const [activeTab, setActiveTab] = useState<SubTab>('all');

  // Filters & Pagination
  const [search, setSearch] = useState('');
  const [categoryFilter, setCategoryFilter] = useState<string>('All');
  const [statusFilter, setStatusFilter] = useState<string>('All');
  const [countryFilter, setCountryFilter] = useState<string>('All');
  const [page, setPage] = useState(1);
  const pageSize = 5;

  // Modals & Toast
  const [selectedRoom, setSelectedRoom] = useState<VoiceRoom | null>(null);
  const [editingRoom, setEditingRoom] = useState<VoiceRoom | null>(null);
  const [showCreateModal, setShowCreateModal] = useState(false);
  const [auditToast, setAuditToast] = useState<string | null>(null);

  // Room Settings state
  const [roomSettings, setRoomSettings] = useState({
    maxSpeakersPerRoom: 8,
    allowGuestListeners: true,
    autoCloseIdleMinutes: 45,
    requireHostVerification: true,
    profanityFilterEnabled: true,
  });

  // Create/Edit Form state
  const [formState, setFormState] = useState({
    title: '',
    host: '',
    category: 'Music' as RoomCategory,
    country: 'Bangladesh',
    cover: COVER_OPTIONS[0].path,
    announcement: '',
  });

  const notify = (msg: string) => {
    setAuditToast(msg);
    setTimeout(() => setAuditToast(null), 4000);
  };

  const filteredRooms = useMemo(() => {
    return rooms.filter((r) => {
      const q = search.trim().toLowerCase();
      const matchSearch =
        !q ||
        r.title.toLowerCase().includes(q) ||
        r.host.toLowerCase().includes(q) ||
        r.id.toLowerCase().includes(q);
      const matchCategory = categoryFilter === 'All' || r.category === categoryFilter;
      const matchStatus = statusFilter === 'All' || r.status === statusFilter;
      const matchCountry = countryFilter === 'All' || r.country === countryFilter;
      return matchSearch && matchCategory && matchStatus && matchCountry;
    });
  }, [rooms, search, categoryFilter, statusFilter, countryFilter]);

  const totalPages = Math.max(1, Math.ceil(filteredRooms.length / pageSize));
  const paginatedRooms = filteredRooms.slice((page - 1) * pageSize, page * pageSize);

  const featuredRooms = useMemo(
    () => rooms.filter((r) => r.featured && r.status === 'Live').slice(0, 4),
    [rooms]
  );

  const liveCount = rooms.filter((r) => r.status === 'Live').length;
  const totalParticipants = rooms.reduce((sum, r) => sum + r.participants, 0);

  const handleOpenCreate = () => {
    setEditingRoom(null);
    setFormState({
      title: '',
      host: '',
      category: 'Music',
      country: 'Bangladesh',
      cover: COVER_OPTIONS[0].path,
      announcement: '',
    });
    setShowCreateModal(true);
  };

  const handleOpenEdit = (room: VoiceRoom) => {
    setEditingRoom(room);
    setFormState({
      title: room.title,
      host: room.host,
      category: room.category,
      country: room.country,
      cover: room.cover,
      announcement: room.announcement,
    });
    setShowCreateModal(true);
  };

  const handleSaveRoom = (e: React.FormEvent) => {
    e.preventDefault();
    if (!formState.title.trim() || !formState.host.trim()) return;

    const flagMap: Record<string, string> = {
      Bangladesh: '🇧🇩',
      India: '🇮🇳',
      Pakistan: '🇵🇰',
      Indonesia: '🇮🇩',
      'Saudi Arabia': '🇸🇦',
    };

    if (editingRoom) {
      setRooms((prev) =>
        prev.map((r) =>
          r.id === editingRoom.id
            ? {
                ...r,
                title: formState.title.trim(),
                host: formState.host.trim(),
                category: formState.category,
                country: formState.country,
                flag: flagMap[formState.country] ?? '🌍',
                cover: formState.cover,
                announcement: formState.announcement.trim() || r.announcement,
              }
            : r
        )
      );
      notify(`Updated room "${formState.title.trim()}" (${editingRoom.id}).`);
    } else {
      const newId = `RM-${Math.floor(90109 + Math.random() * 890)}`;
      const newRoom: VoiceRoom = {
        id: newId,
        title: formState.title.trim(),
        host: formState.host.trim(),
        hostAvatar: formState.host.trim().slice(0, 2).toUpperCase(),
        category: formState.category,
        country: formState.country,
        flag: flagMap[formState.country] ?? '🌍',
        participants: 1,
        speakers: 1,
        giftsTotal: '0',
        status: 'Live',
        mutedAll: false,
        featured: false,
        cover: formState.cover,
        createdAt: 'Just now',
        announcement: formState.announcement.trim() || 'Welcome to our live voice room!',
      };
      setRooms((prev) => [newRoom, ...prev]);
      notify(`Created new live voice room "${newRoom.title}" (${newRoom.id}).`);
    }
    setShowCreateModal(false);
  };

  const toggleRoomLock = (room: VoiceRoom) => {
    const nextStatus: RoomStatus = room.status === 'Locked' ? 'Live' : 'Locked';
    setRooms((prev) => prev.map((r) => (r.id === room.id ? { ...r, status: nextStatus } : r)));
    if (selectedRoom?.id === room.id) {
      setSelectedRoom({ ...room, status: nextStatus });
    }
    notify(`Room ${room.id} status changed to ${nextStatus}.`);
  };

  const toggleRoomMute = (room: VoiceRoom) => {
    const nextMuted = !room.mutedAll;
    setRooms((prev) => prev.map((r) => (r.id === room.id ? { ...r, mutedAll: nextMuted } : r)));
    if (selectedRoom?.id === room.id) {
      setSelectedRoom({ ...room, mutedAll: nextMuted });
    }
    notify(`${nextMuted ? 'Muted' : 'Unmuted'} all speakers in ${room.title}.`);
  };

  const toggleRoomClose = (room: VoiceRoom) => {
    const isClosing = room.status !== 'Closed';
    const nextStatus: RoomStatus = isClosing ? 'Closed' : 'Live';
    setRooms((prev) =>
      prev.map((r) =>
        r.id === room.id
          ? {
              ...r,
              status: nextStatus,
              participants: isClosing ? 0 : Math.max(12, r.participants),
              speakers: isClosing ? 0 : 1,
            }
          : r
      )
    );
    if (selectedRoom?.id === room.id) {
      setSelectedRoom({
        ...room,
        status: nextStatus,
        participants: isClosing ? 0 : Math.max(12, room.participants),
        speakers: isClosing ? 0 : 1,
      });
    }
    notify(`${isClosing ? 'Closed' : 'Reopened'} room "${room.title}" (${room.id}).`);
  };

  const handleExportCsv = () => {
    const headers = ['Room ID', 'Title', 'Host', 'Category', 'Country', 'Participants', 'Gifts', 'Status', 'Created At'];
    const rows = filteredRooms.map((r) => [
      r.id,
      `"${r.title}"`,
      r.host,
      r.category,
      r.country,
      r.participants,
      r.giftsTotal,
      r.status,
      r.createdAt,
    ]);
    const csv = [headers.join(','), ...rows.map((r) => r.join(','))].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'myvoice-voice-rooms.csv';
    a.click();
    URL.revokeObjectURL(url);
    notify(`Exported ${filteredRooms.length} voice rooms to CSV.`);
  };

  const resolveReport = (id: string, status: 'Resolved' | 'Dismissed') => {
    setReports((prev) => prev.map((r) => (r.id === id ? { ...r, status } : r)));
    notify(`Marked report ${id} as ${status}.`);
  };

  return (
    <div className="space-y-5">
      {/* Breadcrumb & Header */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
        <div>
          <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400 mb-1">
            <Home className="w-3.5 h-3.5" />
            <span>Home</span>
            <span>/</span>
            <span className="text-[#7138F5] font-semibold">Voice Room Management</span>
          </div>
          <div className="flex items-center gap-2.5 flex-wrap">
            <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
              Voice Room Management
            </h1>
            <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
              Demo Mode
            </span>
          </div>
        </div>

        {/* Sub-navigation Tabs */}
        <div className="flex items-center gap-1.5 bg-white p-1 rounded-xl border border-slate-200/80 shadow-xs self-start">
          {(
            [
              { id: 'all', label: 'All Rooms', icon: Radio },
              { id: 'monitoring', label: 'Live Monitor', icon: Activity },
              {
                id: 'reports',
                label: `Reports (${reports.filter((r) => r.status === 'Pending').length})`,
                icon: ShieldAlert,
              },
              { id: 'settings', label: 'Settings', icon: Settings },
            ] as const
          ).map((tab) => {
            const Icon = tab.icon;
            const active = activeTab === tab.id;
            return (
              <button
                key={tab.id}
                onClick={() => setActiveTab(tab.id)}
                className={`flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-bold transition-all cursor-pointer ${
                  active
                    ? 'bg-[#7138F5] text-white shadow-sm'
                    : 'text-slate-600 hover:bg-slate-100'
                }`}
              >
                <Icon className="w-3.5 h-3.5" />
                {tab.label}
              </button>
            );
          })}
        </div>
      </div>

      {/* Audit Toast */}
      {auditToast && (
        <div className="flex items-center justify-between px-4 py-2.5 rounded-xl bg-purple-50 border border-purple-200 text-xs font-semibold text-[#7138F5]">
          <span>✓ {auditToast}</span>
          <button onClick={() => setAuditToast(null)} className="text-purple-400 hover:text-purple-700 cursor-pointer">
            <X className="w-4 h-4" />
          </button>
        </div>
      )}

      {/* 5 Vibrant Gradient KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#3B82F6] to-[#2563EB] shadow-md shadow-blue-500/20 relative overflow-hidden">
          <div className="flex items-center justify-between mb-2">
            <span className="text-xs font-semibold text-blue-100">Total Rooms</span>
            <div className="w-8 h-8 rounded-xl bg-white/20 flex items-center justify-center">
              <Radio className="w-4 h-4" />
            </div>
          </div>
          <div className="text-2xl font-extrabold">{240 + rooms.length}</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.5%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#10B981] to-[#0D9488] shadow-md shadow-emerald-500/20 relative overflow-hidden">
          <div className="flex items-center justify-between mb-2">
            <span className="text-xs font-semibold text-emerald-100">Live Rooms</span>
            <div className="w-8 h-8 rounded-xl bg-white/20 flex items-center justify-center">
              <Mic className="w-4 h-4" />
            </div>
          </div>
          <div className="text-2xl font-extrabold">{56 + liveCount}</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ● +8.7% Live
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#7C3AED] to-[#5B21B6] shadow-md shadow-purple-500/20 relative overflow-hidden">
          <div className="flex items-center justify-between mb-2">
            <span className="text-xs font-semibold text-purple-100">Total Participants</span>
            <div className="w-8 h-8 rounded-xl bg-white/20 flex items-center justify-center">
              <Users className="w-4 h-4" />
            </div>
          </div>
          <div className="text-2xl font-extrabold">
            {(12320 + totalParticipants).toLocaleString()}
          </div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +15.3%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20 relative overflow-hidden">
          <div className="flex items-center justify-between mb-2">
            <span className="text-xs font-semibold text-amber-100">Today&apos;s Join</span>
            <div className="w-8 h-8 rounded-xl bg-white/20 flex items-center justify-center">
              <UserCheck className="w-4 h-4" />
            </div>
          </div>
          <div className="text-2xl font-extrabold">156,420</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +18.1%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] shadow-md shadow-pink-500/20 relative overflow-hidden">
          <div className="flex items-center justify-between mb-2">
            <span className="text-xs font-semibold text-pink-100">Top Room Gifts</span>
            <div className="w-8 h-8 rounded-xl bg-white/20 flex items-center justify-center">
              <Flame className="w-4 h-4" />
            </div>
          </div>
          <div className="text-2xl font-extrabold">1.2M</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            🔥 Hot
          </div>
        </div>
      </div>

      {/* Main Content Area by Sub-Tab */}
      {activeTab === 'reports' ? (
        <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-4">
          <div className="flex items-center justify-between">
            <div>
              <h2 className="text-base font-extrabold text-[#17103D]">Room Moderation Reports</h2>
              <p className="text-xs text-slate-500">Review user-submitted voice room violations and take action</p>
            </div>
          </div>
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold uppercase text-slate-400">
                  <th className="py-2.5 px-3">Report ID</th>
                  <th className="py-2.5 px-3">Room</th>
                  <th className="py-2.5 px-3">Reporter</th>
                  <th className="py-2.5 px-3">Reason</th>
                  <th className="py-2.5 px-3">Severity</th>
                  <th className="py-2.5 px-3">Status</th>
                  <th className="py-2.5 px-3 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100 text-xs">
                {reports.map((rep) => (
                  <tr key={rep.id} className="hover:bg-slate-50/70">
                    <td className="py-3 px-3 font-bold text-[#17103D]">{rep.id}</td>
                    <td className="py-3 px-3">
                      <div className="font-bold text-slate-800">{rep.roomTitle}</div>
                      <div className="text-[11px] text-slate-400">{rep.roomId}</div>
                    </td>
                    <td className="py-3 px-3 text-slate-600">{rep.reporter}</td>
                    <td className="py-3 px-3 text-slate-700 max-w-xs">{rep.reason}</td>
                    <td className="py-3 px-3">
                      <span
                        className={`px-2 py-0.5 rounded-full text-[11px] font-bold ${
                          rep.severity === 'High'
                            ? 'bg-red-100 text-red-700'
                            : rep.severity === 'Medium'
                            ? 'bg-amber-100 text-amber-700'
                            : 'bg-slate-100 text-slate-600'
                        }`}
                      >
                        {rep.severity}
                      </span>
                    </td>
                    <td className="py-3 px-3">
                      <span
                        className={`px-2 py-0.5 rounded-full text-[11px] font-bold ${
                          rep.status === 'Pending'
                            ? 'bg-purple-100 text-[#7138F5]'
                            : rep.status === 'Resolved'
                            ? 'bg-emerald-100 text-emerald-700'
                            : 'bg-slate-100 text-slate-500'
                        }`}
                      >
                        {rep.status}
                      </span>
                    </td>
                    <td className="py-3 px-3 text-right space-x-1.5">
                      <button
                        onClick={() => resolveReport(rep.id, 'Resolved')}
                        className="px-2.5 py-1 rounded-lg bg-emerald-50 text-emerald-700 font-bold hover:bg-emerald-100 cursor-pointer"
                      >
                        Resolve
                      </button>
                      <button
                        onClick={() => resolveReport(rep.id, 'Dismissed')}
                        className="px-2.5 py-1 rounded-lg bg-slate-100 text-slate-600 font-bold hover:bg-slate-200 cursor-pointer"
                      >
                        Dismiss
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      ) : activeTab === 'settings' ? (
        <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-6 max-w-2xl space-y-5">
          <div>
            <h2 className="text-base font-extrabold text-[#17103D]">Global Voice Room Settings</h2>
            <p className="text-xs text-slate-500">Configure default room limits, safety filters, and host rules</p>
          </div>
          <div className="space-y-4">
            <div className="flex items-center justify-between p-3.5 rounded-xl bg-slate-50 border border-slate-200/70">
              <div>
                <div className="text-xs font-bold text-[#17103D]">Max Speaker Seats per Room</div>
                <div className="text-[11px] text-slate-500">Default number of active mic seats</div>
              </div>
              <select
                value={roomSettings.maxSpeakersPerRoom}
                onChange={(e) =>
                  setRoomSettings((s) => ({ ...s, maxSpeakersPerRoom: Number(e.target.value) }))
                }
                className="px-3 py-1.5 rounded-lg border border-slate-200 bg-white text-xs font-bold text-[#17103D]"
              >
                <option value={8}>8 Seats</option>
                <option value={10}>10 Seats</option>
                <option value={12}>12 Seats</option>
              </select>
            </div>

            <div className="flex items-center justify-between p-3.5 rounded-xl bg-slate-50 border border-slate-200/70">
              <div>
                <div className="text-xs font-bold text-[#17103D]">Auto-Close Idle Rooms (minutes)</div>
                <div className="text-[11px] text-slate-500">Automatically close rooms with 0 active speakers</div>
              </div>
              <input
                type="number"
                min={10}
                max={180}
                value={roomSettings.autoCloseIdleMinutes}
                onChange={(e) =>
                  setRoomSettings((s) => ({ ...s, autoCloseIdleMinutes: Number(e.target.value) }))
                }
                className="w-20 px-3 py-1.5 rounded-lg border border-slate-200 bg-white text-xs font-bold text-[#17103D]"
              />
            </div>

            {(
              [
                {
                  key: 'allowGuestListeners',
                  title: 'Allow Guest Listeners',
                  desc: 'Permit unverified accounts to listen without taking a mic seat',
                },
                {
                  key: 'requireHostVerification',
                  title: 'Require Host KYC for Featured Rooms',
                  desc: 'Only verified hosts can appear in the Featured Live Rooms showcase',
                },
                {
                  key: 'profanityFilterEnabled',
                  title: 'Real-time Chat Profanity Filter',
                  desc: 'Automatically block restricted keywords in room text chats',
                },
              ] as const
            ).map((item) => (
              <label
                key={item.key}
                className="flex items-center justify-between p-3.5 rounded-xl bg-slate-50 border border-slate-200/70 cursor-pointer"
              >
                <div>
                  <div className="text-xs font-bold text-[#17103D]">{item.title}</div>
                  <div className="text-[11px] text-slate-500">{item.desc}</div>
                </div>
                <input
                  type="checkbox"
                  checked={roomSettings[item.key]}
                  onChange={(e) =>
                    setRoomSettings((s) => ({ ...s, [item.key]: e.target.checked }))
                  }
                  className="w-4 h-4 accent-[#7138F5]"
                />
              </label>
            ))}
          </div>
          <button
            onClick={() => notify('Saved Global Voice Room Settings.')}
            className="px-5 py-2.5 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] transition cursor-pointer"
          >
            Save Room Settings
          </button>
        </div>
      ) : (
        /* Main Grid: Left (Featured + Table) + Right (Categories + Chart + Quick Actions) */
        <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
          {/* Left 8 Columns */}
          <div className="xl:col-span-8 space-y-5">
            {/* Featured Live Rooms */}
            <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5">
              <div className="flex items-center justify-between mb-4">
                <div className="flex items-center gap-2">
                  <span className="w-2.5 h-2.5 rounded-full bg-rose-500 animate-pulse" />
                  <h2 className="text-base font-extrabold text-[#17103D]">Featured Live Rooms</h2>
                </div>
                <button
                  onClick={() => setActiveTab(activeTab === 'monitoring' ? 'all' : 'monitoring')}
                  className="text-xs font-bold text-[#7138F5] hover:underline cursor-pointer"
                >
                  {activeTab === 'monitoring' ? 'Back to All' : 'Live Monitor →'}
                </button>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3.5">
                {featuredRooms.map((room) => (
                  <div
                    key={room.id}
                    className="group rounded-2xl overflow-hidden border border-slate-200/80 bg-white shadow-xs hover:shadow-md transition-all flex flex-col"
                  >
                    <div className="relative h-32 w-full overflow-hidden bg-slate-900">
                      <img
                        src={room.cover}
                        alt={room.title}
                        className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"
                      />
                      <div className="absolute inset-0 bg-gradient-to-t from-black/75 via-black/20 to-transparent" />
                      <div className="absolute top-2 left-2 flex items-center gap-1 px-2 py-0.5 rounded-full bg-rose-500 text-white text-[10px] font-extrabold shadow">
                        <span className="w-1.5 h-1.5 rounded-full bg-white animate-pulse" />
                        LIVE
                      </div>
                      <div className="absolute top-2 right-2 flex items-center gap-1 px-2 py-0.5 rounded-full bg-black/55 backdrop-blur-xs text-white text-[10px] font-bold">
                        <Users className="w-3 h-3" />
                        {formatCompact(room.participants)}
                      </div>
                      <div className="absolute bottom-2 left-2.5 right-2.5">
                        <div className="text-white font-extrabold text-sm truncate">
                          {room.title}
                        </div>
                        <div className="text-white/80 text-[11px] truncate">
                          by {room.host}
                        </div>
                      </div>
                    </div>

                    <div className="p-2.5 flex items-center justify-between gap-2 bg-slate-50/70">
                      <div className="flex items-center gap-1 text-[11px] font-extrabold text-amber-600">
                        <Gift className="w-3.5 h-3.5" />
                        {room.giftsTotal}
                      </div>
                      <button
                        onClick={() => setSelectedRoom(room)}
                        className="px-2.5 py-1 rounded-lg bg-[#7138F5] text-white text-[11px] font-bold hover:bg-[#5E28DC] transition cursor-pointer"
                      >
                        Join Room
                      </button>
                    </div>
                  </div>
                ))}
              </div>
            </div>

            {/* All Voice Rooms Table */}
            <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-4">
              <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
                <h2 className="text-base font-extrabold text-[#17103D]">
                  All Voice Rooms ({filteredRooms.length})
                </h2>
                <div className="flex items-center gap-2 flex-wrap">
                  <button
                    onClick={handleExportCsv}
                    className="inline-flex items-center gap-1.5 px-3 py-2 rounded-xl border border-slate-200 text-xs font-bold text-slate-700 hover:bg-slate-50 cursor-pointer"
                  >
                    <Download className="w-3.5 h-3.5" />
                    Export CSV
                  </button>
                  <button
                    onClick={handleOpenCreate}
                    className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] shadow-sm shadow-purple-500/20 cursor-pointer"
                  >
                    <Plus className="w-3.5 h-3.5" />
                    Create Room
                  </button>
                </div>
              </div>

              {/* Filter Bar */}
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-2.5">
                <div className="relative">
                  <Search className="w-3.5 h-3.5 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
                  <input
                    type="text"
                    value={search}
                    onChange={(e) => {
                      setSearch(e.target.value);
                      setPage(1);
                    }}
                    placeholder="Search room, host or ID..."
                    className="w-full pl-8 pr-3 py-2 rounded-xl border border-slate-200 text-xs focus:outline-none focus:border-[#7138F5]"
                  />
                </div>

                <select
                  value={categoryFilter}
                  onChange={(e) => {
                    setCategoryFilter(e.target.value);
                    setPage(1);
                  }}
                  className="px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold text-slate-700 bg-white focus:outline-none focus:border-[#7138F5]"
                >
                  <option value="All">All Categories</option>
                  {CATEGORY_TILES.map((c) => (
                    <option key={c.name} value={c.name}>
                      {c.name}
                    </option>
                  ))}
                </select>

                <select
                  value={statusFilter}
                  onChange={(e) => {
                    setStatusFilter(e.target.value);
                    setPage(1);
                  }}
                  className="px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold text-slate-700 bg-white focus:outline-none focus:border-[#7138F5]"
                >
                  <option value="All">All Status</option>
                  <option value="Live">● Live</option>
                  <option value="Locked">Locked</option>
                  <option value="Closed">Closed</option>
                </select>

                <select
                  value={countryFilter}
                  onChange={(e) => {
                    setCountryFilter(e.target.value);
                    setPage(1);
                  }}
                  className="px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold text-slate-700 bg-white focus:outline-none focus:border-[#7138F5]"
                >
                  <option value="All">All Countries</option>
                  <option value="Bangladesh">🇧🇩 Bangladesh</option>
                  <option value="India">🇮🇳 India</option>
                  <option value="Pakistan">🇵🇰 Pakistan</option>
                  <option value="Indonesia">🇮🇩 Indonesia</option>
                  <option value="Saudi Arabia">🇸🇦 Saudi Arabia</option>
                </select>
              </div>

              {/* Table */}
              <div className="overflow-x-auto">
                <table className="w-full text-left border-collapse">
                  <thead>
                    <tr className="border-b border-slate-100 text-[11px] font-bold uppercase text-slate-400">
                      <th className="py-2.5 px-3">Room Info</th>
                      <th className="py-2.5 px-3">Host</th>
                      <th className="py-2.5 px-3">Category</th>
                      <th className="py-2.5 px-3">Country</th>
                      <th className="py-2.5 px-3">Participants</th>
                      <th className="py-2.5 px-3">Status</th>
                      <th className="py-2.5 px-3 text-right">Actions</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100 text-xs">
                    {paginatedRooms.length === 0 ? (
                      <tr>
                        <td colSpan={7} className="py-10 text-center text-slate-400 font-medium">
                          No voice rooms match your current filters.
                        </td>
                      </tr>
                    ) : (
                      paginatedRooms.map((room) => (
                        <tr key={room.id} className="hover:bg-slate-50/70 transition-colors">
                          <td className="py-3 px-3">
                            <div className="flex items-center gap-2.5">
                              <img
                                src={room.cover}
                                alt={room.title}
                                className="w-10 h-10 rounded-xl object-cover border border-slate-200 shrink-0"
                              />
                              <div className="min-w-0">
                                <div className="font-bold text-[#17103D] truncate max-w-[160px]">
                                  {room.title}
                                </div>
                                <div className="text-[11px] text-slate-400">{room.id}</div>
                              </div>
                            </div>
                          </td>
                          <td className="py-3 px-3">
                            <div className="flex items-center gap-2">
                              <span className="w-6 h-6 rounded-full bg-purple-100 text-[#7138F5] text-[10px] font-extrabold flex items-center justify-center">
                                {room.hostAvatar}
                              </span>
                              <span className="font-semibold text-slate-700">{room.host}</span>
                            </div>
                          </td>
                          <td className="py-3 px-3">
                            <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-indigo-50 text-indigo-700">
                              {room.category}
                            </span>
                          </td>
                          <td className="py-3 px-3 text-slate-600 font-medium">
                            {room.flag} {room.country}
                          </td>
                          <td className="py-3 px-3 font-bold text-[#17103D]">
                            {room.participants.toLocaleString()}
                          </td>
                          <td className="py-3 px-3">
                            <span
                              className={`inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[11px] font-bold ${
                                room.status === 'Live'
                                  ? 'bg-emerald-50 text-emerald-700'
                                  : room.status === 'Locked'
                                  ? 'bg-amber-50 text-amber-700'
                                  : 'bg-rose-50 text-rose-700'
                              }`}
                            >
                              <span
                                className={`w-1.5 h-1.5 rounded-full ${
                                  room.status === 'Live'
                                    ? 'bg-emerald-500 animate-pulse'
                                    : room.status === 'Locked'
                                    ? 'bg-amber-500'
                                    : 'bg-rose-500'
                                }`}
                              />
                              {room.status}
                            </span>
                          </td>
                          <td className="py-3 px-3">
                            <div className="flex items-center justify-end gap-1">
                              <button
                                onClick={() => setSelectedRoom(room)}
                                title="View Live Monitor"
                                className="p-1.5 rounded-lg text-slate-500 hover:text-[#7138F5] hover:bg-purple-50 cursor-pointer"
                              >
                                <Eye className="w-3.5 h-3.5" />
                              </button>
                              <button
                                onClick={() => handleOpenEdit(room)}
                                title="Edit Room"
                                className="p-1.5 rounded-lg text-slate-500 hover:text-blue-600 hover:bg-blue-50 cursor-pointer"
                              >
                                <Edit3 className="w-3.5 h-3.5" />
                              </button>
                              <button
                                onClick={() => toggleRoomLock(room)}
                                title={room.status === 'Locked' ? 'Unlock Room' : 'Lock Room'}
                                className="p-1.5 rounded-lg text-slate-500 hover:text-amber-600 hover:bg-amber-50 cursor-pointer"
                              >
                                {room.status === 'Locked' ? (
                                  <Unlock className="w-3.5 h-3.5" />
                                ) : (
                                  <Lock className="w-3.5 h-3.5" />
                                )}
                              </button>
                              <button
                                onClick={() => toggleRoomClose(room)}
                                title={room.status === 'Closed' ? 'Reopen Room' : 'Close Room'}
                                className="p-1.5 rounded-lg text-slate-500 hover:text-rose-600 hover:bg-rose-50 cursor-pointer"
                              >
                                <Power className="w-3.5 h-3.5" />
                              </button>
                            </div>
                          </td>
                        </tr>
                      ))
                    )}
                  </tbody>
                </table>
              </div>

              {/* Pagination */}
              <div className="flex items-center justify-between pt-2 border-t border-slate-100 text-xs text-slate-500">
                <span>
                  Showing {(page - 1) * pageSize + 1} to{' '}
                  {Math.min(page * pageSize, filteredRooms.length)} of {filteredRooms.length} rooms
                </span>
                <div className="flex items-center gap-1.5">
                  <button
                    disabled={page <= 1}
                    onClick={() => setPage((p) => Math.max(1, p - 1))}
                    className="p-1.5 rounded-lg border border-slate-200 disabled:opacity-40 hover:bg-slate-50 cursor-pointer"
                  >
                    <ChevronLeft className="w-3.5 h-3.5" />
                  </button>
                  <span className="px-2.5 py-1 rounded-lg bg-purple-50 text-[#7138F5] font-bold">
                    {page} / {totalPages}
                  </span>
                  <button
                    disabled={page >= totalPages}
                    onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
                    className="p-1.5 rounded-lg border border-slate-200 disabled:opacity-40 hover:bg-slate-50 cursor-pointer"
                  >
                    <ChevronRight className="w-3.5 h-3.5" />
                  </button>
                </div>
              </div>
            </div>
          </div>

          {/* Right 4 Columns: Room Categories, Room Monitoring Chart, Quick Actions */}
          <div className="xl:col-span-4 space-y-5">
            {/* Room Categories (2x3 colorful tiles) */}
            <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5">
              <div className="flex items-center justify-between mb-3.5">
                <h2 className="text-base font-extrabold text-[#17103D]">Room Categories</h2>
                {categoryFilter !== 'All' && (
                  <button
                    onClick={() => setCategoryFilter('All')}
                    className="text-[11px] font-bold text-[#7138F5] hover:underline cursor-pointer"
                  >
                    Reset
                  </button>
                )}
              </div>
              <div className="grid grid-cols-2 sm:grid-cols-3 xl:grid-cols-2 gap-2.5">
                {CATEGORY_TILES.map((cat) => {
                  const Icon = cat.icon;
                  const isSelected = categoryFilter === cat.name;
                  return (
                    <button
                      key={cat.name}
                      onClick={() => {
                        setCategoryFilter(isSelected ? 'All' : cat.name);
                        setPage(1);
                      }}
                      className={`p-3 rounded-xl text-white bg-gradient-to-br ${cat.gradient} text-left transition-all cursor-pointer ${
                        isSelected
                          ? 'ring-2 ring-offset-2 ring-[#7138F5] scale-[1.02]'
                          : 'hover:opacity-95'
                      }`}
                    >
                      <div className="flex items-center justify-between mb-1.5">
                        <Icon className="w-4 h-4 text-white/90" />
                        <span className="text-xs font-extrabold bg-white/20 px-1.5 py-0.5 rounded-md">
                          {cat.count}
                        </span>
                      </div>
                      <div className="text-xs font-bold">{cat.name}</div>
                    </button>
                  );
                })}
              </div>
            </div>

            {/* Room Monitoring Area Chart */}
            <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5">
              <div className="flex items-center justify-between mb-3">
                <div>
                  <h2 className="text-base font-extrabold text-[#17103D]">Room Monitoring</h2>
                  <p className="text-[11px] text-slate-400">Live participants activity (9am – 9pm)</p>
                </div>
                <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-emerald-50 text-emerald-700 text-[10px] font-extrabold">
                  <span className="w-1.5 h-1.5 rounded-full bg-emerald-500 animate-pulse" />
                  Live Monitoring
                </span>
              </div>
              <div className="h-48 w-full">
                <ResponsiveContainer width="100%" height="100%">
                  <AreaChart data={MONITORING_CHART_DATA} margin={{ top: 8, right: 8, left: -20, bottom: 0 }}>
                    <defs>
                      <linearGradient id="roomUsersGrad" x1="0" y1="0" x2="0" y2="1">
                        <stop offset="5%" stopColor="#7138F5" stopOpacity={0.35} />
                        <stop offset="95%" stopColor="#7138F5" stopOpacity={0.02} />
                      </linearGradient>
                    </defs>
                    <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
                    <XAxis dataKey="time" tick={{ fontSize: 11, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                    <YAxis tick={{ fontSize: 11, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                    <Tooltip
                      contentStyle={{
                        borderRadius: 12,
                        border: '1px solid #E2E8F0',
                        fontSize: 12,
                        fontWeight: 600,
                      }}
                    />
                    <Area
                      type="monotone"
                      dataKey="users"
                      stroke="#7138F5"
                      strokeWidth={2.5}
                      fill="url(#roomUsersGrad)"
                    />
                  </AreaChart>
                </ResponsiveContainer>
              </div>
            </div>

            {/* Quick Actions */}
            <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5">
              <h2 className="text-base font-extrabold text-[#17103D] mb-3.5">Quick Actions</h2>
              <div className="grid grid-cols-2 gap-2.5">
                <button
                  onClick={handleOpenCreate}
                  className="flex items-center gap-2 p-3 rounded-xl bg-purple-50 text-[#7138F5] hover:bg-purple-100 text-xs font-bold transition cursor-pointer"
                >
                  <Plus className="w-4 h-4" />
                  Add Room
                </button>
                <button
                  onClick={() => setSelectedRoom(rooms[0])}
                  className="flex items-center gap-2 p-3 rounded-xl bg-blue-50 text-blue-700 hover:bg-blue-100 text-xs font-bold transition cursor-pointer"
                >
                  <UserCheck className="w-4 h-4" />
                  Manage Hosts
                </button>
                <button
                  onClick={() => setActiveTab('reports')}
                  className="flex items-center gap-2 p-3 rounded-xl bg-amber-50 text-amber-700 hover:bg-amber-100 text-xs font-bold transition cursor-pointer"
                >
                  <ShieldAlert className="w-4 h-4" />
                  Room Reports
                </button>
                <button
                  onClick={() => {
                    setStatusFilter('Closed');
                    notify('Filtered view to Closed / Blocked rooms.');
                  }}
                  className="flex items-center gap-2 p-3 rounded-xl bg-rose-50 text-rose-700 hover:bg-rose-100 text-xs font-bold transition cursor-pointer"
                >
                  <Ban className="w-4 h-4" />
                  Blocked Rooms
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Live Room Monitor / Details Modal */}
      {selectedRoom && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-xl w-full overflow-hidden shadow-2xl border border-slate-200">
            <div className="relative h-40 w-full">
              <img
                src={selectedRoom.cover}
                alt={selectedRoom.title}
                className="w-full h-full object-cover"
              />
              <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-black/30 to-transparent" />
              <button
                onClick={() => setSelectedRoom(null)}
                className="absolute top-3 right-3 w-8 h-8 rounded-full bg-black/50 text-white flex items-center justify-center hover:bg-black/70 cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
              <div className="absolute bottom-3 left-4 right-4 text-white">
                <div className="flex items-center gap-2 mb-1">
                  <span className="px-2 py-0.5 rounded-full bg-rose-500 text-[10px] font-extrabold">
                    {selectedRoom.status.toUpperCase()}
                  </span>
                  <span className="text-xs text-white/80">{selectedRoom.id}</span>
                </div>
                <h3 className="text-lg font-extrabold">{selectedRoom.title}</h3>
                <p className="text-xs text-white/80">
                  Host: {selectedRoom.host} · {selectedRoom.flag} {selectedRoom.country} ·{' '}
                  {selectedRoom.participants.toLocaleString()} listening
                </p>
              </div>
            </div>

            <div className="p-5 space-y-4">
              <div className="p-3 rounded-xl bg-slate-50 border border-slate-200/70 text-xs text-slate-600">
                <span className="font-bold text-[#17103D]">Announcement: </span>
                {selectedRoom.announcement}
              </div>

              {/* 8 Speaker Seats Grid */}
              <div>
                <div className="flex items-center justify-between mb-2">
                  <span className="text-xs font-extrabold text-[#17103D]">
                    Speaker Seats ({selectedRoom.speakers}/8 Active)
                  </span>
                  <span className="text-[11px] font-bold text-amber-600 flex items-center gap-1">
                    <Gift className="w-3.5 h-3.5" /> {selectedRoom.giftsTotal} Gifts
                  </span>
                </div>
                <div className="grid grid-cols-4 gap-2">
                  {Array.from({ length: 8 }).map((_, idx) => {
                    const occupied = idx < selectedRoom.speakers;
                    return (
                      <div
                        key={idx}
                        className={`p-2.5 rounded-xl border text-center ${
                          occupied
                            ? 'bg-purple-50/70 border-purple-200'
                            : 'bg-slate-50 border-slate-200/70 opacity-60'
                        }`}
                      >
                        <div
                          className={`w-8 h-8 mx-auto rounded-full flex items-center justify-center text-xs font-extrabold mb-1 ${
                            occupied
                              ? 'bg-[#7138F5] text-white'
                              : 'bg-slate-200 text-slate-400'
                          }`}
                        >
                          {occupied ? (idx === 0 ? selectedRoom.hostAvatar : `S${idx + 1}`) : '+'}
                        </div>
                        <div className="text-[10px] font-bold text-slate-700 truncate">
                          {occupied ? (idx === 0 ? 'Host' : `Speaker ${idx + 1}`) : 'Empty'}
                        </div>
                      </div>
                    );
                  })}
                </div>
              </div>

              {/* Moderation Controls */}
              <div className="flex items-center justify-between gap-2 pt-2 border-t border-slate-100 flex-wrap">
                <div className="flex items-center gap-2">
                  <button
                    onClick={() => toggleRoomMute(selectedRoom)}
                    className="inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-slate-100 text-slate-700 text-xs font-bold hover:bg-slate-200 cursor-pointer"
                  >
                    {selectedRoom.mutedAll ? (
                      <>
                        <Mic className="w-3.5 h-3.5" /> Unmute All
                      </>
                    ) : (
                      <>
                        <MicOff className="w-3.5 h-3.5" /> Mute All
                      </>
                    )}
                  </button>
                  <button
                    onClick={() => toggleRoomLock(selectedRoom)}
                    className="inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-amber-50 text-amber-700 text-xs font-bold hover:bg-amber-100 cursor-pointer"
                  >
                    {selectedRoom.status === 'Locked' ? (
                      <>
                        <Unlock className="w-3.5 h-3.5" /> Unlock
                      </>
                    ) : (
                      <>
                        <Lock className="w-3.5 h-3.5" /> Lock Room
                      </>
                    )}
                  </button>
                </div>
                <button
                  onClick={() => toggleRoomClose(selectedRoom)}
                  className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-rose-600 text-white text-xs font-bold hover:bg-rose-700 cursor-pointer"
                >
                  <Power className="w-3.5 h-3.5" />
                  {selectedRoom.status === 'Closed' ? 'Reopen Room' : 'Close Room'}
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Create / Edit Room Modal */}
      {showCreateModal && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <form
            onSubmit={handleSaveRoom}
            className="bg-white rounded-2xl max-w-lg w-full p-6 shadow-2xl border border-slate-200 space-y-4"
          >
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">
                {editingRoom ? `Edit Room (${editingRoom.id})` : 'Create New Voice Room'}
              </h3>
              <button
                type="button"
                onClick={() => setShowCreateModal(false)}
                className="text-slate-400 hover:text-slate-700 cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Room Title</label>
                <input
                  required
                  type="text"
                  value={formState.title}
                  onChange={(e) => setFormState((s) => ({ ...s, title: e.target.value }))}
                  placeholder="e.g. Dhaka Music Lounge"
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs focus:outline-none focus:border-[#7138F5]"
                />
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Host Username</label>
                <input
                  required
                  type="text"
                  value={formState.host}
                  onChange={(e) => setFormState((s) => ({ ...s, host: e.target.value }))}
                  placeholder="e.g. Riya_Queen"
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs focus:outline-none focus:border-[#7138F5]"
                />
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Category</label>
                <select
                  value={formState.category}
                  onChange={(e) =>
                    setFormState((s) => ({ ...s, category: e.target.value as RoomCategory }))
                  }
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs bg-white"
                >
                  {CATEGORY_TILES.map((c) => (
                    <option key={c.name} value={c.name}>
                      {c.name}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Country</label>
                <select
                  value={formState.country}
                  onChange={(e) => setFormState((s) => ({ ...s, country: e.target.value }))}
                  className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs bg-white"
                >
                  <option value="Bangladesh">🇧🇩 Bangladesh</option>
                  <option value="India">🇮🇳 India</option>
                  <option value="Pakistan">🇵🇰 Pakistan</option>
                  <option value="Indonesia">🇮🇩 Indonesia</option>
                  <option value="Saudi Arabia">🇸🇦 Saudi Arabia</option>
                </select>
              </div>
            </div>

            <div>
              <label className="block text-[11px] font-bold text-slate-600 mb-1.5">
                Select Room Cover Image
              </label>
              <div className="grid grid-cols-3 gap-2">
                {COVER_OPTIONS.map((opt) => (
                  <button
                    key={opt.path}
                    type="button"
                    onClick={() => setFormState((s) => ({ ...s, cover: opt.path }))}
                    className={`relative rounded-xl overflow-hidden h-16 border-2 transition cursor-pointer ${
                      formState.cover === opt.path
                        ? 'border-[#7138F5] ring-2 ring-purple-200'
                        : 'border-slate-200'
                    }`}
                  >
                    <img src={opt.path} alt={opt.label} className="w-full h-full object-cover" />
                    <span className="absolute inset-x-0 bottom-0 bg-black/60 text-white text-[10px] font-bold py-0.5 text-center">
                      {opt.label}
                    </span>
                  </button>
                ))}
              </div>
            </div>

            <div>
              <label className="block text-[11px] font-bold text-slate-600 mb-1">Announcement</label>
              <textarea
                rows={2}
                value={formState.announcement}
                onChange={(e) => setFormState((s) => ({ ...s, announcement: e.target.value }))}
                placeholder="Room rules or welcome message..."
                className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs focus:outline-none focus:border-[#7138F5]"
              />
            </div>

            <div className="flex items-center justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setShowCreateModal(false)}
                className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold text-slate-600 hover:bg-slate-50 cursor-pointer"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] cursor-pointer"
              >
                {editingRoom ? 'Save Changes' : 'Create Room'}
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
}
