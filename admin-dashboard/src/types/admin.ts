export type AdminRole =
  | 'Super Admin'
  | 'Manager'
  | 'Super Admin Assistant'
  | 'Regional Admin'
  | 'BD Admin'
  | 'Agency Admin'
  | 'Customer Support Admin'
  | 'Finance Admin';

export interface AdminSession {
  id: string;
  email: string;
  name: string;
  role: AdminRole;
  avatarInitials: string;
  region?: string;
  isDemo: boolean;
}

export type DateRangeKey = 'today' | 'yesterday' | '7d' | '30d' | '90d' | 'custom';

export type NavSectionId =
  | 'dashboard'
  | 'regional-dashboard'
  | 'growth-marketing'
  | 'users-all'
  | 'users-online'
  | 'users-reports'
  | 'admins-hierarchy'
  | 'admins-roles'
  | 'rooms-all'
  | 'rooms-live'
  | 'moments-all'
  | 'games-ludo'
  | 'rewards-weekly'
  | 'rewards-events'
  | 'gifts-catalog'
  | 'cosmetics-studio'
  | 'vip-svip'
  | 'agency-earnings'
  | 'finance-recharge'
  | 'payment-gateways'
  | 'diamond-ledger'
  | 'finance-withdraw'
  | 'finance-merchants'
  | 'coin-resellers'
  | 'comm-notices'
  | 'comm-support'
  | 'agency-hosts'
  | 'moderation-safety'
  | 'fraud-risk'
  | 'approval-center'
  | 'country-localization'
  | 'reports-audit'
  | 'enterprise-control'
  | 'system-settings'
  | 'system-logs';

export interface NavGroup {
  id: string;
  label: string;
  iconName: string;
  badge?: number;
  items: {
    id: NavSectionId;
    label: string;
    phase: number;
    badge?: number;
  }[];
}

export interface ManagedUser {
  id: string;
  userId: string;
  username: string;
  country: string;
  status: 'Online' | 'Offline' | 'Banned' | 'Suspended';
  vipLevel: 'VIP' | 'SVIP' | 'Gold' | 'Silver' | '-';
  coins: number;
  diamonds: number;
  joined: string;
  avatarColor: string;
}

export interface CountryPerformance {
  country: string;
  flag: string;
  lastMonth: number;
  currentMonth: number;
  trendPercent: number;
  activeUsers: number;
}

export interface ActivityEvent {
  id: string;
  type: 'gift' | 'user' | 'room' | 'report' | 'withdraw';
  title: string;
  detail: string;
  timeAgo: string;
}

export interface ServerServiceHealth {
  name: string;
  provider: string;
  status: 'Healthy' | 'Degraded' | 'Down';
  latencyMs: number;
}
