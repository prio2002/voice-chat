import { useState, type FormEvent } from "react";
import { ShieldCheck, Radio, Lock } from "lucide-react";
import { isSupabaseConfigured } from "../lib/supabase";
import { signInAsAdmin } from "../services/adminService";
import type { AdminSession } from "../types/admin";

interface AdminLoginProps {
  onLoginSuccess: (session: AdminSession) => void;
}

export function AdminLogin({ onLoginSuccess }: AdminLoginProps) {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [isLoading, setIsLoading] = useState(false);

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    setError(null);

    if (!email.includes("@")) {
      setError("Please enter a valid administrator email.");
      return;
    }
    if (password.length < 6) {
      setError("Password must be at least 6 characters.");
      return;
    }

    setIsLoading(true);
    try {
      const session = await signInAsAdmin(email, password);
      onLoginSuccess(session);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Authentication failed.");
    } finally {
      setIsLoading(false);
    }
  }

  function handlePreviewLogin() {
    onLoginSuccess({
      id: "preview-admin",
      email: "admin@myvoice.app",
      displayName: "Prio Sarkar (Preview)",
      role: "admin",
      isPreviewMode: true,
    });
  }

  return (
    <div className="login-shell">
      <div className="login-card">
        <div style={{ textAlign: "center", marginBottom: 22 }}>
          <div className="brand-mark">
            <Radio size={26} />
          </div>
          <h1 style={{ margin: "14px 0 6px", fontSize: 24 }}>MyVoice Admin</h1>
          <p style={{ margin: 0, color: "var(--text-muted)", fontSize: 14 }}>
            Authorized administrators & moderators only
          </p>
        </div>

        {!isSupabaseConfigured && (
          <div className="alert-info">
            Supabase <code>.env</code> is not configured yet. Add{" "}
            <code>VITE_SUPABASE_URL</code> &amp; <code>VITE_SUPABASE_ANON_KEY</code>{" "}
            for live auth, or use Preview Mode below.
          </div>
        )}

        {error && <div className="alert-error">{error}</div>}

        <form onSubmit={handleSubmit}>
          <div className="field-group">
            <label htmlFor="admin-email">Admin Email</label>
            <input
              id="admin-email"
              className="input"
              type="email"
              placeholder="admin@myvoice.app"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
            />
          </div>

          <div className="field-group">
            <label htmlFor="admin-password">Password</label>
            <input
              id="admin-password"
              className="input"
              type="password"
              placeholder="Enter password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
            />
          </div>

          <button
            className="btn btn-primary"
            style={{ width: "100%", marginTop: 8 }}
            type="submit"
            disabled={isLoading}
          >
            <Lock size={16} />
            {isLoading ? "Verifying RBAC..." : "Sign In to Admin"}
          </button>
        </form>

        {!isSupabaseConfigured && (
          <button
            type="button"
            className="btn btn-secondary"
            style={{ width: "100%", marginTop: 12 }}
            onClick={handlePreviewLogin}
          >
            <ShieldCheck size={16} />
            Enter Admin Preview
          </button>
        )}
      </div>
    </div>
  );
}
