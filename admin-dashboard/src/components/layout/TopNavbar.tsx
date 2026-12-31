import { useState } from 'react';
import {
  Bell,
  ChevronDown,
  Crown,
  LogOut,
  Menu,
  Search,
  User,
} from 'lucide-react';
import type { AdminSession } from '../../types/admin';

interface TopNavbarProps {
  session: AdminSession;
  searchQuery: string;
  onSearchChange: (q: string) => void;
  onOpenMobileSidebar: () => void;
  onOpenNotifications: () => void;
  onLogout: () => void;
  notificationCount: number;
}

const LANGUAGES = [
  { code: 'en', flag: '🇺🇸', label: 'English' },
  { code: 'bn', flag: '🇧🇩', label: 'বাংলা' },
  { code: 'hi', flag: '🇮🇳', label: 'हिन्दी' },
  { code: 'ar', flag: '🇸🇦', label: 'العربية' },
];

export function TopNavbar({
  session,
  searchQuery,
  onSearchChange,
  onOpenMobileSidebar,
  onOpenNotifications,
  onLogout,
  notificationCount,
}: TopNavbarProps) {
  const [profileMenuOpen, setProfileMenuOpen] = useState(false);
  const [langMenuOpen, setLangMenuOpen] = useState(false);
  const [selectedLang, setSelectedLang] = useState(LANGUAGES[0]);

  return (
    <header className="sticky top-0 z-20 bg-[#101624]/95 backdrop-blur-md border-b border-[#1E273B] px-4 lg:px-6 h-14 flex items-center justify-between gap-3">
      {/* Left: Mobile Menu + Compact Dark Search */}
      <div className="flex items-center gap-3 flex-1 max-w-md">
        <button
          type="button"
          onClick={onOpenMobileSidebar}
          className="lg:hidden p-2 rounded-lg bg-[#161F33] hover:bg-[#1E2942] text-slate-300 cursor-pointer"
          aria-label="Open menu"
        >
          <Menu className="w-4 h-4" />
        </button>

        <div className="relative flex-1 hidden sm:block">
          <Search className="w-3.5 h-3.5 text-slate-500 absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            value={searchQuery}
            onChange={(e) => onSearchChange(e.target.value)}
            placeholder="Search users, hosts, rooms, transactions..."
            className="w-full pl-9 pr-3 py-1.5 rounded-lg bg-[#0D111C] border border-[#1E273B] text-xs text-slate-200 placeholder:text-slate-500 focus:outline-none focus:border-[#EC4899]/60 transition"
          />
        </div>
      </div>

      {/* Right: Live Badge + Notification Bell + Language Selector Pill + Rose Admin Avatar */}
      <div className="flex items-center gap-2.5">
        <div className="hidden md:flex items-center gap-1.5 px-2.5 py-1 rounded-md bg-[#0D111C] border border-[#1E273B] text-[11px] font-semibold text-emerald-400">
          <span className="w-1.5 h-1.5 rounded-full bg-emerald-400 animate-pulse" />
          <span>{session.isDemo ? 'Live Preview' : 'Supabase Live'}</span>
        </div>

        <button
          type="button"
          onClick={onOpenNotifications}
          className="relative p-1.5 rounded-lg bg-[#0D111C] border border-[#1E273B] hover:border-[#EC4899]/50 text-slate-400 hover:text-white transition cursor-pointer"
          aria-label="Notifications"
        >
          <Bell className="w-4 h-4" />
          {notificationCount > 0 && (
            <span className="absolute -top-1 -right-1 min-w-[16px] h-[16px] px-1 rounded-full bg-[#EC4899] text-white text-[9px] font-bold flex items-center justify-center">
              {notificationCount}
            </span>
          )}
        </button>

        {/* Language Selector Pill (matching top-right of reference screenshot) */}
        <div className="relative">
          <button
            type="button"
            onClick={() => {
              setLangMenuOpen((v) => !v);
              setProfileMenuOpen(false);
            }}
            className="flex items-center gap-2 px-3 py-1.5 rounded-lg bg-[#0D111C] border border-[#1E273B] hover:border-slate-600 text-xs font-medium text-slate-200 cursor-pointer transition"
          >
            <span className="text-sm leading-none">{selectedLang.flag}</span>
            <span className="hidden sm:inline">{selectedLang.label}</span>
            <ChevronDown className="w-3 h-3 text-slate-400" />
          </button>

          {langMenuOpen && (
            <div className="absolute right-0 mt-1.5 w-36 rounded-xl bg-[#131B2E] border border-[#24304A] shadow-2xl py-1 z-40">
              {LANGUAGES.map((lang) => (
                <button
                  key={lang.code}
                  type="button"
                  onClick={() => {
                    setSelectedLang(lang);
                    setLangMenuOpen(false);
                  }}
                  className={`w-full px-3 py-2 text-left text-xs flex items-center gap-2 cursor-pointer transition ${
                    selectedLang.code === lang.code
                      ? 'bg-[#EC4899]/15 text-[#F472B6] font-semibold'
                      : 'text-slate-300 hover:bg-white/5'
                  }`}
                >
                  <span>{lang.flag}</span>
                  <span>{lang.label}</span>
                </button>
              ))}
            </div>
          )}
        </div>

        {/* Rose-Magenta Admin Profile Square Badge (matching top-right of reference) */}
        <div className="relative">
          <button
            type="button"
            onClick={() => {
              setProfileMenuOpen((v) => !v);
              setLangMenuOpen(false);
            }}
            className="w-8 h-8 rounded-lg bg-gradient-to-br from-[#EC4899] to-[#BE185D] text-white flex items-center justify-center shadow-md shadow-[#EC4899]/30 hover:brightness-110 transition cursor-pointer"
            aria-label="Admin profile menu"
          >
            <User className="w-4 h-4" />
          </button>

          {profileMenuOpen && (
            <div className="absolute right-0 mt-1.5 w-56 rounded-xl bg-[#131B2E] border border-[#24304A] shadow-2xl p-2 z-40">
              <div className="px-3 py-2 border-b border-[#1E273B]">
                <div className="flex items-center gap-1.5 text-xs font-bold text-white">
                  <Crown className="w-3.5 h-3.5 text-[#EC4899]" />
                  <span className="truncate">{session.name}</span>
                </div>
                <div className="text-[11px] text-slate-400 mt-0.5 truncate">
                  {session.email}
                </div>
                <span className="inline-block mt-1.5 px-2 py-0.5 rounded bg-[#EC4899]/15 text-[#F472B6] text-[10px] font-bold">
                  {session.role}
                </span>
              </div>
              <button
                type="button"
                onClick={() => {
                  setProfileMenuOpen(false);
                  onLogout();
                }}
                className="mt-1 w-full flex items-center gap-2 px-3 py-2 rounded-lg text-xs font-semibold text-rose-400 hover:bg-rose-500/10 cursor-pointer transition"
              >
                <LogOut className="w-3.5 h-3.5" />
                <span>Sign Out</span>
              </button>
            </div>
          )}
        </div>
      </div>
    </header>
  );
}
