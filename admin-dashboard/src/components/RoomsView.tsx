import { useState } from "react";
import { PowerOff, Trash2 } from "lucide-react";
import {
  canModerateRooms,
  type AdminSession,
  type VoiceRoomRecord,
} from "../types/admin";

interface RoomsViewProps {
  session: AdminSession;
  rooms: VoiceRoomRecord[];
  onCloseRoom: (roomId: string) => Promise<void>;
  onDeleteRoom: (roomId: string) => Promise<void>;
}

export function RoomsView({
  session,
  rooms,
  onCloseRoom,
  onDeleteRoom,
}: RoomsViewProps) {
  const [busyId, setBusyId] = useState<string | null>(null);
  const canModerate = canModerateRooms(session.role);

  async function runAction(id: string, fn: () => Promise<void>) {
    setBusyId(id);
    try {
      await fn();
    } finally {
      setBusyId(null);
    }
  }

  return (
    <div className="card">
      <div style={{ marginBottom: 16 }}>
        <h2 style={{ margin: 0, fontSize: 18 }}>Voice Room Management</h2>
        <p style={{ margin: "4px 0 0", fontSize: 13, color: "var(--text-muted)" }}>
          Monitor live rooms, force-end active sessions, or remove policy-violating rooms.
        </p>
      </div>

      <div className="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Room</th>
              <th>Host</th>
              <th>Category</th>
              <th>Status</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            {rooms.map((room) => (
              <tr key={room.id}>
                <td>
                  <div style={{ fontWeight: 700 }}>{room.title}</div>
                  <div style={{ fontSize: 12, color: "var(--text-muted)" }}>
                    Channel: {room.agoraChannelName}
                  </div>
                </td>
                <td>{room.hostName}</td>
                <td>
                  <span className="badge badge-primary">{room.category}</span>
                </td>
                <td>
                  <span
                    className={`badge ${
                      room.isLive ? "badge-success" : "badge-muted"
                    }`}
                  >
                    {room.isLive ? "Live" : "Ended"}
                  </span>
                </td>
                <td>
                  {canModerate && (
                    <div style={{ display: "flex", gap: 8 }}>
                      {room.isLive && (
                        <button
                          type="button"
                          className="btn btn-sm btn-secondary"
                          disabled={busyId === room.id}
                          onClick={() =>
                            runAction(room.id, () => onCloseRoom(room.id))
                          }
                        >
                          <PowerOff size={13} /> End Room
                        </button>
                      )}
                      <button
                        type="button"
                        className="btn btn-sm btn-danger"
                        disabled={busyId === room.id}
                        onClick={() =>
                          runAction(room.id, () => onDeleteRoom(room.id))
                        }
                      >
                        <Trash2 size={13} /> Delete
                      </button>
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
