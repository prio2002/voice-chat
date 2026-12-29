import { useState } from 'react';
import {
  Bell,
  BookOpen,
  Edit3,
  Eye,
  Headphones,
  HelpCircle,
  Home,
  Mail,
  Megaphone,
  MessageSquare,
  Plus,
  Send,
  Star,
  ThumbsUp,
  Ticket,
  Trash2,
  X,
} from 'lucide-react';
import {
  Bar,
  BarChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
} from 'recharts';

interface NoticeRow {
  id: number;
  emoji: string;
  title: string;
  type: 'Event' | 'Promotion' | 'System' | 'Update';
  status: 'Active' | 'Draft';
  target: string;
}

interface SupportTicketRow {
  id: string;
  subject: string;
  user: string;
  priority: 'High' | 'Medium' | 'Low';
  status: 'Open' | 'In Progress' | 'Resolved';
  time: string;
}

interface FaqItem {
  id: string;
  question: string;
  answer: string;
}

const INITIAL_NOTICES: NoticeRow[] = [
  { id: 1, emoji: '🎉', title: 'New Year Special Event!', type: 'Event', status: 'Active', target: 'All Users' },
  { id: 2, emoji: '💎', title: 'Get Double Diamonds!', type: 'Promotion', status: 'Active', target: 'All Users' },
  { id: 3, emoji: '🛠️', title: 'Maintenance Notice', type: 'System', status: 'Draft', target: 'All Users' },
  { id: 4, emoji: '🏆', title: 'Tournament Starts Today!', type: 'Event', status: 'Active', target: 'Players' },
  { id: 5, emoji: '📢', title: 'New Feature Update', type: 'Update', status: 'Active', target: 'All Users' },
];

const INITIAL_MESSAGES = [
  { id: 1, user: 'Riya_Queen', initials: 'RQ', text: 'Thanks for your support! ❤️', time: '2m ago', folder: 'Inbox' },
  { id: 2, user: 'Gaming_Boy', initials: 'GB', text: 'Join our tournament!', time: '5m ago', folder: 'Sent' },
  { id: 3, user: 'Sweet_Dream', initials: 'SD', text: 'New gift available!', time: '8m ago', folder: 'Sent' },
  { id: 4, user: 'Bangla_Boss', initials: 'BB', text: 'Welcome to Fun Star!', time: '10m ago', folder: 'Inbox' },
];

const INITIAL_TICKETS: SupportTicketRow[] = [
  { id: '#ST-12485', subject: 'Payment not received', user: 'Riya_Queen', priority: 'High', status: 'Open', time: '2m ago' },
  { id: '#ST-12484', subject: 'Room not loading', user: 'Gaming_Boy', priority: 'Medium', status: 'Open', time: '5m ago' },
  { id: '#ST-12483', subject: 'Account blocked?', user: 'Sweet_Dream', priority: 'Low', status: 'Open', time: '10m ago' },
  { id: '#ST-12482', subject: 'Gift not received', user: 'Bangla_Boss', priority: 'Medium', status: 'In Progress', time: '12m ago' },
  { id: '#ST-12481', subject: 'Bug in game', user: 'Cute_Pakhi', priority: 'Low', status: 'Resolved', time: '15m ago' },
];

const INITIAL_FAQS: FaqItem[] = [
  { id: 'FAQ-1', question: 'How to get diamonds?', answer: 'Open Wallet > Diamond Store and purchase via Google Play Billing.' },
  { id: 'FAQ-2', question: 'How to become a host?', answer: 'Apply under Profile > Host Center and complete KYC verification.' },
  { id: 'FAQ-3', question: 'How to join a game?', answer: 'Tap the Games tab to join Ludo Multiplayer or 1v1 Battle rooms.' },
  { id: 'FAQ-4', question: 'Why my account is banned?', answer: 'Accounts violating community safety guidelines may be suspended.' },
  { id: 'FAQ-5', question: 'How to withdraw money?', answer: 'Verified hosts can withdraw available earnings from Host Earnings > Withdraw.' },
];

