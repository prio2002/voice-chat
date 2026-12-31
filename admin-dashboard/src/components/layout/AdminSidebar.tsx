import { useState } from 'react';
import {
  Activity,
  Award,
  BarChart3,
  Building2,
  ChevronDown,
  ChevronRight,
  Coins,
  CreditCard,
  Crown,
  DollarSign,
  FileImage,
  Flag,
  Gamepad2,
  Gift,
  Globe,
  Hash,
  Headphones,
  HelpCircle,
  History,
  Image,
  KeyRound,
  Languages,
  Layers,
  LogOut,
  MapPin,
  Megaphone,
  MessageSquare,
  Music,
  Palette,
  Radio,
  Server,
  Settings,
  Shield,
  ShoppingBag,
  Smile,
  Sparkles,
  User,
  UserCheck,
  UserCog,
  Users,
  Video,
  X,
} from 'lucide-react';
import type { AdminSession, NavSectionId } from '../../types/admin';

interface AdminSidebarProps {
  session: AdminSession;
  activeSection: NavSectionId;
  activeMenuKey: string;
  mobileOpen: boolean;
  onSelectItem: (menuKey: string, target: NavSectionId) => void;
  onLogout: () => void;
  onCloseMobile: () => void;
}

interface SidebarSubItem {
  key: string;
  label: string;
  target: NavSectionId;
}

interface SidebarItem {
  key: string;
  label: string;
  target?: NavSectionId;
  icon: typeof Activity;
  children?: SidebarSubItem[];
  isLogout?: boolean;
}

interface SidebarGroup {
  heading: string;
  items: SidebarItem[];
}

