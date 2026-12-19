import { describe, expect, it } from "vitest";
import {
  canAccessAdminDashboard,
  canBanUsers,
  canManageRoles,
  canModerateReports,
  canModerateRooms,
} from "./admin";
import {
  computeAnalytics,
  PREVIEW_REPORTS,
  PREVIEW_ROOMS,
  PREVIEW_USERS,
} from "../services/adminService";

describe("Admin Dashboard Role-Based Access Control (RBAC)", () => {
  it("allows only active admins and moderators to access the dashboard", () => {
    expect(canAccessAdminDashboard("admin", "active")).toBe(true);
    expect(canAccessAdminDashboard("moderator", "active")).toBe(true);

    // Regular users are always denied
    expect(canAccessAdminDashboard("user", "active")).toBe(false);

    // Banned or suspended staff are denied
    expect(canAccessAdminDashboard("admin", "banned")).toBe(false);
    expect(canAccessAdminDashboard("moderator", "suspended")).toBe(false);
  });

  it("restricts banning users and role management to full administrators", () => {
    expect(canBanUsers("admin")).toBe(true);
    expect(canManageRoles("admin")).toBe(true);

    expect(canBanUsers("moderator")).toBe(false);
    expect(canManageRoles("moderator")).toBe(false);
    expect(canBanUsers("user")).toBe(false);
  });

  it("allows admins and moderators to moderate rooms and reports", () => {
    expect(canModerateRooms("admin")).toBe(true);
    expect(canModerateRooms("moderator")).toBe(true);
    expect(canModerateRooms("user")).toBe(false);

    expect(canModerateReports("admin")).toBe(true);
    expect(canModerateReports("moderator")).toBe(true);
    expect(canModerateReports("user")).toBe(false);
  });

  it("computes accurate analytics totals", () => {
    const summary = computeAnalytics(PREVIEW_USERS, PREVIEW_ROOMS, PREVIEW_REPORTS);
    expect(summary.totalUsers).toBe(4);
    expect(summary.activeUsers).toBe(3);
    expect(summary.bannedUsers).toBe(1);
    expect(summary.liveRooms).toBe(2);
    expect(summary.openReports).toBe(2);
  });
});