const FEEDBACK_CHART = [
  { day: 'Mon', v: 42 },
  { day: 'Tue', v: 58 },
  { day: 'Wed', v: 64 },
  { day: 'Thu', v: 60 },
  { day: 'Fri', v: 74 },
  { day: 'Sat', v: 82 },
  { day: 'Sun', v: 94 },
];

export function CommunicationSupportModule() {
  const [notices, setNotices] = useState<NoticeRow[]>(INITIAL_NOTICES);
  const [noticeTypeFilter, setNoticeTypeFilter] = useState<string>('All');
  const [messages, setMessages] = useState(INITIAL_MESSAGES);
  const [msgTab, setMsgTab] = useState<'All' | 'Inbox' | 'Sent'>('All');
  const [tickets, setTickets] = useState<SupportTicketRow[]>(INITIAL_TICKETS);
  const [ticketTab, setTicketTab] = useState<'Open' | 'In Progress' | 'Resolved'>('Open');
  const [faqs, setFaqs] = useState<FaqItem[]>(INITIAL_FAQS);
  const [toast, setToast] = useState<string | null>(null);

  // Live Push Notification Composer
  const [pushTitle, setPushTitle] = useState('Get Double Diamonds!');
  const [pushBody, setPushBody] = useState('Exclusive offer for you!');
  const [pushAudience, setPushAudience] = useState('All Users');

  // Modals
  const [showAddNotice, setShowAddNotice] = useState(false);
  const [noticeForm, setNoticeForm] = useState({ title: '', type: 'Event' as NoticeRow['type'], target: 'All Users' });
  const [showComposeMsg, setShowComposeMsg] = useState(false);
  const [composeForm, setComposeForm] = useState({ user: 'Riya_Queen', text: '' });
  const [activeTicket, setActiveTicket] = useState<SupportTicketRow | null>(null);
  const [ticketReply, setTicketReply] = useState('');
  const [showFaqModal, setShowFaqModal] = useState(false);
  const [newFaqQ, setNewFaqQ] = useState('');

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 4000);
  };

  const handleSendPush = (e: React.FormEvent) => {
    e.preventDefault();
    if (!pushTitle.trim() || !pushBody.trim()) return;
    notify(`Push Notification "${pushTitle}" queued via FCM for ${pushAudience}.`);
  };

  const handleAddNotice = (e: React.FormEvent) => {
    e.preventDefault();
    if (!noticeForm.title.trim()) return;
    const item: NoticeRow = {
      id: notices.length + 1,
      emoji: '📢',
      title: noticeForm.title.trim(),
      type: noticeForm.type,
      status: 'Active',
      target: noticeForm.target,
    };
    setNotices((prev) => [item, ...prev]);
    setNoticeForm({ title: '', type: 'Event', target: 'All Users' });
    setShowAddNotice(false);
    notify(`Published new notice "${item.title}".`);
  };

  const handleSendMessage = (e: React.FormEvent) => {
    e.preventDefault();
    if (!composeForm.text.trim()) return;
    setMessages((prev) => [
      {
        id: Date.now(),
        user: composeForm.user,
        initials: composeForm.user.slice(0, 2).toUpperCase(),
        text: composeForm.text.trim(),
        time: 'Just now',
        folder: 'Sent',
      },
      ...prev,
    ]);
    setComposeForm({ user: 'Riya_Queen', text: '' });
    setShowComposeMsg(false);
    notify(`Sent in-app message to ${composeForm.user}.`);
  };

  const handleResolveTicket = (ticket: SupportTicketRow) => {
    setTickets((prev) =>
      prev.map((t) => (t.id === ticket.id ? { ...t, status: 'Resolved' } : t))
    );
    setActiveTicket(null);
    setTicketReply('');
    notify(`Replied & resolved support ticket ${ticket.id}.`);
  };

  const filteredNotices = notices.filter(
    (n) => noticeTypeFilter === 'All' || n.type === noticeTypeFilter
  );
  const filteredMessages = messages.filter(
    (m) => msgTab === 'All' || m.folder === msgTab
  );
  const filteredTickets = tickets.filter((t) => t.status === ticketTab);

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#9333EA] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <MessageSquare className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Communication &amp; Support
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Manage notices, notifications, messages and user support.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">Communication &amp; Support</span>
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
            <span className="text-xs font-semibold text-purple-100">Total Notices</span>
            <Megaphone className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">{243 + notices.length}</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.5%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#06B6D4] to-[#2563EB] shadow-md shadow-blue-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-cyan-100">Push Notifications</span>
            <Bell className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">1.2M</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +18.7%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Messages Sent</span>
            <Mail className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">3.5M</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +16.3%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">Support Tickets</span>
            <Ticket className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">12,480</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +10.1%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#EC4899] to-[#E11D48] shadow-md shadow-pink-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-pink-100">User Feedback</span>
            <ThumbsUp className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">98.7%</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +2.3%
          </div>
        </div>
      </div>

      {/* Row 1: Notice Management + Push Notifications (with Phone Preview) + In-App Messages */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Notice Management (5 cols) */}
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3.5">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Megaphone className="w-4 h-4 text-[#7138F5]" />
              Notice Management
            </h2>
            <button
              onClick={() => setShowAddNotice(true)}
              className="inline-flex items-center gap-1 px-3 py-1.5 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] cursor-pointer"
            >
              <Plus className="w-3.5 h-3.5" /> Add Notice
            </button>
          </div>

          <div className="flex items-center gap-2 flex-wrap">
            <select
              value={noticeTypeFilter}
              onChange={(e) => setNoticeTypeFilter(e.target.value)}
              className="px-2.5 py-1.5 rounded-xl border border-slate-200 text-xs font-semibold text-slate-700 bg-white"
            >
              <option value="All">All Types</option>
              <option value="Event">Event</option>
              <option value="Promotion">Promotion</option>
              <option value="System">System</option>
              <option value="Update">Update</option>
            </select>
            <span className="px-2.5 py-1.5 rounded-xl bg-slate-100 text-[11px] font-bold text-slate-600">
              All Platforms · Last 30 Days
            </span>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400">
                  <th className="py-2">Title</th>
                  <th className="py-2">Type</th>
                  <th className="py-2">Status</th>
                  <th className="py-2 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {filteredNotices.map((n) => (
                  <tr key={n.id} className="hover:bg-slate-50/70">
                    <td className="py-2.5 font-bold text-[#17103D]">
                      <span className="mr-1.5">{n.emoji}</span>
                      {n.title}
                    </td>
                    <td className="py-2.5">
                      <span className="px-2 py-0.5 rounded-full text-[10px] font-bold bg-indigo-50 text-indigo-700">
                        {n.type}
                      </span>
                    </td>
                    <td className="py-2.5">
                      <span
                        className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${
                          n.status === 'Active'
                            ? 'bg-emerald-50 text-emerald-700'
                            : 'bg-slate-100 text-slate-600'
                        }`}
                      >
                        ● {n.status}
                      </span>
                    </td>
                    <td className="py-2.5 text-right">
                      <div className="inline-flex items-center gap-1">
                        <button
                          onClick={() => notify(`Previewing notice: ${n.title}`)}
                          className="p-1 rounded-md text-blue-600 hover:bg-blue-50 cursor-pointer"
                        >
                          <Eye className="w-3.5 h-3.5" />
                        </button>
                        <button
                          onClick={() =>
                            setNotices((prev) =>
                              prev.map((x) =>
                                x.id === n.id
                                  ? { ...x, status: x.status === 'Active' ? 'Draft' : 'Active' }
                                  : x
                              )
                            )
                          }
                          title="Toggle Draft/Active"
                          className="p-1 rounded-md text-purple-600 hover:bg-purple-50 cursor-pointer"
                        >
                          <Edit3 className="w-3.5 h-3.5" />
                        </button>
                        <button
                          onClick={() => {
                            setNotices((prev) => prev.filter((x) => x.id !== n.id));
                            notify(`Deleted notice "${n.title}".`);
                          }}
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

        {/* Push Notifications with Live Phone Preview (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3.5">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Bell className="w-4 h-4 text-[#7138F5]" />
              Push Notifications
            </h2>
            <span className="text-[11px] font-bold text-[#7138F5]">FCM Ready</span>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 items-center">
            {/* Live Phone Lock-Screen Preview */}
            <div className="rounded-[24px] border-4 border-slate-800 bg-gradient-to-b from-[#1E1B4B] via-[#312E81] to-[#2563EB] p-3 text-white h-56 flex flex-col justify-between shadow-lg">
              <div className="text-center pt-2">
                <div className="text-2xl font-black tracking-tight">9:41</div>
                <div className="text-[10px] text-blue-200">Mon, Dec 30</div>
              </div>
              <div className="rounded-xl bg-white/95 text-[#17103D] p-2.5 shadow-md">
                <div className="flex items-center justify-between text-[9px] text-slate-400 mb-0.5">
                  <span className="font-extrabold text-[#7138F5]">Fun Star</span>
                  <span>now</span>
                </div>
                <div className="text-[11px] font-extrabold truncate">{pushTitle || 'Notification Title'}</div>
                <div className="text-[10px] text-slate-600 line-clamp-2">{pushBody || 'Message preview...'}</div>
              </div>
            </div>

            {/* Composer Form */}
            <form onSubmit={handleSendPush} className="space-y-2.5 text-xs">
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Title *</label>
                <input
                  required
                  type="text"
                  value={pushTitle}
                  onChange={(e) => setPushTitle(e.target.value)}
                  className="w-full px-2.5 py-1.5 rounded-xl border border-slate-200 text-xs"
                />
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Message *</label>
                <textarea
                  required
                  rows={2}
                  value={pushBody}
                  onChange={(e) => setPushBody(e.target.value)}
                  className="w-full px-2.5 py-1.5 rounded-xl border border-slate-200 text-xs"
                />
              </div>
              <div>
                <label className="block text-[11px] font-bold text-slate-600 mb-1">Target Audience</label>
                <select
                  value={pushAudience}
                  onChange={(e) => setPushAudience(e.target.value)}
                  className="w-full px-2.5 py-1.5 rounded-xl border border-slate-200 text-xs bg-white"
                >
                  <option>All Users</option>
                  <option>VIP &amp; SVIP Users</option>
                  <option>Active Hosts</option>
                  <option>Bangladesh Users</option>
                  <option>India Users</option>
                </select>
              </div>
              <button
                type="submit"
                className="w-full py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] flex items-center justify-center gap-1.5 cursor-pointer"
              >
                <Send className="w-3.5 h-3.5" /> Send Notification
              </button>
            </form>
          </div>
        </div>

        {/* In-App Messages (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between space-y-3">
          <div className="space-y-3">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <MessageSquare className="w-4 h-4 text-[#7138F5]" />
              In-App Messages
            </h2>
            <div className="grid grid-cols-3 gap-1 bg-slate-100 p-1 rounded-xl">
              {(['All', 'Inbox', 'Sent'] as const).map((t) => (
                <button
                  key={t}
                  onClick={() => setMsgTab(t)}
                  className={`py-1 rounded-lg text-[11px] font-bold cursor-pointer ${
                    msgTab === t ? 'bg-[#7138F5] text-white' : 'text-slate-600'
                  }`}
                >
                  {t}
                </button>
              ))}
            </div>
            <div className="space-y-2">
              {filteredMessages.slice(0, 4).map((m) => (
                <div key={m.id} className="flex items-center justify-between gap-2 p-2 rounded-xl bg-slate-50/70 text-xs">
                  <div className="flex items-center gap-2 min-w-0">
                    <span className="w-7 h-7 rounded-full bg-purple-100 text-[#7138F5] text-[10px] font-extrabold flex items-center justify-center shrink-0">
                      {m.initials}
                    </span>
                    <div className="min-w-0">
                      <div className="font-bold text-[#17103D] truncate">{m.user}</div>
                      <div className="text-[10px] text-slate-500 truncate">{m.text}</div>
                    </div>
                  </div>
                  <span className="text-[10px] text-slate-400 shrink-0">{m.time}</span>
                </div>
              ))}
            </div>
          </div>
          <button
            onClick={() => setShowComposeMsg(true)}
            className="w-full py-2 rounded-xl bg-purple-50 text-[#7138F5] hover:bg-purple-100 text-xs font-bold flex items-center justify-center gap-1.5 cursor-pointer"
          >
            <Send className="w-3.5 h-3.5" /> Compose Message
          </button>
        </div>
      </div>

      {/* Row 2: Support Tickets + FAQ Management + Help Center + Feedback Management */}
      <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-12 gap-5">
        {/* Support Tickets (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Headphones className="w-4 h-4 text-[#7138F5]" />
            Support Tickets
          </h2>
          <div className="grid grid-cols-3 gap-1 bg-slate-100 p-1 rounded-xl">
            {(['Open', 'In Progress', 'Resolved'] as const).map((t) => (
              <button
                key={t}
                onClick={() => setTicketTab(t)}
                className={`py-1 rounded-lg text-[10px] font-bold cursor-pointer ${
                  ticketTab === t ? 'bg-[#7138F5] text-white' : 'text-slate-600'
                }`}
              >
                {t}
              </button>
            ))}
          </div>
          <div className="space-y-2">
            {filteredTickets.map((t) => (
              <button
                key={t.id}
                onClick={() => setActiveTicket(t)}
                className="w-full flex items-center justify-between gap-2 p-2 rounded-xl bg-slate-50 hover:bg-purple-50/60 text-left text-xs cursor-pointer"
              >
                <div className="min-w-0">
                  <div className="font-bold text-[#17103D] truncate">
                    <span className="text-slate-400 mr-1">{t.id}</span>
                    {t.subject}
                  </div>
                  <div className="text-[10px] text-slate-400">{t.user} · {t.time}</div>
                </div>
                <span
                  className={`px-2 py-0.5 rounded-full text-[10px] font-bold shrink-0 ${
                    t.priority === 'High'
                      ? 'bg-rose-100 text-rose-700'
                      : t.priority === 'Medium'
                      ? 'bg-amber-100 text-amber-700'
                      : 'bg-blue-100 text-blue-700'
                  }`}
                >
                  {t.priority}
                </span>
              </button>
            ))}
          </div>
        </div>

        {/* FAQ Management (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between space-y-3">
          <div className="space-y-2.5">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <BookOpen className="w-4 h-4 text-[#7138F5]" />
              FAQ Management
            </h2>
            <div className="space-y-2">
              {faqs.slice(0, 5).map((f) => (
                <div key={f.id} className="flex items-start gap-2 text-xs text-slate-700">
                  <HelpCircle className="w-3.5 h-3.5 text-blue-600 shrink-0 mt-0.5" />
                  <span className="font-semibold">Q: {f.question}</span>
                </div>
              ))}
            </div>
          </div>
          <button
            onClick={() => setShowFaqModal(true)}
            className="w-full py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] cursor-pointer"
          >
            Manage FAQ →
          </button>
        </div>

        {/* Help Center (3 cols) */}
        <div className="xl:col-span-3 bg-gradient-to-b from-indigo-50 to-purple-50 rounded-2xl border border-purple-200/70 p-5 flex flex-col items-center justify-center text-center space-y-3">
          <div className="w-16 h-16 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#2563EB] text-white flex items-center justify-center shadow-lg">
            <Headphones className="w-8 h-8" />
          </div>
          <div>
            <h2 className="text-base font-extrabold text-[#17103D]">Need Help?</h2>
            <p className="text-xs text-slate-600 mt-1">
              Our support team is always here for you! Manage CS rooms &amp; live escalations.
            </p>
          </div>
          <button
            onClick={() => notify('Opened Live Customer Support Room Console.')}
            className="px-5 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] cursor-pointer"
          >
            Contact Support →
          </button>
        </div>

        {/* Feedback Management (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Star className="w-4 h-4 text-amber-500" />
            Feedback Management
          </h2>
          <div className="flex items-center gap-3">
            <div className="w-16 h-16 rounded-full border-4 border-emerald-500 flex flex-col items-center justify-center shrink-0">
              <span className="text-xs font-black text-[#17103D]">98.7%</span>
              <span className="text-[9px] text-emerald-600 font-bold">Positive</span>
            </div>
            <div className="space-y-1 text-[11px] flex-1">
              <div className="flex justify-between font-bold text-slate-700">
                <span>🟢 Positive</span> <span>98.7%</span>
              </div>
              <div className="flex justify-between font-semibold text-slate-500">
                <span>🟠 Neutral</span> <span>0.8%</span>
              </div>
              <div className="flex justify-between font-semibold text-slate-500">
                <span>🔴 Negative</span> <span>0.5%</span>
              </div>
            </div>
          </div>
          <div className="h-24 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={FEEDBACK_CHART}>
                <XAxis dataKey="day" tick={{ fontSize: 10, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <Tooltip contentStyle={{ borderRadius: 8, fontSize: 11 }} />
                <Bar dataKey="v" fill="#8B5CF6" radius={[4, 4, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>
      </div>

      {/* Add Notice Modal */}
      {showAddNotice && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <form onSubmit={handleAddNotice} className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">Create Global Notice</h3>
              <button type="button" onClick={() => setShowAddNotice(false)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <div className="space-y-3 text-xs">
              <input required type="text" value={noticeForm.title} onChange={(e) => setNoticeForm((f) => ({ ...f, title: e.target.value }))} placeholder="Notice Title" className="w-full px-3 py-2 rounded-xl border border-slate-200" />
              <select value={noticeForm.type} onChange={(e) => setNoticeForm((f) => ({ ...f, type: e.target.value as NoticeRow['type'] }))} className="w-full px-3 py-2 rounded-xl border border-slate-200 bg-white">
                <option value="Event">Event</option>
                <option value="Promotion">Promotion</option>
                <option value="System">System</option>
                <option value="Update">Update</option>
              </select>
            </div>
            <div className="flex justify-end gap-2">
              <button type="button" onClick={() => setShowAddNotice(false)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Cancel</button>
              <button type="submit" className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer">Publish Notice</button>
            </div>
          </form>
        </div>
      )}

      {/* Compose Message Modal */}
      {showComposeMsg && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <form onSubmit={handleSendMessage} className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">Compose In-App Message</h3>
              <button type="button" onClick={() => setShowComposeMsg(false)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <div className="space-y-3 text-xs">
              <input required type="text" value={composeForm.user} onChange={(e) => setComposeForm((f) => ({ ...f, user: e.target.value }))} placeholder="Recipient Username" className="w-full px-3 py-2 rounded-xl border border-slate-200" />
              <textarea required rows={3} value={composeForm.text} onChange={(e) => setComposeForm((f) => ({ ...f, text: e.target.value }))} placeholder="Write message..." className="w-full px-3 py-2 rounded-xl border border-slate-200" />
            </div>
            <div className="flex justify-end gap-2">
              <button type="button" onClick={() => setShowComposeMsg(false)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Cancel</button>
              <button type="submit" className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer">Send</button>
            </div>
          </form>
        </div>
      )}

      {/* Ticket Reply Modal */}
      {activeTicket && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">
                Ticket {activeTicket.id} — {activeTicket.subject}
              </h3>
              <button onClick={() => setActiveTicket(null)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <textarea
              rows={3}
              value={ticketReply}
              onChange={(e) => setTicketReply(e.target.value)}
              placeholder="Write official support response..."
              className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs"
            />
            <div className="flex justify-end gap-2">
              <button onClick={() => setActiveTicket(null)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Close</button>
              <button onClick={() => handleResolveTicket(activeTicket)} className="px-4 py-2 rounded-xl bg-emerald-600 text-white text-xs font-bold cursor-pointer">
                Send &amp; Resolve
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Manage FAQ Modal */}
      {showFaqModal && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">Add Help Center FAQ</h3>
              <button onClick={() => setShowFaqModal(false)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <div className="flex gap-2">
              <input type="text" value={newFaqQ} onChange={(e) => setNewFaqQ(e.target.value)} placeholder="New FAQ question..." className="flex-1 px-3 py-2 rounded-xl border border-slate-200 text-xs" />
              <button
                onClick={() => {
                  if (!newFaqQ.trim()) return;
                  setFaqs((prev) => [{ id: `FAQ-${prev.length + 1}`, question: newFaqQ.trim(), answer: 'Updated via Admin Panel.' }, ...prev]);
                  setNewFaqQ('');
                  setShowFaqModal(false);
                  notify('Added new FAQ to Help Center.');
                }}
                className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer"
              >
                Add
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