const SIDEBAR_GROUPS: SidebarGroup[] = [
  {
    heading: 'DASHBOARD',
    items: [
      { key: 'dashboard', label: 'Dashboard', target: 'dashboard', icon: Activity },
    ],
  },
  {
    heading: 'USER MANAGEMENT',
    items: [
      {
        key: 'user-group',
        label: 'User',
        icon: Users,
        children: [
          { key: 'user-real', label: 'Real', target: 'users-all' },
          { key: 'user-fake', label: 'Fake', target: 'users-online' },
        ],
      },
      {
        key: 'host-group',
        label: 'Host',
        icon: Headphones,
        children: [
          { key: 'host-list', label: 'Host', target: 'agency-hosts' },
          { key: 'host-request', label: 'Host Request', target: 'approval-center' },
        ],
      },
      {
        key: 'agency-group',
        label: 'Agency',
        icon: Building2,
        children: [
          { key: 'agency-list', label: 'Agency', target: 'agency-hosts' },
          { key: 'agency-history', label: 'Agency History', target: 'agency-earnings' },
          { key: 'agency-redeem', label: 'Agency Redeem', target: 'finance-withdraw' },
        ],
      },
      { key: 'coin-seller', label: 'Coin Seller', target: 'coin-resellers', icon: Coins },
    ],
  },
  {
    heading: 'BD MANAGEMENT',
    items: [
      { key: 'bd-regions', label: 'BD Regions', target: 'regional-dashboard', icon: MapPin },
      {
        key: 'bd-group',
        label: 'BD',
        icon: Server,
        children: [
          { key: 'bd-main', label: 'Bd', target: 'country-localization' },
          { key: 'bd-redeem', label: 'Bd Redeem', target: 'finance-withdraw' },
          { key: 'bd-payment', label: 'Bd Payment Method', target: 'payment-gateways' },
        ],
      },
    ],
  },
  {
    heading: 'VIP MANAGEMENT',
    items: [
      { key: 'vip-tier', label: 'VIP Tier', target: 'vip-svip', icon: Crown },
      { key: 'vip-product', label: 'VIP Tier Product', target: 'cosmetics-studio', icon: Layers },
      { key: 'privilege', label: 'Privilege', target: 'vip-svip', icon: Shield },
      { key: 'emoji', label: 'Emoji', target: 'gifts-catalog', icon: Smile },
      { key: 'vip-assign', label: 'VIP Assignment', target: 'admins-hierarchy', icon: UserCheck },
    ],
  },
  {
    heading: 'FINANCIAL MANAGEMENT',
    items: [
      { key: 'plan', label: 'Plan', target: 'finance-recharge', icon: CreditCard },
      { key: 'plan-history', label: 'Plan History', target: 'diamond-ledger', icon: History },
      { key: 'user-redeem', label: 'User Redeem', target: 'finance-withdraw', icon: KeyRound },
      { key: 'currency', label: 'Currency', target: 'payment-gateways', icon: DollarSign },
    ],
  },
  {
    heading: 'GAMING',
    items: [
      { key: 'game', label: 'Game', target: 'games-ludo', icon: Gamepad2 },
      { key: 'game-history', label: 'Game History', target: 'reports-audit', icon: Hash },
    ],
  },
  {
    heading: 'ENGAGEMENT',
    items: [
      {
        key: 'gift-group',
        label: 'Gift',
        icon: Gift,
        children: [
          { key: 'gift-category', label: 'Category', target: 'gifts-catalog' },
          { key: 'gift-list', label: 'Gift', target: 'gifts-catalog' },
        ],
      },
      { key: 'reaction', label: 'Reaction', target: 'comm-notices', icon: Smile },
      { key: 'suggested-msg', label: 'Suggested Message', target: 'comm-support', icon: MessageSquare },
    ],
  },
  {
    heading: 'CONTENT MANAGEMENT',
    items: [
      { key: 'banner', label: 'Banner', target: 'growth-marketing', icon: FileImage },
      {
        key: 'broadcast-group',
        label: 'Broadcast',
        icon: Radio,
        children: [
          { key: 'broadcast-gift', label: 'Broadcast Gift', target: 'rooms-live' },
          { key: 'broadcast-game', label: 'Broadcast Game', target: 'rooms-all' },
        ],
      },
      { key: 'theme', label: 'Theme', target: 'cosmetics-studio', icon: Palette },
      { key: 'song', label: 'Song', target: 'rooms-all', icon: Music },
      { key: 'hashtag', label: 'Hashtag', target: 'moments-all', icon: Hash },
      { key: 'post', label: 'Post', target: 'moments-all', icon: Image },
      { key: 'video', label: 'Video', target: 'moments-all', icon: Video },
    ],
  },
  {
    heading: 'STORE & FEATURES',
    items: [
      {
        key: 'store-group',
        label: 'Store',
        icon: ShoppingBag,
        children: [
          { key: 'store-entry', label: 'Entry Effect', target: 'cosmetics-studio' },
          { key: 'store-avatar', label: 'Avatar Frame', target: 'cosmetics-studio' },
          { key: 'store-party', label: 'Party Frame', target: 'cosmetics-studio' },
          { key: 'store-chat', label: 'Chat Bubble', target: 'cosmetics-studio' },
        ],
      },
    ],
  },
  {
    heading: 'MODERATION',
    items: [
      { key: 'reported-user', label: 'Reported User', target: 'users-reports', icon: Flag },
      { key: 'complain-request', label: 'Complain Request', target: 'moderation-safety', icon: HelpCircle },
    ],
  },
  {
    heading: 'LEVEL MANAGEMENT',
    items: [
      { key: 'level', label: 'Level', target: 'rewards-weekly', icon: BarChart3 },
    ],
  },
  {
    heading: 'MARKETING',
    items: [
      { key: 'google-ad', label: 'Google Ad', target: 'growth-marketing', icon: Megaphone },
    ],
  },
  {
    heading: 'LANGUAGE MANAGEMENT',
    items: [
      { key: 'language', label: 'Language', target: 'country-localization', icon: Languages },
    ],
  },
  {
    heading: 'ROLE MANAGEMENT',
    items: [
      { key: 'access-roles', label: 'Access Roles', target: 'admins-roles', icon: Shield },
      { key: 'staff', label: 'Staff', target: 'admins-hierarchy', icon: UserCog },
    ],
  },
  {
    heading: 'SYSTEM',
    items: [
      { key: 'setting', label: 'Setting', target: 'system-settings', icon: Settings },
      { key: 'profile', label: 'Profile', target: 'enterprise-control', icon: User },
      { key: 'logout', label: 'Logout', icon: LogOut, isLogout: true },
    ],
  },
];

