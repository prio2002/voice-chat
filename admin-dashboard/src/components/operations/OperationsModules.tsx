import { useState, type FormEvent } from 'react';
import {
  CheckCircle2,
  Crown,
  Gamepad2,
  Gift,
  Image as ImageIcon,
  Megaphone,
  MessageSquare,
  Plus,
  Settings,
  ShieldAlert,
  Sparkles,
  Trash2,
  XCircle,
} from 'lucide-react';

// 1. MOMENTS MODERATION
export function MomentsModerationModule() {
  const [posts, setPosts] = useState([
    { id: 'MOM-101', author: 'Nadia_Islam', type: 'Photo', caption: 'Evening acoustic session in Dhaka 🎸', likes: 342, status: 'Approved', featured: true },
    { id: 'MOM-102', author: 'Rafi_Hasan', type: 'Photo', caption: 'Late night voice adda vibes!', likes: 198, status: 'Pending', featured: false },
    { id: 'MOM-103', author: 'Spam_User9', type: 'Photo', caption: 'Suspicious external link promo...', likes: 2, status: 'Reported', featured: false },
  ]);

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-extrabold text-[#17103D]">Moments Moderation</h1>
        <p className="text-sm text-slate-500">Approve, feature, reject, or remove user photo &amp; video moments</p>
      </div>
      <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
        <table className="w-full text-left border-collapse min-w-[640px] text-xs">
          <thead>
            <tr className="border-b border-slate-100 text-slate-400 uppercase text-[11px]">
              <th className="py-2">Post</th>
              <th className="py-2">Author</th>
              <th className="py-2">Likes</th>
              <th className="py-2">Status</th>
              <th className="py-2 text-right">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {posts.map((p) => (
              <tr key={p.id}>
                <td className="py-3 font-bold text-[#17103D] flex items-center gap-2">
                  <ImageIcon className="w-4 h-4 text-[#7138F5]" />
                  <span>{p.caption}</span>
                </td>
                <td className="py-3 text-slate-600">{p.author}</td>
                <td className="py-3 font-bold">{p.likes} ❤️</td>
                <td className="py-3">
                  <span className={`px-2 py-0.5 rounded-full font-bold text-[10px] ${p.status === 'Approved' ? 'bg-emerald-50 text-[#10B981]' : p.status === 'Reported' ? 'bg-red-50 text-[#EF4444]' : 'bg-amber-50 text-amber-700'}`}>
                    {p.status}{p.featured ? ' • Featured' : ''}
                  </span>
                </td>
                <td className="py-3 text-right">
                  <div className="inline-flex gap-1.5">
                    <button type="button" onClick={() => setPosts((prev) => prev.map((x) => (x.id === p.id ? { ...x, status: 'Approved' } : x)))} className="px-2.5 py-1 rounded-lg bg-emerald-50 text-[#10B981] font-bold cursor-pointer">
                      Approve
                    </button>
                    <button type="button" onClick={() => setPosts((prev) => prev.map((x) => (x.id === p.id ? { ...x, featured: !x.featured } : x)))} className="px-2.5 py-1 rounded-lg bg-purple-50 text-[#7138F5] font-bold cursor-pointer">
                      {p.featured ? 'Unfeature' : 'Feature'}
                    </button>
                    <button type="button" onClick={() => setPosts((prev) => prev.filter((x) => x.id !== p.id))} className="p-1.5 rounded-lg bg-red-50 text-[#EF4444] cursor-pointer" title="Remove">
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
  );
}

// 2. GAMES, LUDO & REWARDS / EVENTS
export function GamesAndRewardsModule() {
  const [events, setEvents] = useState([
    { id: 'EV-1', name: 'Weekly Ludo Championship', type: 'Ludo Tournament', rewardPool: '50,000 💎', active: true },
    { id: 'EV-2', name: 'Pretty ID Auction (666666)', type: 'Pretty ID Event', rewardPool: 'Exclusive IDs', active: true },
    { id: 'EV-3', name: 'CP Arena Winter Cup', type: 'CP Arena', rewardPool: 'Royal Frames', active: true },
    { id: 'EV-4', name: '5-Star Host Weekly Bonus', type: 'Room Reward', rewardPool: '৳ 25,000', active: true },
  ]);

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-extrabold text-[#17103D]">Games, Ludo &amp; Rewards</h1>
        <p className="text-sm text-slate-500">Ludo analytics, Weekly Room Rewards, Pretty ID Events, CP Arena &amp; 5-Star Rewards</p>
      </div>
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        {[
          { label: 'Total Ludo Matches', value: '48,920' },
          { label: 'Active Players Today', value: '6,412' },
          { label: 'Weekly Reward Pool', value: '50,000 💎' },
          { label: 'Active Events', value: `${events.filter((e) => e.active).length}` },
        ].map((k) => (
          <div key={k.label} className="bg-white rounded-2xl p-4 border border-slate-200/70 shadow-xs">
            <div className="text-xs font-bold text-slate-500">{k.label}</div>
            <div className="text-xl font-extrabold text-[#17103D] mt-1">{k.value}</div>
          </div>
        ))}
      </div>
      <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs space-y-3">
        <div className="flex items-center gap-2 text-sm font-extrabold text-[#17103D]">
          <Gamepad2 className="w-4 h-4 text-[#7138F5]" /> Active Events &amp; Reward Tiers
        </div>
        {events.map((ev) => (
          <div key={ev.id} className="flex items-center justify-between p-3.5 rounded-xl bg-[#F4F6FC] text-xs">
            <div>
              <div className="font-extrabold text-[#17103D]">{ev.name}</div>
              <div className="text-slate-500">{ev.type} • Pool: {ev.rewardPool}</div>
            </div>
            <button
              type="button"
              onClick={() => setEvents((prev) => prev.map((x) => (x.id === ev.id ? { ...x, active: !x.active } : x)))}
              className={`px-3 py-1 rounded-full font-bold cursor-pointer ${ev.active ? 'bg-emerald-50 text-[#10B981]' : 'bg-slate-200 text-slate-500'}`}
            >
              {ev.active ? 'Active' : 'Paused'}
            </button>
          </div>
        ))}
      </div>
    </div>
  );
}

// 3. GIFTS & VIP / SVIP MANAGEMENT
export function GiftsAndVipModule() {
  const [gifts, setGifts] = useState([
    { id: 'G-1', name: 'Rose', emoji: '🌹', price: 10, category: 'Classic', active: true },
    { id: 'G-2', name: 'Crown', emoji: '👑', price: 99, category: 'Royal', active: true },
    { id: 'G-3', name: 'Sports Car', emoji: '🏎️', price: 500, category: 'Luxury', active: true },
    { id: 'G-4', name: 'Galaxy Rocket', emoji: '🚀', price: 1000, category: 'Mythic', active: true },
  ]);
  const [giftName, setGiftName] = useState('');
  const [giftPrice, setGiftPrice] = useState('150');

  const addGift = (e: FormEvent) => {
    e.preventDefault();
    if (!giftName.trim()) return;
    setGifts((prev) => [
      ...prev,
      { id: `G-${prev.length + 1}`, name: giftName.trim(), emoji: '🎁', price: Number(giftPrice) || 50, category: 'Special', active: true },
    ]);
    setGiftName('');
  };

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-extrabold text-[#17103D]">Gift Catalog &amp; VIP / SVIP</h1>
        <p className="text-sm text-slate-500">Manage virtual gifts, pricing, and VIP / SVIP membership tiers</p>
      </div>
      <form onSubmit={addGift} className="bg-white rounded-2xl p-4 border border-slate-200/70 shadow-xs flex flex-wrap gap-3 items-end">
        <div className="flex-1 min-w-[180px]">
          <label className="block text-[11px] font-bold text-slate-500 mb-1">New Gift Name</label>
          <input value={giftName} onChange={(e) => setGiftName(e.target.value)} placeholder="e.g. Golden Swan" className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold" />
        </div>
        <div className="w-32">
          <label className="block text-[11px] font-bold text-slate-500 mb-1">Price (💎)</label>
          <input type="number" value={giftPrice} onChange={(e) => setGiftPrice(e.target.value)} className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold" />
        </div>
        <button type="submit" className="inline-flex items-center gap-1.5 px-4 py-2.5 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer">
          <Plus className="w-4 h-4" /> Add Gift
        </button>
      </form>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs space-y-2.5">
          <div className="flex items-center gap-2 text-sm font-extrabold text-[#17103D]">
            <Gift className="w-4 h-4 text-[#EC4899]" /> Virtual Gift Catalog
          </div>
          {gifts.map((g) => (
            <div key={g.id} className="flex items-center justify-between p-3 rounded-xl bg-[#F4F6FC] text-xs">
              <span className="font-bold text-[#17103D]">{g.emoji} {g.name} ({g.price} 💎)</span>
              <button
                type="button"
                onClick={() => setGifts((prev) => prev.map((x) => (x.id === g.id ? { ...x, active: !x.active } : x)))}
                className={`px-2.5 py-1 rounded-full font-bold cursor-pointer ${g.active ? 'bg-emerald-50 text-[#10B981]' : 'bg-slate-200 text-slate-500'}`}
              >
                {g.active ? 'Active' : 'Hidden'}
              </button>
            </div>
          ))}
        </div>
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs space-y-2.5">
          <div className="flex items-center gap-2 text-sm font-extrabold text-[#17103D]">
            <Crown className="w-4 h-4 text-amber-500" /> VIP &amp; SVIP Tiers (30-Day Duration)
          </div>
          {[
            { tier: 'VIP+', target: '100,000 💎', perks: '4 Exclusive Perks' },
            { tier: 'SVIP 1', target: '300,000 💎', perks: '6 Exclusive Perks' },
            { tier: 'SVIP 3', target: '1,200,000 💎', perks: 'Room Lock + Anti-Kick' },
            { tier: 'SVIP 5', target: '2,600,000 💎', perks: 'All 15 Royal Perks + DIY BG' },
          ].map((v) => (
            <div key={v.tier} className="flex items-center justify-between p-3 rounded-xl bg-[#F4F6FC] text-xs">
              <span className="font-extrabold text-[#17103D]">{v.tier}</span>
              <span className="text-slate-600">{v.perks}</span>
              <span className="font-bold text-[#7138F5]">{v.target}</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

// 4. COMMUNICATION, NOTICES & CUSTOMER SUPPORT
export function CommunicationSupportModule() {
  const [noticeText, setNoticeText] = useState('');
  const [notices, setNotices] = useState([
    'Global Notice: Welcome to Fun Star v0.9.2! Enjoy Ludo & Voice Party.',
  ]);
  const [tickets, setTickets] = useState([
    { id: 'TK-401', user: 'Riya_Queen', subject: 'SVIP Frame activation question', priority: 'High', status: 'Open' },
    { id: 'TK-402', user: 'Gaming_Boy', subject: 'Ludo room invite link inquiry', priority: 'Normal', status: 'Resolved' },
  ]);

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-extrabold text-[#17103D]">Notices &amp; Customer Support</h1>
        <p className="text-sm text-slate-500">Publish global/country notices, push announcements, and resolve support tickets</p>
      </div>
      <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs space-y-3">
        <div className="flex items-center gap-2 text-sm font-extrabold text-[#17103D]">
          <Megaphone className="w-4 h-4 text-[#7138F5]" /> Publish Global / Country Notice
        </div>
        <div className="flex gap-2">
          <input value={noticeText} onChange={(e) => setNoticeText(e.target.value)} placeholder="Type announcement or push notification..." className="flex-1 px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold" />
          <button
            type="button"
            onClick={() => {
              if (!noticeText.trim()) return;
              setNotices((prev) => [noticeText.trim(), ...prev]);
              setNoticeText('');
            }}
            className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer"
          >
            Publish
          </button>
        </div>
        {notices.map((n, i) => (
          <div key={i} className="p-3 rounded-xl bg-[#F4F6FC] text-xs font-medium text-slate-700">{n}</div>
        ))}
      </div>

      <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs space-y-3">
        <div className="flex items-center gap-2 text-sm font-extrabold text-[#17103D]">
          <MessageSquare className="w-4 h-4 text-[#2563EB]" /> Support Tickets
        </div>
        {tickets.map((t) => (
          <div key={t.id} className="flex items-center justify-between p-3 rounded-xl bg-[#F4F6FC] text-xs">
            <div>
              <div className="font-bold text-[#17103D]">{t.id} • {t.subject}</div>
              <div className="text-slate-500">User: {t.user} • Priority: {t.priority}</div>
            </div>
            <button
              type="button"
              onClick={() => setTickets((prev) => prev.map((x) => (x.id === t.id ? { ...x, status: x.status === 'Open' ? 'Resolved' : 'Open' } : x)))}
              className={`px-3 py-1 rounded-full font-bold cursor-pointer ${t.status === 'Resolved' ? 'bg-emerald-50 text-[#10B981]' : 'bg-amber-50 text-amber-700'}`}
            >
              {t.status === 'Resolved' ? <CheckCircle2 className="w-3.5 h-3.5 inline mr-1" /> : <XCircle className="w-3.5 h-3.5 inline mr-1" />}
              {t.status}
            </button>
          </div>
        ))}
      </div>
    </div>
  );
}

// 5. SYSTEM SETTINGS & AUDIT LOGS
export function SystemControlModule() {
  const [maintenanceMode, setMaintenanceMode] = useState(false);
  const [forceUpdate, setForceUpdate] = useState(false);
  const [minVersion, setMinVersion] = useState('0.9.1');
  const [savedMsg, setSavedMsg] = useState<string | null>(null);

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-extrabold text-[#17103D]">System Settings &amp; Security Logs</h1>
        <p className="text-sm text-slate-500">App version control, maintenance mode, security policies, and immutable audit logs</p>
      </div>
      <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs space-y-4 text-xs">
        <div className="flex items-center gap-2 text-sm font-extrabold text-[#17103D]">
          <Settings className="w-4 h-4 text-[#7138F5]" /> General &amp; Release Control
        </div>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-3">
          <label className="flex items-center justify-between p-3.5 rounded-xl bg-[#F4F6FC] font-bold">
            <span>Maintenance Mode</span>
            <input type="checkbox" checked={maintenanceMode} onChange={(e) => setMaintenanceMode(e.target.checked)} />
          </label>
          <label className="flex items-center justify-between p-3.5 rounded-xl bg-[#F4F6FC] font-bold">
            <span>Force App Update</span>
            <input type="checkbox" checked={forceUpdate} onChange={(e) => setForceUpdate(e.target.checked)} />
          </label>
          <div className="flex items-center justify-between p-3.5 rounded-xl bg-[#F4F6FC] font-bold">
            <span>Min Version</span>
            <input value={minVersion} onChange={(e) => setMinVersion(e.target.value)} className="w-20 px-2 py-1 rounded-lg border border-slate-300 bg-white text-right" />
          </div>
        </div>
        <button
          type="button"
          onClick={() => setSavedMsg(`Settings saved (Min v${minVersion}, Maintenance: ${maintenanceMode ? 'ON' : 'OFF'}).`)}
          className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-[#17103D] text-white font-bold cursor-pointer"
        >
          <Sparkles className="w-4 h-4" /> Save System Settings
        </button>
        {savedMsg && <div className="p-2.5 rounded-xl bg-emerald-50 text-emerald-800 font-bold">{savedMsg}</div>}
      </div>

      <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs space-y-2.5">
        <div className="flex items-center gap-2 text-sm font-extrabold text-[#17103D]">
          <ShieldAlert className="w-4 h-4 text-[#EF4444]" /> Immutable Security &amp; Audit Logs
        </div>
        {[
          'Super Admin enabled RLS policies on all 18 financial & growth tables.',
          'Payment gateways locked in DISABLED state until merchant approval.',
          'Database backup status: Healthy (Supabase automated snapshots).',
        ].map((l, i) => (
          <div key={i} className="p-3 rounded-xl bg-[#F4F6FC] text-xs font-medium text-slate-700">{l}</div>
        ))}
      </div>
    </div>
  );
}
