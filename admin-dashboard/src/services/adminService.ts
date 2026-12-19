import { supabase } from "../lib/supabase";
import {
  canAccessAdminDashboard,
  type AccountStatus,
  type AdminSession,
  type AdminUserRecord,
  type AnalyticsSummary,
  type ReportRecord,
  type ReportStatus,
  type UserRole,
  type VoiceRoomRecord,
} from "../types/admin";

export const PREVIEW_USERS: AdminUserRecord[] = [
  {
    id: "u-1",
    email: "admin@myvoice.app",
    username: "prio_admin",
    displayName: "Prio Sarkar",
    role: "admin",
    accountStatus: "active",
    isOnline: true,
    createdAt: "2026-12-01T10:00:00Z",
  },
  {
    id: "u-2",
    email: "rafi@myvoice.app",
    username: "rafi_host",
    displayName: "Rafi Hasan",
    role: "moderator",
    accountStatus: "active",
    isOnline: true,
    createdAt: "2026-12-04T14:20:00Z",
  },
  {
    id: "u-3",
    email: "nadia@myvoice.app",
    username: "nadia_sings",
    displayName: "Nadia Islam",
    role: "user",
    accountStatus: "active",
    isOnline: true,
    createdAt: "2026-12-07T08:15:00Z",
  },
  {
    id: "u-4",
    email: "spammer@example.com",
    username: "spam_bot_99",
    displayName: "Spam Bot",
    role: "user",
    accountStatus: "banned",
    isOnline: false,
    createdAt: "2026-12-12T18:45:00Z",
  },
];

export const PREVIEW_ROOMS: VoiceRoomRecord[] = [
  {
    id: "r-101",
    title: "Late Night Bangla Adda",
    category: "Chill",
    hostName: "Rafi Hasan",
    agoraChannelName: "myvoice_room_101",
    maxSpeakers: 8,
    isLive: true,
    createdAt: "2026-12-19T14:10:00Z",
  },
  {
    id: "r-102",
    title: "Acoustic Guitar & Singing",
    category: "Music",
    hostName: "Nadia Islam",
    agoraChannelName: "myvoice_room_102",
    maxSpeakers: 8,
    isLive: true,
    createdAt: "2026-12-19T15:05:00Z",
  },
  {
    id: "r-103",
    title: "Cricket Match Live Watch",
    category: "Sports",
    hostName: "Sakib Chowdhury",
    agoraChannelName: "myvoice_room_103",
    maxSpeakers: 8,
    isLive: false,
    createdAt: "2026-12-18T19:30:00Z",
  },
];

export const PREVIEW_REPORTS: ReportRecord[] = [
  {
    id: "rep-1",
    reporterName: "Nadia Islam",
    reportedUserName: "Spam Bot",
    roomTitle: "Acoustic Guitar & Singing",
    reason: "Spam / Unwanted links in chat",
    details: "Repeatedly posting phishing links in the room text chat.",
    status: "open",
    createdAt: "2026-12-19T15:20:00Z",
  },
  {
    id: "rep-2",
    reporterName: "Rafi Hasan",
    reportedUserName: "Unknown Guest",
    roomTitle: "Late Night Bangla Adda",
    reason: "Disruptive audio",
    details: "Playing loud distorted audio on speaker seat 4.",
    status: "reviewing",
    createdAt: "2026-12-19T14:50:00Z",
  },
];

export function computeAnalytics(
  users: AdminUserRecord[],
  rooms: VoiceRoomRecord[],
  reports: ReportRecord[],
): AnalyticsSummary {
  return {
    totalUsers: users.length,
    activeUsers: users.filter((u) => u.accountStatus === "active").length,
    bannedUsers: users.filter((u) => u.accountStatus === "banned").length,
    liveRooms: rooms.filter((r) => r.isLive).length,
    totalRooms: rooms.length,
    openReports: reports.filter(
      (r) => r.status === "open" || r.status === "reviewing",
    ).length,
    resolvedReports: reports.filter((r) => r.status === "resolved").length,
  };
}

export async function signInAsAdmin(
  email: string,
  password: string,
): Promise<AdminSession> {
  if (!supabase) {
    throw new Error(
      "Supabase is not configured. Add VITE_SUPABASE_URL and VITE_SUPABASE_ANON_KEY to admin-dashboard/.env, or click Preview Admin UI.",
    );
  }

  const { data, error } = await supabase.auth.signInWithPassword({
    email: email.trim().toLowerCase(),
    password,
  });

  if (error || !data.user) {
    throw new Error(error?.message ?? "Invalid email or password.");
  }

  const { data: userRow, error: roleError } = await supabase
    .from("users")
    .select("role, account_status, profiles(display_name)")
    .eq("id", data.user.id)
    .single();

  if (roleError || !userRow) {
    await supabase.auth.signOut();
    throw new Error("Could not verify administrator permissions.");
  }

  const role = userRow.role as UserRole;
  const status = userRow.account_status as AccountStatus;

  if (!canAccessAdminDashboard(role, status)) {
    await supabase.auth.signOut();
    throw new Error(
      "Access Denied: Only active administrators or moderators can access this dashboard.",
    );
  }

  const profileData = Array.isArray(userRow.profiles)
    ? userRow.profiles[0]
    : userRow.profiles;

  return {
    id: data.user.id,
    email: data.user.email ?? email,
    displayName:
      (profileData as { display_name?: string } | null)?.display_name ??
      "Administrator",
    role: role as Exclude<UserRole, "user">,
    isPreviewMode: false,
  };
}

