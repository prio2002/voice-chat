import type {
  ActivityEvent,
  CountryPerformance,
  ManagedUser,
  NavGroup,
  ServerServiceHealth,
} from '../types/admin';

export const ADMIN_NAV_GROUPS: NavGroup[] = [
  {
    id: 'analytics',
    label: 'Dashboard & Analytics',
    iconName: 'LayoutDashboard',
    items: [
      { id: 'dashboard', label: 'Main Dashboard', phase: 1 },
      { id: 'regional-dashboard', label: 'Regional Dashboard', phase: 1 },
      { id: 'growth-marketing', label: 'Growth & Marketing', phase: 1 },
    ],
  },
  {
    id: 'users',
    label: 'User Management',
    iconName: 'Users',
    items: [
      { id: 'users-all', label: 'All Users', phase: 2 },
      { id: 'users-online', label: 'Online / Offline Users', phase: 2 },
      { id: 'users-reports', label: 'User Reports & Bans', phase: 2, badge: 4 },
    ],
  },
  {
    id: 'admins',
    label: 'Admin Management',
    iconName: 'ShieldCheck',
    items: [
      { id: 'admins-hierarchy', label: 'Admin & Agency Hierarchy', phase: 2 },
      { id: 'admins-roles', label: 'Roles & Permissions', phase: 2 },
    ],
  },
  {
    id: 'rooms',
    label: 'Voice Room Management',
    iconName: 'Radio',
    items: [
      { id: 'rooms-all', label: 'All Voice Rooms', phase: 2 },
      { id: 'rooms-live', label: 'Live Room Monitoring', phase: 2 },
    ],
  },
  {
    id: 'moments',
    label: 'Moments Management',
    iconName: 'Image',
    items: [{ id: 'moments-all', label: 'Moments & Moderation', phase: 3 }],
  },
  {
    id: 'games',
    label: 'Games & Rewards',
    iconName: 'Gamepad2',
    items: [
      { id: 'games-ludo', label: 'Ludo & Game Analysis', phase: 3 },
      { id: 'rewards-weekly', label: 'Weekly & Room Rewards', phase: 3 },
      { id: 'rewards-events', label: 'Pretty ID, CP Arena & 5-Star', phase: 3 },
    ],
  },
  {
    id: 'gifts',
    label: 'Gift & VIP Management',
    iconName: 'Gift',
    items: [
      { id: 'gifts-catalog', label: 'Gift Catalog & Analysis', phase: 3 },
      { id: 'cosmetics-studio', label: 'All-in-One Upload & Price Studio', phase: 3 },
      { id: 'vip-svip', label: 'VIP & SVIP Levels', phase: 3 },
    ],
  },
  {
    id: 'finance',
    label: 'Recharge & Finance',
    iconName: 'Wallet',
    badge: 3,
    items: [
      { id: 'finance-recharge', label: 'Recharge & Packages', phase: 4 },
      { id: 'payment-gateways', label: 'Payment Gateways', phase: 4 },
      { id: 'diamond-ledger', label: 'Diamond Wallet & Ledger', phase: 4 },
      { id: 'finance-withdraw', label: 'Withdrawal Requests', phase: 4, badge: 3 },
      { id: 'finance-merchants', label: 'Merchants & Commissions', phase: 4 },
      { id: 'coin-resellers', label: 'Coin Resellers & Sellers', phase: 4 },
    ],
  },
  {
    id: 'comm',
    label: 'Communication & Support',
    iconName: 'Megaphone',
    items: [
      { id: 'comm-notices', label: 'Notice & Push Alerts', phase: 5 },
      { id: 'comm-support', label: 'Feedback & CS Tickets', phase: 5 },
    ],
  },
  {
    id: 'agency',
    label: 'Agency & Host',
    iconName: 'Users',
    items: [
      { id: 'agency-hosts', label: 'Agencies & Hosts', phase: 1 },
      { id: 'agency-earnings', label: 'Agency & Host Earnings', phase: 1 },
    ],
  },
  {
    id: 'moderation',
    label: 'Moderation & Safety',
    iconName: 'ShieldCheck',
    items: [
      { id: 'moderation-safety', label: 'Report Center & Safety', phase: 1 },
      { id: 'fraud-risk', label: 'Fraud Detection & Risk', phase: 1 },
      { id: 'approval-center', label: 'Approval Center', phase: 1 },
    ],
  },
  {
    id: 'localization',
    label: 'Country & Localization',
    iconName: 'LayoutDashboard',
    items: [{ id: 'country-localization', label: 'Countries & Currencies', phase: 1 }],
  },
  {
    id: 'reports',
    label: 'Reports & Audit',
    iconName: 'Wallet',
    items: [{ id: 'reports-audit', label: 'Export Center & Audit', phase: 1 }],
  },
  {
    id: 'enterprise',
    label: 'Enterprise Control',
    iconName: 'Settings',
    items: [{ id: 'enterprise-control', label: 'Global Controls & Flags', phase: 1 }],
  },
  {
    id: 'system',
    label: 'System Control',
    iconName: 'Settings',
    items: [
      { id: 'system-settings', label: 'App & Security Settings', phase: 6 },
      { id: 'system-logs', label: 'Audit & System Logs', phase: 6 },
    ],
  },
];

