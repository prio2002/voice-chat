import { Users, Radio, Flag, Ban } from "lucide-react";
import type { AnalyticsSummary, VoiceRoomRecord } from "../types/admin";

interface AnalyticsViewProps {
  analytics: AnalyticsSummary;
  rooms: VoiceRoomRecord[];
}

export function AnalyticsView({ analytics, rooms }: AnalyticsViewProps) {
  const categoryCounts = rooms.reduce<Record<string, number>>((acc, room) => {
    acc[room.category] = (acc[room.category] ?? 0) + 1;
    return acc;
  }, {});

  const maxCount = Math.max(1, ...Object.values(categoryCounts));

  const cards = [
    {
      label: "Total Users",
      value: analytics.totalUsers,
      sub: `${analytics.activeUsers} active accounts`,
      icon: Users,
      color: "var(--primary)",
    },
    {
      label: "Live Voice Rooms",
      value: analytics.liveRooms,
      sub: `${analytics.totalRooms} total rooms`,
      icon: Radio,
      color: "var(--success)",
    },
    {
      label: "Open Reports",
      value: analytics.openReports,
      sub: `${analytics.resolvedReports} resolved`,
      icon: Flag,
      color: "var(--warning)",
    },
    {
      label: "Banned Users",
      value: analytics.bannedUsers,
      sub: "Enforced by Supabase RLS",
      icon: Ban,
      color: "var(--error)",
    },
  ];

  return (
    <div>
      <div className="stats-grid">
        {cards.map((card) => {
          const Icon = card.icon;
          return (
            <div key={card.label} className="card">
              <div
                style={{
                  display: "flex",
                  justifyContent: "space-between",
                  alignItems: "center",
                  marginBottom: 12,
                }}
              >
                <span style={{ color: "var(--text-muted)", fontSize: 13, fontWeight: 600 }}>
                  {card.label}
                </span>
                <Icon size={18} color={card.color} />
              </div>
              <div style={{ fontSize: 30, fontWeight: 800 }}>{card.value}</div>
              <div style={{ fontSize: 12, color: "var(--text-muted)", marginTop: 4 }}>
                {card.sub}
              </div>
            </div>
          );
        })}
      </div>

      <div className="card">
        <h3 style={{ margin: "0 0 16px", fontSize: 16 }}>Voice Rooms by Category</h3>
        <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
          {Object.entries(categoryCounts).map(([category, count]) => (
            <div key={category}>
              <div
                style={{
                  display: "flex",
                  justifyContent: "space-between",
                  fontSize: 13,
                  marginBottom: 6,
                }}
              >
                <span>{category}</span>
                <span style={{ color: "var(--text-muted)" }}>{count} rooms</span>
              </div>
              <div
                style={{
                  height: 8,
                  borderRadius: 999,
                  background: "var(--surface-elevated)",
                  overflow: "hidden",
                }}
              >
                <div
                  style={{
                    width: `${(count / maxCount) * 100}%`,
                    height: "100%",
                    background: "linear-gradient(90deg, var(--primary), var(--secondary))",
                    borderRadius: 999,
                  }}
                />
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
