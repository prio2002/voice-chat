import { useState } from 'react';
import { Lock, Mic, MicOff, Power, Radio, Unlock, Users } from 'lucide-react';

interface LiveRoomRow {
  id: string;
  title: string;
  owner: string;
  category: string;
  speakers: number;
  listeners: number;
  locked: boolean;
  mutedAll: boolean;
  active: boolean;
}

const INITIAL_ROOMS: LiveRoomRow[] = [
  { id: 'RM-385540', title: 'Late Night Bangla Adda', owner: 'Riya_Queen', category: 'Chill', speakers: 6, listeners: 28, locked: false, mutedAll: false, active: true },
  { id: 'RM-385541', title: 'Butterfly Chill Zone', owner: 'Sweet_Dream', category: 'Activity', speakers: 5, listeners: 21, locked: false, mutedAll: false, active: true },
  { id: 'RM-385542', title: 'Acoustic Guitar & Singing', owner: 'Gaming_Boy', category: 'Music', speakers: 4, listeners: 19, locked: true, mutedAll: false, active: true },
  { id: 'RM-385543', title: 'Ludo Party Voice Arena', owner: 'Bangla_Boss', category: 'Gaming', speakers: 4, listeners: 14, locked: false, mutedAll: true, active: true },
];

export function VoiceRoomManagementModule() {
  const [rooms, setRooms] = useState<LiveRoomRow[]>(INITIAL_ROOMS);
  const [log, setLog] = useState<string>('All voice room moderation actions are logged.');

  const updateRoom = (id: string, patch: Partial<LiveRoomRow>, actionLabel: string) => {
    setRooms((prev) => prev.map((r) => (r.id === id ? { ...r, ...patch } : r)));
    setLog(`Authorized action: ${actionLabel} on room ${id}.`);
  };

  return (
    <div className="space-y-5">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div>
          <h1 className="text-2xl font-extrabold text-[#17103D]">
            Live Voice Room Management
          </h1>
          <p className="text-sm text-slate-500">
            Monitor active speaker seats, lock/unlock rooms, mute speakers, or disable rooms
          </p>
        </div>
        <span className="px-3 py-1.5 rounded-full bg-emerald-50 border border-emerald-200 text-[#10B981] text-xs font-extrabold self-start">
          {rooms.filter((r) => r.active).length} Live Rooms
        </span>
      </div>

      <div className="p-3 rounded-xl bg-purple-50 border border-purple-200 text-xs font-semibold text-[#7138F5]">
        {log}
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        {rooms.map((r) => (
          <div
            key={r.id}
            className={`bg-white rounded-2xl p-5 border shadow-xs space-y-3 ${
              r.active ? 'border-slate-200/80' : 'border-red-200 opacity-75'
            }`}
          >
            <div className="flex items-start justify-between gap-2">
              <div>
                <div className="flex items-center gap-2">
                  <Radio className={`w-4 h-4 ${r.active ? 'text-[#10B981]' : 'text-slate-400'}`} />
                  <h3 className="font-extrabold text-sm text-[#17103D]">{r.title}</h3>
                </div>
                <p className="text-xs text-slate-500 mt-0.5">
                  {r.id} • Host: <strong>{r.owner}</strong> • {r.category}
                </p>
              </div>
              <span className={`px-2.5 py-0.5 rounded-full text-[10px] font-extrabold ${r.active ? 'bg-emerald-50 text-[#10B981]' : 'bg-red-50 text-[#EF4444]'}`}>
                {r.active ? 'LIVE' : 'DISABLED'}
              </span>
            </div>

            <div className="flex items-center gap-4 text-xs font-bold text-slate-600">
              <span className="inline-flex items-center gap-1"><Mic className="w-3.5 h-3.5 text-[#7138F5]" /> {r.speakers}/8 Seats</span>
              <span className="inline-flex items-center gap-1"><Users className="w-3.5 h-3.5 text-[#2563EB]" /> {r.listeners} Listeners</span>
            </div>

            <div className="flex flex-wrap gap-2 pt-2 border-t border-slate-100">
              <button
                type="button"
                onClick={() => updateRoom(r.id, { locked: !r.locked }, r.locked ? 'Unlocked' : 'Locked')}
                className="inline-flex items-center gap-1 px-3 py-1.5 rounded-xl bg-[#F4F6FC] hover:bg-slate-200 text-xs font-bold text-[#17103D] cursor-pointer"
              >
                {r.locked ? <Unlock className="w-3.5 h-3.5" /> : <Lock className="w-3.5 h-3.5" />}
                {r.locked ? 'Unlock' : 'Lock'}
              </button>
              <button
                type="button"
                onClick={() => updateRoom(r.id, { mutedAll: !r.mutedAll }, r.mutedAll ? 'Unmuted All' : 'Muted All')}
                className="inline-flex items-center gap-1 px-3 py-1.5 rounded-xl bg-amber-50 hover:bg-amber-100 text-xs font-bold text-amber-800 cursor-pointer"
              >
                {r.mutedAll ? <Mic className="w-3.5 h-3.5" /> : <MicOff className="w-3.5 h-3.5" />}
                {r.mutedAll ? 'Unmute All' : 'Mute All'}
              </button>
              <button
                type="button"
                onClick={() => updateRoom(r.id, { active: !r.active }, r.active ? 'Disabled' : 'Enabled')}
                className="inline-flex items-center gap-1 px-3 py-1.5 rounded-xl bg-red-50 hover:bg-red-100 text-xs font-bold text-[#EF4444] cursor-pointer ml-auto"
              >
                <Power className="w-3.5 h-3.5" />
                {r.active ? 'Disable' : 'Enable'}
              </button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
