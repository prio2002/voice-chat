import { useState } from "react";
import { Check, Eye, X } from "lucide-react";
import {
  canModerateReports,
  type AdminSession,
  type ReportRecord,
  type ReportStatus,
} from "../types/admin";

interface ReportsViewProps {
  session: AdminSession;
  reports: ReportRecord[];
  onUpdateStatus: (reportId: string, status: ReportStatus) => Promise<void>;
}

export function ReportsView({
  session,
  reports,
  onUpdateStatus,
}: ReportsViewProps) {
  const [filter, setFilter] = useState<ReportStatus | "all">("all");
  const [busyId, setBusyId] = useState<string | null>(null);
  const canModerate = canModerateReports(session.role);

  const visible =
    filter === "all" ? reports : reports.filter((r) => r.status === filter);

  async function handleStatus(reportId: string, status: ReportStatus) {
    setBusyId(reportId);
    try {
      await onUpdateStatus(reportId, status);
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
          <h2 style={{ margin: 0, fontSize: 18 }}>Reports Management</h2>
          <p style={{ margin: "4px 0 0", fontSize: 13, color: "var(--text-muted)" }}>
            Review abuse reports submitted by MyVoice users.
          </p>
        </div>

        <select
          className="select"
          style={{ width: 160 }}
          value={filter}
          onChange={(e) => setFilter(e.target.value as ReportStatus | "all")}
        >
          <option value="all">All Statuses</option>
          <option value="open">Open</option>
          <option value="reviewing">Reviewing</option>
          <option value="resolved">Resolved</option>
          <option value="dismissed">Dismissed</option>
        </select>
      </div>

      <div className="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Reason &amp; Details</th>
              <th>Target</th>
              <th>Reporter</th>
              <th>Status</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            {visible.map((report) => (
              <tr key={report.id}>
                <td>
                  <div style={{ fontWeight: 700 }}>{report.reason}</div>
                  <div style={{ fontSize: 12, color: "var(--text-muted)" }}>
                    {report.details || "No additional details"}
                  </div>
                </td>
                <td>
                  {report.reportedUserName && (
                    <div>User: {report.reportedUserName}</div>
                  )}
                  {report.roomTitle && (
                    <div style={{ fontSize: 12, color: "var(--text-muted)" }}>
                      Room: {report.roomTitle}
                    </div>
                  )}
                </td>
                <td>{report.reporterName}</td>
                <td>
                  <span
                    className={`badge ${
                      report.status === "open"
                        ? "badge-danger"
                        : report.status === "reviewing"
                          ? "badge-warning"
                          : report.status === "resolved"
                            ? "badge-success"
                            : "badge-muted"
                    }`}
                  >
                    {report.status}
                  </span>
                </td>
                <td>
                  {canModerate && (
                    <div style={{ display: "flex", gap: 6, flexWrap: "wrap" }}>
                      {report.status === "open" && (
                        <button
                          type="button"
                          className="btn btn-sm btn-secondary"
                          disabled={busyId === report.id}
                          onClick={() => handleStatus(report.id, "reviewing")}
                        >
                          <Eye size={13} /> Review
                        </button>
                      )}
                      {report.status !== "resolved" && (
                        <button
                          type="button"
                          className="btn btn-sm btn-success"
                          disabled={busyId === report.id}
                          onClick={() => handleStatus(report.id, "resolved")}
                        >
                          <Check size={13} /> Resolve
                        </button>
                      )}
                      {report.status !== "dismissed" && (
                        <button
                          type="button"
                          className="btn btn-sm btn-danger"
                          disabled={busyId === report.id}
                          onClick={() => handleStatus(report.id, "dismissed")}
                        >
                          <X size={13} /> Dismiss
                        </button>
                      )}
                    </div>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