export const GROWTH_SERIES = {
  '7D': [
    { label: 'Mon', users: 38200, recharge: 14200 },
    { label: 'Tue', users: 46500, recharge: 18400 },
    { label: 'Wed', users: 78520, recharge: 29100 },
    { label: 'Thu', users: 54900, recharge: 22600 },
    { label: 'Fri', users: 63800, recharge: 27400 },
    { label: 'Sat', users: 71200, recharge: 34800 },
    { label: 'Sun', users: 58400, recharge: 25900 },
  ],
  '30D': [
    { label: 'W1', users: 82400, recharge: 68000 },
    { label: 'W2', users: 94100, recharge: 79500 },
    { label: 'W3', users: 112600, recharge: 96200 },
    { label: 'W4', users: 125480, recharge: 118400 },
  ],
  '90D': [
    { label: 'Oct', users: 74200, recharge: 210000 },
    { label: 'Nov', users: 98600, recharge: 284000 },
    { label: 'Dec', users: 125480, recharge: 362100 },
  ],
  '1Y': [
    { label: 'Q1', users: 32000, recharge: 195000 },
    { label: 'Q2', users: 58400, recharge: 410000 },
    { label: 'Q3', users: 89200, recharge: 685000 },
    { label: 'Q4', users: 125480, recharge: 940000 },
  ],
};

export const DEMO_USERS: ManagedUser[] = [
  {
    id: 'u-1',
    userId: '#U10001',
    username: 'Riya_Queen',
    country: 'Bangladesh',
    status: 'Online',
    vipLevel: 'SVIP',
    coins: 125450,
    diamonds: 4820,
    joined: 'Today 14:32',
    avatarColor: '#7138F5',
  },
  {
    id: 'u-2',
    userId: '#U10002',
    username: 'Gaming_Boy',
    country: 'India',
    status: 'Offline',
    vipLevel: '-',
    coins: 68250,
    diamonds: 940,
    joined: 'Today 13:21',
    avatarColor: '#2563EB',
  },
  {
    id: 'u-3',
    userId: '#U10003',
    username: 'Sweet_Dream',
    country: 'Saudi Arabia',
    status: 'Online',
    vipLevel: 'Gold',
    coins: 92770,
    diamonds: 2150,
    joined: 'Today 12:45',
    avatarColor: '#EC4899',
  },
  {
    id: 'u-4',
    userId: '#U10004',
    username: 'Bangla_Boss',
    country: 'Bangladesh',
    status: 'Offline',
    vipLevel: 'VIP',
    coins: 45120,
    diamonds: 610,
    joined: 'Today 11:32',
    avatarColor: '#10B981',
  },
  {
    id: 'u-5',
    userId: '#U10005',
    username: 'Cute_Pakhi',
    country: 'Singapore',
    status: 'Online',
    vipLevel: 'Silver',
    coins: 72660,
    diamonds: 1320,
    joined: 'Today 10:12',
    avatarColor: '#F59E0B',
  },
  {
    id: 'u-6',
    userId: '#U10006',
    username: 'Spam_Bot99',
    country: 'Nigeria',
    status: 'Banned',
    vipLevel: '-',
    coins: 0,
    diamonds: 0,
    joined: 'Yesterday',
    avatarColor: '#EF4444',
  },
];

