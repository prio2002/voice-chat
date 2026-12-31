import {
  Activity,
  Award,
  BarChart3,
  Building2,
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
  Languages,
  Layers,
  MapPin,
  Megaphone,
  MessageSquare,
  Music,
  Palette,
  Radio,
  Settings,
  Shield,
  ShieldAlert,
  ShoppingBag,
  Smile,
  Sparkles,
  UserCheck,
  UserCog,
  Users,
  Video,
  Wallet,
  X,
} from 'lucide-react';
import type { AdminSession, NavSectionId } from '../../types/admin';

interface AdminSidebarProps {
  session: AdminSession;
  activeSection: NavSectionId;
  mobileOpen: boolean;
  onSelectSection: (id: NavSectionId) => void;
  onCloseMobile: () => void;
}

interface SidebarItem {
  key: string;
  label: string;
  target: NavSectionId;
  icon: typeof Activity;
  hasArrow?: boolean;
}

interface SidebarGroup {
  heading: string;
  items: SidebarItem[];
}

const SIDEBAR_GROUPS: SidebarGroup[] = [
  {
    heading: 'DASHBOARD',
    items: [
      { key: 'dash', label: 'Dashboard', target: 'dashboard', icon: Activity },
    ],
  },
  {
    heading: 'USER MANAGEMENT',
    items: [
      { key: 'user', label: 'User', target: 'users-all', icon: Users, hasArrow: true },
      { key: 'host', label: 'Host', target: 'agency-hosts', icon: Headphones, hasArrow: true },
      { key: 'agency', label: 'Agency', target: 'agency-earnings', icon: Building2, hasArrow: true },
      { key: 'coin-seller', label: 'Coin Seller', target: 'coin-resellers', icon: Coins, hasArrow: true },
    ],
  },
  {
    heading: 'BD MANAGEMENT',
    items: [
      { key: 'bd-regions', label: 'BD Regions', target: 'regional-dashboard', icon: MapPin },
      { key: 'bd', label: 'BD', target: 'country-localization', icon: Globe, hasArrow: true },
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
      { key: 'redeem', label: 'User Redeem', target: 'finance-withdraw', icon: Wallet },
      { key: 'currency', label: 'Currency', target: 'payment-gateways', icon: DollarSign },
    ],
  },
  {
    heading: 'GAMING',
    items: [
      { key: 'game', label: 'Game', target: 'games-ludo', icon: Gamepad2 },
      { key: 'game-history', label: 'Game History', target: 'reports-audit', icon: BarChart3 },
    ],
  },
  {
    heading: 'ENGAGEMENT',
    items: [
      { key: 'gift', label: 'Gift', target: 'gifts-catalog', icon: Gift, hasArrow: true },
      { key: 'reaction', label: 'Reaction', target: 'comm-notices', icon: Sparkles },
      { key: 'suggested-msg', label: 'Suggested Message', target: 'comm-support', icon: MessageSquare },
    ],
  },
  {
    heading: 'CONTENT MANAGEMENT',
    items: [
      { key: 'banner', label: 'Banner', target: 'growth-marketing', icon: FileImage },
      { key: 'broadcast', label: 'Broadcast', target: 'rooms-live', icon: Radio, hasArrow: true },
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
      { key: 'store', label: 'Store', target: 'cosmetics-studio', icon: ShoppingBag, hasArrow: true },
    ],
  },
  {
    heading: 'MODERATION',
    items: [
      { key: 'reported-user', label: 'Reported User', target: 'users-reports', icon: Flag },
      { key: 'complain', label: 'Complain Request', target: 'moderation-safety', icon: HelpCircle },
      { key: 'fraud-risk', label: 'Fraud & Risk', target: 'fraud-risk', icon: ShieldAlert },
    ],
  },
  {
    heading: 'LEVEL MANAGEMENT',
    items: [
      { key: 'level', label: 'Level', target: 'rewards-weekly', icon: Award },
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
      { key: 'roles', label: 'Roles & Admins', target: 'admins-roles', icon: UserCog },
      { key: 'settings', label: 'System Settings', target: 'system-settings', icon: Settings },
    ],
  },
];

export function AdminSidebar({
  activeSection,
  mobileOpen,
  onSelectSection,
  onCloseMobile,
}: AdminSidebarProps) {
  const sidebarBody = (
    <div className="flex flex-col h-full bg-[#101624] text-slate-300 border-r border-[#1E273B] select-none">
      {/* Brand Header matching reference logo bar */}
      <div className="h-14 px-4 flex items-center justify-between border-b border-[#1E273B]">
        <button
          type="button"
          onClick={() => onSelectSection('dashboard')}
          className="flex items-center gap-2.5 cursor-pointer group"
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

      {/* Categorized Navigation matching reference screenshot */}
      <nav className="flex-1 overflow-y-auto sidebar-scroll px-2.5 py-3 space-y-4">
        {SIDEBAR_GROUPS.map((group) => (
          <div key={group.heading}>
            <div className="px-2.5 mb-1.5 text-[10px] font-bold tracking-wider uppercase text-slate-500">
              {group.heading}
            </div>
            <div className="space-y-0.5">
              {group.items.map((item) => {
                const Icon = item.icon;
                const isActive =
                  activeSection === item.target &&
                  (item.key === 'dash' ||
                    (item.target !== 'moments-all' &&
                      item.target !== 'cosmetics-studio' &&
                      item.target !== 'vip-svip' &&
                      item.target !== 'gifts-catalog' &&
                      item.target !== 'growth-marketing' &&
                      item.target !== 'country-localization') ||
                    item.key === 'post' ||
                    item.key === 'store' ||
                    item.key === 'vip-tier' ||
                    item.key === 'gift' ||
                    item.key === 'banner' ||
                    item.key === 'language');

                return (
                  <button
                    key={item.key}
                    type="button"
                    onClick={() => {
                      onSelectSection(item.target);
                      onCloseMobile();
                    }}
                    className={`w-full flex items-center justify-between px-2.5 py-2 rounded-lg text-[12.5px] font-medium transition cursor-pointer ${
                      isActive
                        ? 'bg-[#EC4899]/14 text-[#F472B6] border border-[#EC4899]/30 shadow-sm shadow-[#EC4899]/10'
                        : 'text-slate-400 hover:text-slate-100 hover:bg-white/[0.04] border border-transparent'
                    }`}
                  >
                    <span className="flex items-center gap-2.5 truncate">
                      <Icon
                        className={`w-3.5 h-3.5 shrink-0 ${
                          isActive ? 'text-[#EC4899]' : 'text-slate-500'
                        }`}
                      />
                      <span className="truncate">{item.label}</span>
                    </span>
                    {item.hasArrow && (
                      <ChevronRight
                        className={`w-3 h-3 shrink-0 ${
                          isActive ? 'text-[#F472B6]' : 'text-slate-600'
                        }`}
                      />
                    )}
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
      {/* Desktop Fixed Sidebar */}
      <aside className="hidden lg:block fixed inset-y-0 left-0 z-30 w-60">
        {sidebarBody}
      </aside>

      {/* Mobile Drawer */}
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
