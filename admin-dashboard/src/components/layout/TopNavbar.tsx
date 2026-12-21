import { Bell, Menu, Search, Wifi } from 'lucide-react';
import type { AdminSession } from '../../types/admin';

interface TopNavbarProps {
  session: AdminSession;
  searchQuery: string;
  onSearchChange: (q: string) => void;
  onOpenMobileSidebar: () => void;
  onOpenNotifications: () => void;
  notificationCount: number;
}

export function TopNavbar({
  session,
  searchQuery,
  onSearchChange,
  onOpenMobileSidebar,
  onOpenNotifications,
  notificationCount,
}: TopNavbarProps) {
  return (
    <header className="sticky top-0 z-20 bg-white/90 backdrop-blur-md border-b border-slate-200/80 px-4 lg:px-6 h-16 flex items-center justify-between gap-3">
      {/* Left: Mobile Menu + Global Search */}
      <div className="flex items-center gap-3 flex-1 max-w-xl">
        <button
          type="button"
          onClick={onOpenMobileSidebar}
          className="lg:hidden p-2 rounded-xl bg-slate-100 hover:bg-slate-200 text-[#17103D] cursor-pointer"
          aria-label="Open menu"
        >
          <Menu className="w-5 h-5" />
        </button>

        <div className="relative flex-1">
          <Search className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            value={searchQuery}
            onChange={(e) => onSearchChange(e.target.value)}
            placeholder="Search users, rooms, or reports..."
            className="w-full pl-10 pr-4 py-2 rounded-xl bg-[#F4F6FC] border border-slate-200/80 text-sm text-slate-700 placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#7138F5] focus:bg-white transition"
          />
        </div>
      </div>

      {/* Right: Online Pill + Mode Badge + Bell + Profile */}
      <div className="flex items-center gap-2.5 sm:gap-3.5">
        <div className="hidden md:flex items-center gap-2 px-3 py-1.5 rounded-full bg-emerald-50 border border-emerald-200/80 text-xs font-bold text-emerald-700">
          <span className="w-2 h-2 rounded-full bg-[#10B981] animate-pulse" />
          <span>Online Now: 25,842</span>
        </div>

        <div
          className={`hidden sm:flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-bold border ${
            session.isDemo
              ? 'bg-amber-50 border-amber-200 text-amber-700'
              : 'bg-indigo-50 border-indigo-200 text-[#7138F5]'
          }`}
        >
          <Wifi className="w-3.5 h-3.5" />
          <span>{session.isDemo ? 'Demo Mode' : 'Supabase Live'}</span>
        </div>

        <button
          type="button"
          onClick={onOpenNotifications}
          className="relative p-2 rounded-xl bg-[#F4F6FC] hover:bg-purple-50 text-slate-600 hover:text-[#7138F5] transition cursor-pointer"
          aria-label="Notifications"
        >
          <Bell className="w-5 h-5" />
          {notificationCount > 0 && (
            <span className="absolute -top-0.5 -right-0.5 min-w-[18px] h-[18px] px-1 rounded-full bg-[#EF4444] text-white text-[10px] font-extrabold flex items-center justify-center">
              {notificationCount}
            </span>
          )}
        </button>

        <div className="flex items-center gap-2.5 pl-1 border-l border-slate-200">
          <div className="w-9 h-9 rounded-full bg-gradient-to-br from-[#7138F5] to-[#2563EB] text-white font-extrabold text-xs flex items-center justify-center shadow-sm">
            {session.avatarInitials}
          </div>
          <div className="hidden xl:block leading-tight">
            <div className="text-xs font-bold text-[#17103D]">{session.name}</div>
            <div className="text-[11px] text-slate-500">{session.role}</div>
          </div>
        </div>
      </div>
    </header>
  );
}