export async function restoreAdminSession(): Promise<AdminSession | null> {
  if (!supabase) return null;

  const {
    data: { session },
  } = await supabase.auth.getSession();

  if (!session?.user) return null;

  const { data: userRow } = await supabase
    .from("users")
    .select("role, account_status, profiles(display_name)")
    .eq("id", session.user.id)
    .maybeSingle();

  if (!userRow) return null;

  const role = userRow.role as UserRole;
  const status = userRow.account_status as AccountStatus;
  if (!canAccessAdminDashboard(role, status)) {
    await supabase.auth.signOut();
    return null;
  }

  const profileData = Array.isArray(userRow.profiles)
    ? userRow.profiles[0]
    : userRow.profiles;

  return {
    id: session.user.id,
    email: session.user.email ?? "",
    displayName:
      (profileData as { display_name?: string } | null)?.display_name ??
      "Administrator",
    role: role as Exclude<UserRole, "user">,
    isPreviewMode: false,
  };
}

export async function signOutAdmin(): Promise<void> {
  if (supabase) {
    await supabase.auth.signOut();
  }
}

export async function fetchAdminUsers(): Promise<AdminUserRecord[]> {
  if (!supabase) return PREVIEW_USERS;

  const { data, error } = await supabase
    .from("users")
    .select(
      "id, email, role, account_status, created_at, profiles(username, display_name, is_online)",
    )
    .order("created_at", { ascending: false });

  if (error) throw new Error(error.message);

  return (data ?? []).map((row) => {
    const profile = (Array.isArray(row.profiles)
      ? row.profiles[0]
      : row.profiles) as {
      username?: string;
      display_name?: string;
      is_online?: boolean;
    } | null;

    return {
      id: row.id as string,
      email: row.email as string,
      username: profile?.username ?? "user",
      displayName: profile?.display_name ?? "MyVoice User",
      role: row.role as UserRole,
      accountStatus: row.account_status as AccountStatus,
      isOnline: profile?.is_online ?? false,
      createdAt: row.created_at as string,
    };
  });
}

export async function updateUserStatus(
  userId: string,
  accountStatus: AccountStatus,
): Promise<void> {
  if (!supabase) return;
  const { error } = await supabase
    .from("users")
    .update({ account_status: accountStatus })
    .eq("id", userId);
  if (error) throw new Error(error.message);
}

export async function updateUserRole(
  userId: string,
  role: UserRole,
): Promise<void> {
  if (!supabase) return;
  const { error } = await supabase
    .from("users")
    .update({ role })
    .eq("id", userId);
  if (error) throw new Error(error.message);
}

export async function fetchVoiceRooms(): Promise<VoiceRoomRecord[]> {
  if (!supabase) return PREVIEW_ROOMS;

  const { data, error } = await supabase
    .from("voice_rooms")
    .select(
      "id, title, category, agora_channel_name, max_speakers, is_live, created_at, profiles(display_name)",
    )
    .order("created_at", { ascending: false });

  if (error) throw new Error(error.message);

  return (data ?? []).map((row) => {
    const host = (Array.isArray(row.profiles)
      ? row.profiles[0]
      : row.profiles) as { display_name?: string } | null;
    return {
      id: row.id as string,
      title: row.title as string,
      category: row.category as string,
      hostName: host?.display_name ?? "Host",
      agoraChannelName: row.agora_channel_name as string,
      maxSpeakers: (row.max_speakers as number) ?? 8,
      isLive: Boolean(row.is_live),
      createdAt: row.created_at as string,
    };
  });
}

export async function closeVoiceRoom(roomId: string): Promise<void> {
  if (!supabase) return;
  const { error } = await supabase
    .from("voice_rooms")
    .update({ is_live: false, ended_at: new Date().toISOString() })
    .eq("id", roomId);
  if (error) throw new Error(error.message);
}

export async function deleteVoiceRoom(roomId: string): Promise<void> {
  if (!supabase) return;
  const { error } = await supabase.from("voice_rooms").delete().eq("id", roomId);
  if (error) throw new Error(error.message);
}

export async function fetchReports(): Promise<ReportRecord[]> {
  if (!supabase) return PREVIEW_REPORTS;

  const { data, error } = await supabase
    .from("reports")
    .select(
      "id, reason, details, status, created_at, reporter:profiles!reports_reporter_id_fkey(display_name), reported:profiles!reports_reported_user_id_fkey(display_name), room:voice_rooms(title)",
    )
    .order("created_at", { ascending: false });

  if (error) throw new Error(error.message);

  return (data ?? []).map((row) => {
    const reporter = (Array.isArray(row.reporter)
      ? row.reporter[0]
      : row.reporter) as { display_name?: string } | null;
    const reported = (Array.isArray(row.reported)
      ? row.reported[0]
      : row.reported) as { display_name?: string } | null;
    const room = (Array.isArray(row.room) ? row.room[0] : row.room) as {
      title?: string;
    } | null;

    return {
      id: row.id as string,
      reporterName: reporter?.display_name ?? "User",
      reportedUserName: reported?.display_name ?? null,
      roomTitle: room?.title ?? null,
      reason: row.reason as string,
      details: (row.details as string) ?? "",
      status: row.status as ReportStatus,
      createdAt: row.created_at as string,
    };
  });
}

export async function updateReportStatus(
  reportId: string,
  status: ReportStatus,
  reviewerId: string,
): Promise<void> {
  if (!supabase) return;
  const { error } = await supabase
    .from("reports")
    .update({ status, reviewed_by: reviewerId })
    .eq("id", reportId);
  if (error) throw new Error(error.message);
}
