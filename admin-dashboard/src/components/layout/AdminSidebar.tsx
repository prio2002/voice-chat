import { useState } from 'react';
import {
  ChevronDown,
  ChevronRight,
  Crown,
  Gamepad2,
  Gift,
  Image,
  LayoutDashboard,
  LogOut,
  Megaphone,
  Mic,
  Radio,
  Settings,
  ShieldCheck,
  Users,
  Wallet,
  X,
} from 'lucide-react';
import { ADMIN_NAV_GROUPS } from '../../data/demoData';
import type { AdminSession, NavSectionId } from '../../types/admin';

interface AdminSidebarProps {
  session: AdminSession;
  activeSection: NavSectionId;
  mobileOpen: boolean;
  onSelectSection: (id: NavSectionId) => void;
  onCloseMobile: () => void;
  onLogout: () => void;
}

const ICON_MAP: Record<string, typeof LayoutDashboard> = {
  LayoutDashboard,
  Users,
  ShieldCheck,
  Radio,
  Image,
  Gamepad2,
  Gift,
  Wallet,
  Megaphone,
  Settings,
};

export function AdminSidebar({
  session,
  activeSection,
  mobileOpen,
  onSelectSection,
  onCloseMobile,
  onLogout,
}: AdminSidebarProps) {
  const [expandedGroups, setExpandedGroups] = useState<Record<string, boolean>>({
    analytics: true,
    users: true,
    rooms: true,
    finance: true,
  });

  const toggleGroup = (groupId: string) => {
    setExpandedGroups((prev) => ({ ...prev, [groupId]: !prev[groupId] }));
  };

  const sidebarBody = (
    <div className="flex flex-col h-full bg-[#17103D] text-white select-none">
      {/* Brand Header */}
      <div className="px-5 pt-5 pb-4 flex items-center justify-between border-b border-white/10">
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-[#7138F5] to-[#2563EB] flex items-center justify-center shadow-lg shadow-[#7138F5]/40">
            <Mic className="w-5 h-5 text-white" />
          </div>
          <div>
            <div className="font-extrabold text-lg leading-tight tracking-tight">
              MyVoice
            </div>
            <div className="text-[11px] text-purple-200/75 font-medium">
              Admin Panel
            </div>
          </div>
        </div>
        <button
          type="button"
          onClick={onCloseMobile}
          className="lg:hidden p-1.5 rounded-lg text-purple-200 hover:bg-white/10 cursor-pointer"
          aria-label="Close sidebar"
        >
          <X className="w-5 h-5" />
        </button>
      </div>

      {/* Admin Profile Card */}
      <div className="px-5 py-4 border-b border-white/10 flex flex-col items-center text-center">
        <div className="relative">
          <div className="w-16 h-16 rounded-full bg-gradient-to-tr from-[#7138F5] via-[#2563EB] to-[#06B6D4] p-0.5 shadow-lg">
            <div className="w-full h-full rounded-full bg-[#241A5B] flex items-center justify-center text-lg font-extrabold text-white">
              {session.avatarInitials}
            </div>
          </div>
          <span className="absolute bottom-0.5 right-0.5 w-3.5 h-3.5 rounded-full bg-[#10B981] border-2 border-[#17103D]" />
        </div>
        <div className="mt-2.5 font-bold text-sm text-white">
          {session.name}
        </div>
        <span className="mt-1 inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-[#7138F5]/30 border border-[#7138F5]/50 text-[11px] font-semibold text-purple-100">
          {session.role}
        </span>
      </div>

      {/* Expandable 10-Group Navigation */}
      <nav className="flex-1 overflow-y-auto sidebar-scroll px-3 py-3 space-y-1">
        {ADMIN_NAV_GROUPS.map((group) => {
          const Icon = ICON_MAP[group.iconName] ?? LayoutDashboard;
          const isExpanded = !!expandedGroups[group.id];
          const hasActiveChild = group.items.some((i) => i.id === activeSection);

          return (
            <div key={group.id}>
              <button
                type="button"
                onClick={() => toggleGroup(group.id)}
                className={`w-full flex items-center justify-between px-3 py-2.5 rounded-xl text-xs font-semibold transition cursor-pointer ${
                  hasActiveChild
                    ? 'bg-white/10 text-white'
                    : 'text-purple-100/75 hover:bg-white/5 hover:text-white'
                }`}
              >
                <span className="flex items-center gap-2.5 truncate">
                  <Icon className="w-4 h-4 shrink-0 text-purple-300" />
                  <span className="truncate">{group.label}</span>
                </span>
                <span className="flex items-center gap-1.5 shrink-0">
                  {group.badge && (
                    <span className="px-1.5 py-0.5 rounded-full bg-[#EF4444] text-[10px] font-bold text-white">
                      {group.badge}
                    </span>
                  )}
                  {isExpanded ? (
                    <ChevronDown className="w-3.5 h-3.5 text-purple-300" />
                  ) : (
                    <ChevronRight className="w-3.5 h-3.5 text-purple-300" />
                  )}
                </span>
              </button>

              {isExpanded && (
                <div className="mt-1 ml-3 pl-3 border-l border-white/10 space-y-0.5">
                  {group.items.map((item) => {
                    const active = item.id === activeSection;
                    return (
                      <button
                        key={item.id}
                        type="button"
                        onClick={() => {
                          onSelectSection(item.id);
                          onCloseMobile();
                        }}
                        className={`w-full flex items-center justify-between px-3 py-2 rounded-lg text-xs font-medium transition cursor-pointer ${
                          active
                            ? 'bg-gradient-to-r from-[#7138F5] to-[#2563EB] text-white shadow-md shadow-[#7138F5]/30 font-semibold'
                            : 'text-purple-200/75 hover:text-white hover:bg-white/5'
                        }`}
                      >
                        <span className="truncate">{item.label}</span>
                        {item.badge && (
                          <span className="px-1.5 py-0.5 rounded-full bg-[#EF4444] text-[10px] font-bold text-white">
                            {item.badge}
                          </span>
                        )}
                      </button>
                    );
                  })}
                </div>
              )}
            </div>
          );
        })}
      </nav>

      {/* Enterprise Status + Logout */}
      <div className="p-3 border-t border-white/10 space-y-2">
        <div className="rounded-xl bg-gradient-to-r from-[#7138F5]/35 to-[#2563EB]/30 border border-white/15 px-3 py-2.5 flex items-center gap-2.5">
          <div className="w-8 h-8 rounded-lg bg-amber-400/20 flex items-center justify-center text-amber-300">
            <Crown className="w-4 h-4" />
          </div>
          <div className="min-w-0">
            <div className="text-xs font-bold text-white truncate">
              Enterprise Control
            </div>
            <div className="text-[10px] text-purple-200/80">
              All Modules Live • RBAC
            </div>
          </div>
        </div>

        <button
          type="button"
          onClick={onLogout}
          className="w-full flex items-center justify-center gap-2 py-2.5 rounded-xl bg-red-500/15 hover:bg-red-500/25 border border-red-400/30 text-red-200 text-xs font-bold transition cursor-pointer"
        >
          <LogOut className="w-4 h-4" />
          <span>Logout</span>
        </button>
      </div>
    </div>
  );

  return (
    <>
      {/* Desktop Fixed Sidebar */}
      <aside className="hidden lg:block fixed inset-y-0 left-0 w-64 z-30 shadow-xl">
        {sidebarBody}
      </aside>

      {/* Mobile Drawer */}
      {mobileOpen && (
        <div className="lg:hidden fixed inset-0 z-50 flex">
          <div
            className="fixed inset-0 bg-black/50 backdrop-blur-xs"
            onClick={onCloseMobile}
          />
          <aside className="relative w-72 max-w-[82vw] h-full shadow-2xl z-10">
            {sidebarBody}
          </aside>
        </div>
      )}
    </>
  );
}
