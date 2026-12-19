export type UserRole = "user" | "moderator" | "admin";
export type AccountStatus = "active" | "suspended" | "banned";
export type ReportStatus = "open" | "reviewing" | "resolved" | "dismissed";

export interface AdminSession {
  id: string;
  email: string;
  displayName: string;
  role: Exclude<UserRole, "user">;
  isPreviewMode: boolean;
}

export interface AdminUserRecord {
  id: string;
  email: string;
  username: string;
  displayName: string;
  role: UserRole;
  accountStatus: AccountStatus;
  isOnline: boolean;
  createdAt: string;
}

export interface VoiceRoomRecord {
  id: string;
  title: string;
  category: string;
  hostName: string;
  agoraChannelName: string;
  maxSpeakers: number;
  isLive: boolean;
  createdAt: string;
}

export interface ReportRecord {
  id: string;
  reporterName: string;
  reportedUserName: string | null;
  roomTitle: string | null;
  reason: string;
  details: string;
  status: ReportStatus;
  createdAt: string;
}

export interface AnalyticsSummary {
  totalUsers: number;
  activeUsers: number;
  bannedUsers: number;
  liveRooms: number;
  totalRooms: number;
  openReports: number;
  resolvedReports: number;
}

/**
 * Role-Based Access Control (RBAC) helpers.
 * Backend authorization is ALSO strictly enforced by PostgreSQL RLS (`public.is_admin()`).
 */
export function canAccessAdminDashboard(
  role: UserRole,
  status: AccountStatus,
): boolean {
  return (role === "admin" || role === "moderator") && status === "active";
}

export function canBanUsers(role: UserRole): boolean {
  return role === "admin";
}

export function canManageRoles(role: UserRole): boolean {
  return role === "admin";
}

export function canModerateRooms(role: UserRole): boolean {
  return role === "admin" || role === "moderator";
}

export function canModerateReports(role: UserRole): boolean {
  return role === "admin" || role === "moderator";
}
