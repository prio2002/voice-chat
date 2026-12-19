import { useState } from "react";
import { Ban, CheckCircle2, Search } from "lucide-react";
import {
  canBanUsers,
  canManageRoles,
  type AccountStatus,
  type AdminSession,
  type AdminUserRecord,
  type UserRole,
} from "../types/admin";

interface UsersViewProps {
  session: AdminSession;
  users: AdminUserRecord[];
  onStatusChange: (userId: string, nextStatus: AccountStatus) => Promise<void>;
  onRoleChange: (userId: string, nextRole: UserRole) => Promise<void>;
}

export function UsersView({
  session,
  users,
  onStatusChange,
  onRoleChange,
}: UsersViewProps) {
  const [query, setQuery] = useState("");
  const [busyId, setBusyId] = useState<string | null>(null);

  const allowBan = canBanUsers(session.role);
  const allowRoles = canManageRoles(session.role);

  const filtered = users.filter((u) => {
    const q = query.trim().toLowerCase();
    if (!q) return true;
    return (
      u.displayName.toLowerCase().includes(q) ||
      u.username.toLowerCase().includes(q) ||
      u.email.toLowerCase().includes(q)
    );
  });

  async function handleToggleBan(user: AdminUserRecord) {
    setBusyId(user.id);
    try {
      const next: AccountStatus =
        user.accountStatus === "banned" ? "active" : "banned";
      await onStatusChange(user.id, next);
    } finally {
      setBusyId(null);
    }
  }

  async function handleRole(userId: string, role: UserRole) {
    setBusyId(userId);
    try {
      await onRoleChange(userId, role);
    } finally {
      setBusyId(null);
    }
  }

  return (
    <div className="card">
      <div
        style={{
          display: "flex",
          flexWrap: "wrap",
          gap: 12,
          justifyContent: "space-between",
          alignItems: "center",
          marginBottom: 16,
        }}
      >
        <div>
          <h2 style={{ margin: 0, fontSize: 18 }}>User Management</h2>
          <p style={{ margin: "4px 0 0", fontSize: 13, color: "var(--text-muted)" }}>
            {allowBan
              ? "Manage user roles, ban or unban accounts."
              : "Moderator view: only full Administrators can ban users or edit roles."}
          </p>
        </div>

        <div style={{ position: "relative", minWidth: 240 }}>
          <Search
            size={15}
            style={{
              position: "absolute",
              left: 12,
              top: "50%",
              transform: "translateY(-50%)",
              color: "var(--text-muted)",
            }}
          />
          <input
            className="input"
            style={{ paddingLeft: 36 }}
            placeholder="Search name, @username, email..."
            value={query}
            onChange={(e) => setQuery(e.target.value)}
          />
        </div>
      </div>

      <div className="table-wrap">
        <table>
          <thead>
            <tr>
              <th>User</th>
              <th>Email</th>
              <th>Role</th>
              <th>Status</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            {filtered.map((user) => {
              const isSelf = user.id === session.id;
              const isBanned = user.accountStatus === "banned";
              return (
                <tr key={user.id}>
                  <td>
                    <div style={{ fontWeight: 700 }}>{user.displayName}</div>
                    <div style={{ fontSize: 12, color: "var(--text-muted)" }}>
                      @{user.username}
                    </div>
                  </td>
                  <td>{user.email}</td>
                  <td>
                    {allowRoles && !isSelf ? (
                      <select
                        className="select"
                        style={{ width: 130, padding: "6px 10px" }}
                        value={user.role}
                        disabled={busyId === user.id}
                        onChange={(e) =>
                          handleRole(user.id, e.target.value as UserRole)
                        }
                      >
                        <option value="user">user</option>
                        <option value="moderator">moderator</option>
                        <option value="admin">admin</option>
                      </select>
                    ) : (
                      <span className="badge badge-primary">{user.role}</span>
                    )}
                  </td>
                  <td>
                    <span
                      className={`badge ${
                        isBanned
                          ? "badge-danger"
                          : user.accountStatus === "suspended"
                            ? "badge-warning"
                            : "badge-success"
                      }`}
                    >
                      {user.accountStatus}
                    </span>
                  </td>
                  <td>
                    {allowBan && !isSelf ? (
                      <button
                        type="button"
                        className={`btn btn-sm ${
                          isBanned ? "btn-success" : "btn-danger"
                        }`}
                        disabled={busyId === user.id}
                        onClick={() => handleToggleBan(user)}
                      >
                        {isBanned ? (
                          <>
                            <CheckCircle2 size={14} /> Unban
                          </>
                        ) : (
                          <>
                            <Ban size={14} /> Ban
                          </>
                        )}
                      </button>
                    ) : (
                      <span style={{ fontSize: 12, color: "var(--text-muted)" }}>
                        {isSelf ? "Current admin" : "Restricted"}
                      </span>
                    )}
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
    </div>
  );
}
