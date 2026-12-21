import { useState, type FormEvent } from 'react';
import { Lock, Mail, Mic, ShieldCheck, Sparkles } from 'lucide-react';
import type { AdminRole, AdminSession } from '../../types/admin';

interface AdminLoginScreenProps {
  isSupabaseConfigured: boolean;
  onLoginSuccess: (session: AdminSession) => void;
}

const DEMO_ROLES: AdminRole[] = [
  'Super Admin',
  'Manager',
  'Regional Admin',
  'Finance Admin',
  'Customer Support Admin',
];

export function AdminLoginScreen({
  isSupabaseConfigured,
  onLoginSuccess,
}: AdminLoginScreenProps) {
  const [email, setEmail] = useState('superadmin@myvoice.app');
  const [password, setPassword] = useState('FunMelaAdmin@2026');
  const [selectedRole, setSelectedRole] = useState<AdminRole>('Super Admin');
  const [forgotMode, setForgotMode] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const handleSubmit = (e: FormEvent) => {
    e.preventDefault();
    setError(null);
    setMessage(null);

    if (!email.trim() || !email.includes('@')) {
      setError('Please enter a valid administrator email address.');
      return;
    }

    if (forgotMode) {
      setMessage(
        `Password reset instructions have been queued for ${email.trim()}.`
      );
      return;
    }

    if (password.length < 6) {
      setError('Password must be at least 6 characters.');
      return;
    }

    onLoginSuccess({
      id: 'admin-001',
      email: email.trim(),
      name: selectedRole === 'Super Admin' ? 'Super Admin' : selectedRole,
      role: selectedRole,
      avatarInitials: selectedRole.slice(0, 2).toUpperCase(),
      region: 'Global • Bangladesh',
      isDemo: !isSupabaseConfigured,
    });
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-[#17103D] relative overflow-hidden p-4">
      {/* Ambient electric purple glow */}
      <div className="pointer-events-none absolute -top-32 -left-32 w-96 h-96 rounded-full bg-[#7138F5]/30 blur-3xl" />
      <div className="pointer-events-none absolute -bottom-32 -right-32 w-96 h-96 rounded-full bg-[#2563EB]/25 blur-3xl" />

      <div className="relative w-full max-w-md bg-white rounded-3xl shadow-2xl p-8 border border-white/10">
        <div className="flex items-center justify-center gap-3 mb-6">
          <div className="w-12 h-12 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#2563EB] flex items-center justify-center text-white shadow-lg shadow-[#7138F5]/30">
            <Mic className="w-6 h-6" />
          </div>
          <div>
            <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
              FunMela
            </h1>
            <p className="text-xs font-semibold text-[#7138F5] uppercase tracking-wider">
              Super Admin Control Panel
            </p>
          </div>
        </div>

        {!isSupabaseConfigured && (
          <div className="mb-5 rounded-2xl bg-amber-50 border border-amber-200 px-4 py-3 text-xs text-amber-900 flex items-start gap-2.5">
            <Sparkles className="w-4 h-4 text-amber-600 shrink-0 mt-0.5" />
            <div>
              <span className="font-bold">Demo Mode Active:</span> Supabase
              environment variables are not configured yet. Sign in with any
              role below to explore the full Super Admin dashboard.
            </div>
          </div>
        )}

        {error && (
          <div className="mb-4 rounded-xl bg-red-50 border border-red-200 px-3.5 py-2.5 text-xs font-medium text-red-700">
            {error}
          </div>
        )}

        {message && (
          <div className="mb-4 rounded-xl bg-emerald-50 border border-emerald-200 px-3.5 py-2.5 text-xs font-medium text-emerald-700">
            {message}
          </div>
        )}

        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label className="block text-xs font-bold text-slate-600 mb-1.5">
              Admin Email
            </label>
            <div className="relative">
              <Mail className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                className="w-full pl-10 pr-4 py-2.5 rounded-xl border border-slate-200 bg-slate-50 text-sm font-medium text-slate-800 focus:outline-none focus:ring-2 focus:ring-[#7138F5] focus:bg-white transition"
                placeholder="superadmin@myvoice.app"
              />
            </div>
          </div>

          {!forgotMode && (
            <>
              <div>
                <label className="block text-xs font-bold text-slate-600 mb-1.5">
                  Password
                </label>
                <div className="relative">
                  <Lock className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                  <input
                    type="password"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    className="w-full pl-10 pr-4 py-2.5 rounded-xl border border-slate-200 bg-slate-50 text-sm font-medium text-slate-800 focus:outline-none focus:ring-2 focus:ring-[#7138F5] focus:bg-white transition"
                    placeholder="••••••••••••"
                  />
                </div>
              </div>

              <div>
                <label className="block text-xs font-bold text-slate-600 mb-1.5">
                  Access Role (RBAC Preview)
                </label>
                <div className="relative">
                  <ShieldCheck className="w-4 h-4 text-[#7138F5] absolute left-3.5 top-1/2 -translate-y-1/2" />
                  <select
                    value={selectedRole}
                    onChange={(e) => setSelectedRole(e.target.value as AdminRole)}
                    className="w-full pl-10 pr-4 py-2.5 rounded-xl border border-slate-200 bg-slate-50 text-sm font-semibold text-slate-800 focus:outline-none focus:ring-2 focus:ring-[#7138F5] focus:bg-white transition"
                  >
                    {DEMO_ROLES.map((role) => (
                      <option key={role} value={role}>
                        {role}
                      </option>
                    ))}
                  </select>
                </div>
              </div>
            </>
          )}

          <button
            type="submit"
            className="w-full py-3 rounded-xl bg-gradient-to-r from-[#7138F5] to-[#2563EB] text-white font-bold text-sm shadow-lg shadow-[#7138F5]/30 hover:opacity-95 transition cursor-pointer"
          >
            {forgotMode ? 'Send Password Reset Link' : 'Sign In to Control Panel'}
          </button>
        </form>

        <div className="mt-5 text-center">
          <button
            type="button"
            onClick={() => {
              setForgotMode(!forgotMode);
              setError(null);
              setMessage(null);
            }}
            className="text-xs font-semibold text-[#7138F5] hover:underline cursor-pointer"
          >
            {forgotMode ? '← Back to Admin Login' : 'Forgot password?'}
          </button>
        </div>
      </div>
    </div>
  );
}