export const COUNTRY_PERFORMANCE: CountryPerformance[] = [
  {
    country: 'Bangladesh',
    flag: '🇧🇩',
    lastMonth: 48240,
    currentMonth: 61890,
    trendPercent: 28.3,
    activeUsers: 54210,
  },
  {
    country: 'India',
    flag: '🇮🇳',
    lastMonth: 36150,
    currentMonth: 42910,
    trendPercent: 18.7,
    activeUsers: 38420,
  },
  {
    country: 'Saudi Arabia',
    flag: '🇸🇦',
    lastMonth: 29800,
    currentMonth: 35420,
    trendPercent: 18.9,
    activeUsers: 14120,
  },
  {
    country: 'Philippines',
    flag: '🇵🇭',
    lastMonth: 12410,
    currentMonth: 11850,
    trendPercent: -4.5,
    activeUsers: 9840,
  },
  {
    country: 'Singapore',
    flag: '🇸🇬',
    lastMonth: 14200,
    currentMonth: 17940,
    trendPercent: 26.3,
    activeUsers: 8890,
  },
];

export const REGIONAL_NETWORK = [
  { label: 'MANAGERS', count: 5, color: 'text-blue-600' },
  { label: 'SUPER ADMINS', count: 21, color: 'text-violet-600' },
  { label: 'ADMINS', count: 64, color: 'text-emerald-600' },
  { label: 'BD ADMINS', count: 120, color: 'text-cyan-600' },
  { label: 'AGENCIES', count: 296, color: 'text-amber-600' },
  { label: 'HOSTS', count: 388, color: 'text-pink-600' },
];

export const RECENT_ACTIVITIES: ActivityEvent[] = [
  {
    id: 'act-1',
    type: 'gift',
    title: 'A new gift was sent',
    detail: 'Riya_Queen sent Galaxy Rocket (1,000 💎)',
    timeAgo: '2 min ago',
  },
  {
    id: 'act-2',
    type: 'user',
    title: 'New user registered',
    detail: 'Nadia_Voice joined from Bangladesh',
    timeAgo: '3 min ago',
  },
  {
    id: 'act-3',
    type: 'room',
    title: 'Room created',
    detail: 'Late Night Bangla Adda is now live',
    timeAgo: '5 min ago',
  },
  {
    id: 'act-4',
    type: 'report',
    title: 'User reported',
    detail: 'Report #4092 submitted in Room #385540',
    timeAgo: '7 min ago',
  },
  {
    id: 'act-5',
    type: 'withdraw',
    title: 'Withdrawal request',
    detail: 'bKash payout ($120.00) awaiting approval',
    timeAgo: '9 min ago',
  },
];

export const SERVER_HEALTH: ServerServiceHealth[] = [
  { name: 'Database', provider: 'Supabase PostgreSQL', status: 'Healthy', latencyMs: 24 },
  { name: 'Voice Server', provider: 'Agora RTC', status: 'Healthy', latencyMs: 31 },
  { name: 'Storage', provider: 'Supabase Storage', status: 'Healthy', latencyMs: 42 },
  { name: 'API Server', provider: 'Edge Functions', status: 'Healthy', latencyMs: 19 },
];
