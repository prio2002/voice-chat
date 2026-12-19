import { useCallback, useEffect, useState } from "react";
import {
  BarChart3,
  Flag,
  LogOut,
  Menu,
  Radio,
  RefreshCw,
  Shield,
  Users,
  X,
} from "lucide-react";
import { AdminLogin } from "./components/AdminLogin";
import { AnalyticsView } from "./components/AnalyticsView";
import { ReportsView } from "./components/ReportsView";
import { RoomsView } from "./components/RoomsView";
import { UsersView } from "./components/UsersView";
import {
  closeVoiceRoom,
  computeAnalytics,
  deleteVoiceRoom,
  fetchAdminUsers,
  fetchReports,
  fetchVoiceRooms,
  restoreAdminSession,
  signOutAdmin,
  updateReportStatus,
  updateUserRole,
  updateUserStatus,
} from "./services/adminService";
import type {
  AccountStatus,
  AdminSession,
  AdminUserRecord,
  ReportRecord,
  ReportStatus,
  UserRole,
  VoiceRoomRecord,
} from "./types/admin";

type TabId = "analytics" | "users" | "rooms" | "reports";

export function App() {
  const [session, setSession] = useState<AdminSession | null>(null);
  const [checkingSession, setCheckingSession] = useState(true);
  const [activeTab, setActiveTab] = useState<TabId>("analytics");
  const [drawerOpen, setDrawerOpen] = useState(false);

  const [users, setUsers] = useState<AdminUserRecord[]>([]);
  const [rooms, setRooms] = useState<VoiceRoomRecord[]>([]);
  const [reports, setReports] = useState<ReportRecord[]>([]);
  const [loadingData, setLoadingData] = useState(false);
  const [errorBanner, setErrorBanner] = useState<string | null>(null);

  const loadDashboardData = useCallback(async () => {
    setLoadingData(true);
    setErrorBanner(null);
    try {
      const [u, r, rep] = await Promise.all([
        fetchAdminUsers(),
        fetchVoiceRooms(),
        fetchReports(),
      ]);
      setUsers(u);
      setRooms(r);
      setReports(rep);
    } catch (err) {
      setErrorBanner(
        err instanceof Error ? err.message : "Failed to load admin data.",
      );
    } finally {
      setLoadingData(false);
    }
  }, []);

  useEffect(() => {
    restoreAdminSession()
      .then((restored) => {
        if (restored) setSession(restored);
      })
      .finally(() => setCheckingSession(false));
  }, []);

  useEffect(() => {
    if (session) {
      void loadDashboardData();
    }
  }, [session, loadDashboardData]);

  async function handleStatusChange(userId: string, nextStatus: AccountStatus) {
    setErrorBanner(null);
    try {
      await updateUserStatus(userId, nextStatus);
      setUsers((prev) =>
        prev.map((u) =>
          u.id === userId ? { ...u, accountStatus: nextStatus } : u,
        ),
      );
    } catch (err) {
      setErrorBanner(
        err instanceof Error ? err.message : "Failed to update user status.",
      );
    }
  }

  async function handleRoleChange(userId: string, nextRole: UserRole) {
    setErrorBanner(null);
    try {
      await updateUserRole(userId, nextRole);
      setUsers((prev) =>
        prev.map((u) => (u.id === userId ? { ...u, role: nextRole } : u)),
      );
    } catch (err) {
      setErrorBanner(
        err instanceof Error ? err.message : "Failed to update user role.",
      );
    }
  }

  async function handleCloseRoom(roomId: string) {
    setErrorBanner(null);
    try {
      await closeVoiceRoom(roomId);
      setRooms((prev) =>
        prev.map((r) => (r.id === roomId ? { ...r, isLive: false } : r)),
      );
    } catch (err) {
      setErrorBanner(
        err instanceof Error ? err.message : "Failed to close room.",
      );
    }
  }

  async function handleDeleteRoom(roomId: string) {
    setErrorBanner(null);
    try {
      await deleteVoiceRoom(roomId);
      setRooms((prev) => prev.filter((r) => r.id !== roomId));
    } catch (err) {
      setErrorBanner(
        err instanceof Error ? err.message : "Failed to delete room.",
      );
    }
  }

  async function handleReportStatus(reportId: string, status: ReportStatus) {
    if (!session) return;
    setErrorBanner(null);
    try {
      await updateReportStatus(reportId, status, session.id);
      setReports((prev) =>
        prev.map((r) => (r.id === reportId ? { ...r, status } : r)),
      );
    } catch (err) {
      setErrorBanner(
        err instanceof Error ? err.message : "Failed to update report.",
      );
    }
  }

  async function handleLogout() {
    await signOutAdmin();
    setSession(null);
  }

  if (checkingSession) {
    return (
      <div className="login-shell">
        <div style={{ color: "var(--text-muted)" }}>
          Verifying administrator session...
        </div>
      </div>
    );
  }

  if (!session) {
    return <AdminLogin onLoginSuccess={setSession} />;
  }

  const analytics = computeAnalytics(users, rooms, reports);

  const navItems: { id: TabId; label: string; icon: typeof BarChart3 }[] = [
    { id: "analytics", label: "Analytics", icon: BarChart3 },
    { id: "users", label: "Users", icon: Users },
    { id: "rooms", label: "Voice Rooms", icon: Radio },
    { id: "reports", label: "Reports", icon: Flag },
  ];

  return (
    <div className="app-shell">
      <aside className={`sidebar ${drawerOpen ? "open" : ""}`}>
        <div
          style={{
            display: "flex",
            alignItems: "center",
            justifyContent: "space-between",
            marginBottom: 18,
          }}
        >
          <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
            <div className="brand-mark" style={{ width: 38, height: 38 }}>
              <Radio size={20} />
            </div>
            <div>
              <div style={{ fontWeight: 800, fontSize: 16 }}>MyVoice</div>
              <div style={{ fontSize: 11, color: "var(--text-muted)" }}>
                Admin Console
              </div>
            </div>
          </div>

          <button
            type="button"
            className="btn btn-secondary btn-sm mobile-menu-btn"
            onClick={() => setDrawerOpen(false)}
          >
            <X size={16} />
          </button>
        </div>

        {navItems.map((item) => {
          const Icon = item.icon;
          return (
            <button
              key={item.id}
              type="button"
              className={`nav-item ${activeTab === item.id ? "active" : ""}`}
              onClick={() => {
                setActiveTab(item.id);
                setDrawerOpen(false);
              }}
            >
              <Icon size={18} />
              <span>{item.label}</span>
            </button>
          );
        })}

        <div style={{ marginTop: "auto", paddingTop: 16, borderTop: "1px solid var(--border)" }}>
          <div style={{ display: "flex", alignItems: "center", gap: 8, marginBottom: 10 }}>
            <Shield size={16} color="var(--secondary)" />
            <div style={{ minWidth: 0 }}>
              <div style={{ fontSize: 13, fontWeight: 700 }}>{session.displayName}</div>
              <div style={{ fontSize: 11, color: "var(--secondary)", textTransform: "uppercase" }}>
                {session.role}
              </div>
            </div>
          </div>
          <button
            type="button"
            className="btn btn-secondary"
            style={{ width: "100%" }}
            onClick={handleLogout}
          >
            <LogOut size={15} /> Sign Out
          </button>
        </div>
      </aside>

      <div className="main-area">
        <header className="topbar">
          <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
            <button
              type="button"
              className="btn btn-secondary btn-sm mobile-menu-btn"
              onClick={() => setDrawerOpen(true)}
            >
              <Menu size={18} />
            </button>
            <h1 style={{ margin: 0, fontSize: 18, textTransform: "capitalize" }}>
              {activeTab}
            </h1>
            {session.isPreviewMode && (
              <span className="badge badge-warning">Preview Mode</span>
            )}
          </div>

          <button
            type="button"
            className="btn btn-secondary btn-sm"
            disabled={loadingData}
            onClick={() => void loadDashboardData()}
          >
            <RefreshCw size={14} />
            {loadingData ? "Syncing..." : "Refresh"}
          </button>
        </header>

        <main className="content">
          {errorBanner && <div className="alert-error">{errorBanner}</div>}

          {activeTab === "analytics" && (
            <AnalyticsView analytics={analytics} rooms={rooms} />
          )}
          {activeTab === "users" && (
            <UsersView
              session={session}
              users={users}
              onStatusChange={handleStatusChange}
              onRoleChange={handleRoleChange}
            />
          )}
          {activeTab === "rooms" && (
            <RoomsView
              session={session}
              rooms={rooms}
              onCloseRoom={handleCloseRoom}
              onDeleteRoom={handleDeleteRoom}
            />
          )}
          {activeTab === "reports" && (
            <ReportsView
              session={session}
              reports={reports}
              onUpdateStatus={handleReportStatus}
            />
          )}
        </main>
      </div>
    </div>
  );
}

export default App;
