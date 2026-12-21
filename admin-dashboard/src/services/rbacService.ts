import type { AdminRole } from '../types/admin';

export type PermissionCode =
  | '*'
  | 'finance.view'
  | 'finance.withdrawals.approve'
  | 'finance.refunds.approve'
  | 'wallet.view'
  | 'wallet.adjust'
  | 'moderation.view'
  | 'moderation.warn'
  | 'moderation.suspend'
  | 'rooms.moderate'
  | 'rooms.manage'
  | 'support.view'
  | 'support.reply'
  | 'disputes.escalate'
  | 'agency.view'
  | 'agency.approve'
  | 'host.kyc.verify'
  | 'users.view'
  | 'gifts.manage'
  | 'games.manage'
  | 'reports.view'
  | 'reports.export'
  | 'system.settings';

const ROLE_PERMISSION_MAP: Record<AdminRole, PermissionCode[]> = {
  'Super Admin': ['*'],
  'Regional Admin': ['users.view', 'rooms.moderate', 'reports.view'],
  Manager: ['users.view', 'rooms.manage', 'gifts.manage', 'games.manage', 'reports.view'],
  'Super Admin Assistant': ['users.view', 'rooms.manage', 'reports.view', 'support.view'],
  'Finance Admin': [
    'finance.view',
    'finance.withdrawals.approve',
    'finance.refunds.approve',
    'wallet.view',
    'wallet.adjust',
    'reports.export',
  ],
  'BD Admin': ['agency.view', 'reports.view'],
  'Agency Admin': ['agency.view', 'agency.approve', 'host.kyc.verify'],
  'Customer Support Admin': ['support.view', 'support.reply', 'disputes.escalate'],
};

/**
 * Checks whether an admin role holds a specific granular permission.
 * Note: This mirrors PostgreSQL `public.has_admin_permission()` for UI gating;
 * all authoritative checks are enforced server-side via RLS and Edge Functions.
 */
export function hasPermission(role: AdminRole, permission: PermissionCode): boolean {
  const perms = ROLE_PERMISSION_MAP[role] ?? [];
  return perms.includes('*') || perms.includes(permission);
}

export function getRolePermissions(role: AdminRole): PermissionCode[] {
  return [...(ROLE_PERMISSION_MAP[role] ?? [])];
}