export function AdminSidebar({
  activeMenuKey,
  mobileOpen,
  onSelectItem,
  onLogout,
  onCloseMobile,
}: AdminSidebarProps) {
  const [openMenus, setOpenMenus] = useState<Record<string, boolean>>({
    'user-group': true,
    'agency-group': false,
  });

  const toggleMenu = (key: string) => {
    setOpenMenus((prev) => ({ ...prev, [key]: !prev[key] }));
  };

  const sidebarBody = (
    <div className="flex flex-col h-full bg-[#101624] text-slate-300 border-r border-[#1E273B] select-none">
      {/* Brand Header */}
      <div className="h-14 px-4 flex items-center justify-between border-b border-[#1E273B]">
        <button
          type="button"
          onClick={() => onSelectItem('dashboard', 'dashboard')}
          className="flex items-center gap-2.5 cursor-pointer"
        >
          <div className="w-7 h-7 rounded-lg bg-gradient-to-tr from-[#EC4899] via-[#A855F7] to-[#22D3EE] flex items-center justify-center shadow-md shadow-[#EC4899]/30">
            <Sparkles className="w-4 h-4 text-white" />
          </div>
          <span className="font-black text-[15px] tracking-wider bg-gradient-to-r from-[#F472B6] via-[#EC4899] to-[#FB7185] bg-clip-text text-transparent">
            FUN STAR
          </span>
        </button>
        <button
          type="button"
          onClick={onCloseMobile}
          className="lg:hidden p-1.5 rounded-lg text-slate-400 hover:bg-white/5 hover:text-white cursor-pointer"
          aria-label="Close sidebar"
        >
          <X className="w-4 h-4" />
        </button>
      </div>

      {/* Categorized Navigation with Exact Expandable Submenus */}
      <nav className="flex-1 overflow-y-auto sidebar-scroll px-2.5 py-3 space-y-4">
        {SIDEBAR_GROUPS.map((group) => (
          <div key={group.heading}>
            <div className="px-2.5 mb-1.5 text-[10px] font-bold tracking-wider uppercase text-slate-500">
              {group.heading}
            </div>
            <div className="space-y-0.5">
              {group.items.map((item) => {
                const Icon = item.icon;
                const hasChildren = Boolean(item.children?.length);
                const isOpen = !!openMenus[item.key];
                const isDirectActive = activeMenuKey === item.key;

                if (hasChildren) {
                  return (
                    <div key={item.key}>
                      <button
                        type="button"
                        onClick={() => toggleMenu(item.key)}
                        className="w-full flex items-center justify-between px-2.5 py-2 rounded-lg text-[12.5px] font-medium text-slate-400 hover:text-slate-100 hover:bg-white/[0.04] transition cursor-pointer"
                      >
                        <span className="flex items-center gap-2.5 truncate">
                          <Icon className="w-3.5 h-3.5 shrink-0 text-slate-500" />
                          <span className="truncate">{item.label}</span>
                        </span>
                        {isOpen ? (
                          <ChevronDown className="w-3.5 h-3.5 shrink-0 text-slate-500" />
                        ) : (
                          <ChevronRight className="w-3.5 h-3.5 shrink-0 text-slate-600" />
                        )}
                      </button>

                      {isOpen && (
                        <div className="mt-0.5 space-y-0.5 pl-2">
                          {item.children!.map((sub) => {
                            const subActive = activeMenuKey === sub.key;
                            return (
                              <button
                                key={sub.key}
                                type="button"
                                onClick={() => {
                                  onSelectItem(sub.key, sub.target);
                                  onCloseMobile();
                                }}
                                className={`w-full flex items-center gap-2.5 px-3 py-1.5 rounded-lg text-[12px] font-medium transition cursor-pointer ${
                                  subActive
                                    ? 'bg-[#EC4899]/16 text-[#F472B6] border-l-[3px] border-l-[#EC4899]'
                                    : 'text-slate-400 hover:text-slate-100 hover:bg-white/[0.03]'
                                }`}
                              >
                                <span
                                  className={`w-2 h-2 rounded-full border shrink-0 ${
                                    subActive
                                      ? 'border-[#EC4899] bg-[#EC4899]/30'
                                      : 'border-slate-500'
                                  }`}
                                />
                                <span className="truncate">{sub.label}</span>
                              </button>
                            );
                          })}
                        </div>
                      )}
                    </div>
                  );
                }

                return (
                  <button
                    key={item.key}
                    type="button"
                    onClick={() => {
                      if (item.isLogout) {
                        onLogout();
                        return;
                      }
                      if (item.target) {
                        onSelectItem(item.key, item.target);
                        onCloseMobile();
                      }
                    }}
                    className={`w-full flex items-center gap-2.5 px-2.5 py-2 rounded-lg text-[12.5px] font-medium transition cursor-pointer ${
                      isDirectActive
                        ? 'bg-[#EC4899]/16 text-[#F472B6] border-l-[3px] border-l-[#EC4899]'
                        : item.isLogout
                          ? 'text-slate-400 hover:text-rose-400 hover:bg-rose-500/10'
                          : 'text-slate-400 hover:text-slate-100 hover:bg-white/[0.04]'
                    }`}
                  >
                    <Icon
                      className={`w-3.5 h-3.5 shrink-0 ${
                        isDirectActive
                          ? 'text-[#EC4899]'
                          : item.isLogout
                            ? 'text-slate-500'
                            : 'text-slate-500'
                      }`}
                    />
                    <span className="truncate">{item.label}</span>
                  </button>
                );
              })}
            </div>
          </div>
        ))}
      </nav>
    </div>
  );

  return (
    <>
      <aside className="hidden lg:block fixed inset-y-0 left-0 z-30 w-60">
        {sidebarBody}
      </aside>

      {mobileOpen && (
        <div className="lg:hidden fixed inset-0 z-50 flex">
          <div
            className="fixed inset-0 bg-black/65 backdrop-blur-xs"
            onClick={onCloseMobile}
          />
          <div className="relative z-10 w-64 max-w-[82vw] h-full shadow-2xl">
            {sidebarBody}
          </div>
        </div>
      )}
    </>
  );
}

// Keep Award/Globe available if needed later without unused warnings
void Award;
void Globe;
