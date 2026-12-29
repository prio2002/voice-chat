import { useState } from 'react';
import {
  Activity,
  CheckCircle2,
  Code2,
  Database,
  Download,
  Eye,
  EyeOff,
  FileText,
  Home,
  Lock,
  RefreshCw,
  Save,
  Server,
  Settings,
  Shield,
  ShieldCheck,
  Smartphone,
  UploadCloud,
  Users,
  X,
  Zap,
} from 'lucide-react';
import {
  Line,
  LineChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
} from 'recharts';

const SERVER_CHART = [
  { t: '12AM', cpu: 22, mem: 54, net: 48 },
  { t: '4AM', cpu: 19, mem: 52, net: 40 },
  { t: '8AM', cpu: 26, mem: 58, net: 62 },
  { t: '12PM', cpu: 31, mem: 64, net: 74 },
  { t: '4PM', cpu: 28, mem: 62, net: 70 },
  { t: '8PM', cpu: 34, mem: 66, net: 78 },
];

const INITIAL_LOGS = [
  { id: 1, time: 'Dec 30, 2026 08:24 AM', text: 'Backup completed successfully.', dot: 'bg-emerald-500' },
  { id: 2, time: 'Dec 30, 2026 07:15 AM', text: 'New admin login from 192.168.1.1', dot: 'bg-amber-500' },
  { id: 3, time: 'Dec 30, 2026 05:32 AM', text: 'Payment gateway status updated.', dot: 'bg-blue-500' },
  { id: 4, time: 'Dec 30, 2026 03:20 AM', text: 'System maintenance completed.', dot: 'bg-purple-500' },
];

export function SystemControlModule() {
  const [activePill, setActivePill] = useState('General');
  const [toast, setToast] = useState<string | null>(null);
  const [logs, setLogs] = useState(INITIAL_LOGS);

  // General Settings
  const [general, setGeneral] = useState({
    appName: 'Fun Star',
    tagline: 'Grow Bigger Together',
    language: 'English (EN)',
    timezone: 'Asia/Dhaka (GMT+6)',
    currency: 'BDT (৳)',
    maintenanceMode: false,
    allowRegistration: true,
    dailyUserLimit: 'Unlimited',
  });

  // App Config
  const [appVersion, setAppVersion] = useState('v2.0.0');
  const [forceUpdate, setForceUpdate] = useState(true);

  // API Settings (never store real secrets in frontend)
  const [showApiMask, setShowApiMask] = useState(false);
  const [apiConfig, setApiConfig] = useState({
    baseUrl: 'https://api.funmela.com',
    wsUrl: 'wss://socket.funmela.com',
    paymentApi: 'Sandbox / Backend Verify',
  });

  // Security Settings
  const [security, setSecurity] = useState({
    twoFaRequired: true,
    newDeviceAlert: true,
    bruteForce: true,
    suspiciousAlert: true,
    loginAttemptLimit: 5,
  });

  // Admin Permissions
  const [permissions, setPermissions] = useState({
    userMgmt: true,
    roomMgmt: true,
    financeMgmt: true,
    reportsAccess: true,
    systemSettings: true,
    fullAccess: true,
  });

  // Backup state
  const [lastBackup, setLastBackup] = useState('Dec 30, 2026, 08:24 AM');

  const recordAction = (message: string, dot = 'bg-emerald-500') => {
    setToast(message);
    setLogs((prev) => [
      { id: Date.now(), time: 'Just now', text: message, dot },
      ...prev.slice(0, 5),
    ]);
    setTimeout(() => setToast(null), 4000);
  };

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#6D28D9] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <Settings className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                System Settings &amp; Security
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Manage system configuration, security and maintain your platform.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">System Settings &amp; Security</span>
        </div>
      </div>

      {/* Top Quick-Jump Pill Tabs */}
      <div className="flex items-center gap-1.5 flex-wrap">
        {['General', 'Security', 'App Config', 'API', 'Database', 'Server', 'Permissions', 'Backup', 'Maintenance', 'Logs'].map((pill) => (
          <button
            key={pill}
            onClick={() => setActivePill(pill)}
            className={`px-3 py-1.5 rounded-xl text-xs font-bold transition cursor-pointer ${
              activePill === pill
                ? 'bg-[#7138F5] text-white shadow-xs'
                : 'bg-white border border-slate-200/80 text-slate-600 hover:bg-slate-50'
            }`}
          >
            {pill}
          </button>
        ))}
      </div>

      {/* Audit Toast */}
      {toast && (
        <div className="flex items-center justify-between px-4 py-2.5 rounded-xl bg-purple-50 border border-purple-200 text-xs font-semibold text-[#7138F5]">
          <span>✓ {toast}</span>
          <button onClick={() => setToast(null)} className="text-purple-400 hover:text-purple-700 cursor-pointer">
            <X className="w-4 h-4" />
          </button>
        </div>
      )}

      {/* 4 Vibrant Gradient KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#06B6D4] to-[#2563EB] shadow-md shadow-blue-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-cyan-100">System Uptime</span>
            <Activity className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">99.98%</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +0.01%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Security Status</span>
            <ShieldCheck className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">Secure</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            All good
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#7C3AED] to-[#5B21B6] shadow-md shadow-purple-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-purple-100">Server Load</span>
            <Server className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">24.8%</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↓ -2.1%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">Active Admins</span>
            <Users className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">12</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +1 Online
          </div>
        </div>
      </div>

      {/* Row 1: General Settings + App Configuration + API Settings */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* General Settings (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Settings className="w-4 h-4 text-[#7138F5]" />
            General Settings
          </h2>
          <div className="space-y-2.5 text-xs">
            <div className="flex items-center justify-between gap-2">
              <span className="font-semibold text-slate-600">App Name</span>
              <input value={general.appName} onChange={(e) => setGeneral((g) => ({ ...g, appName: e.target.value }))} className="w-44 px-2.5 py-1.5 rounded-lg border border-slate-200 font-bold text-[#17103D]" />
            </div>
            <div className="flex items-center justify-between gap-2">
              <span className="font-semibold text-slate-600">Tagline</span>
              <input value={general.tagline} onChange={(e) => setGeneral((g) => ({ ...g, tagline: e.target.value }))} className="w-44 px-2.5 py-1.5 rounded-lg border border-slate-200 text-slate-700" />
            </div>
            <div className="flex items-center justify-between gap-2">
              <span className="font-semibold text-slate-600">Default Language</span>
              <select value={general.language} onChange={(e) => setGeneral((g) => ({ ...g, language: e.target.value }))} className="w-44 px-2.5 py-1.5 rounded-lg border border-slate-200 bg-white font-semibold">
                <option>English (EN)</option>
                <option>বাংলা (BN)</option>
                <option>हिन्दी (HI)</option>
                <option>العربية (AR)</option>
              </select>
            </div>
            <div className="flex items-center justify-between gap-2">
              <span className="font-semibold text-slate-600">Timezone</span>
              <select value={general.timezone} onChange={(e) => setGeneral((g) => ({ ...g, timezone: e.target.value }))} className="w-44 px-2.5 py-1.5 rounded-lg border border-slate-200 bg-white font-semibold">
                <option>Asia/Dhaka (GMT+6)</option>
                <option>Asia/Kolkata (GMT+5:30)</option>
                <option>Asia/Riyadh (GMT+3)</option>
              </select>
            </div>
            <div className="flex items-center justify-between gap-2">
              <span className="font-semibold text-slate-600">Maintenance Mode</span>
              <button
                type="button"
                onClick={() => {
                  setGeneral((g) => ({ ...g, maintenanceMode: !g.maintenanceMode }));
                  recordAction(`Maintenance Mode ${!general.maintenanceMode ? 'Enabled' : 'Disabled'}.`, 'bg-amber-500');
                }}
                className={`w-10 h-5 rounded-full p-0.5 transition cursor-pointer ${general.maintenanceMode ? 'bg-amber-500' : 'bg-slate-300'}`}
              >
                <div className={`w-4 h-4 rounded-full bg-white shadow transition-transform ${general.maintenanceMode ? 'translate-x-5' : 'translate-x-0'}`} />
              </button>
            </div>
            <div className="flex items-center justify-between gap-2">
              <span className="font-semibold text-slate-600">Allow Registration</span>
              <button
                type="button"
                onClick={() => setGeneral((g) => ({ ...g, allowRegistration: !g.allowRegistration }))}
                className={`w-10 h-5 rounded-full p-0.5 transition cursor-pointer ${general.allowRegistration ? 'bg-emerald-500' : 'bg-slate-300'}`}
              >
                <div className={`w-4 h-4 rounded-full bg-white shadow transition-transform ${general.allowRegistration ? 'translate-x-5' : 'translate-x-0'}`} />
              </button>
            </div>
          </div>
          <button
            onClick={() => recordAction('Saved General System Settings.')}
            className="w-full py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] flex items-center justify-center gap-1.5 cursor-pointer"
          >
            <Save className="w-3.5 h-3.5" /> Save Settings
          </button>
        </div>

        {/* App Configuration (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Smartphone className="w-4 h-4 text-[#7138F5]" />
            App Configuration
          </h2>
          <div className="grid grid-cols-2 gap-3 items-center">
            {/* Mini Phone Splash Preview */}
            <div className="rounded-[22px] border-4 border-slate-800 bg-gradient-to-b from-[#2E1065] via-[#5B21B6] to-[#7C3AED] p-4 text-white h-52 flex flex-col items-center justify-center text-center shadow-md">
              <div className="w-12 h-12 rounded-2xl bg-white/20 flex items-center justify-center mb-2 text-2xl">
                🎙️
              </div>
              <div className="text-sm font-black">Fun Star</div>
              <div className="text-[10px] text-purple-200 mt-0.5">Connect. Chat. Play.</div>
            </div>

            <div className="space-y-3 text-xs">
              <div className="flex items-center justify-between">
                <div>
                  <div className="text-[10px] text-slate-400 font-semibold">App Version</div>
                  <div className="text-lg font-black text-[#17103D]">{appVersion}</div>
                </div>
                <button
                  onClick={() => {
                    const next = appVersion === 'v2.0.0' ? 'v2.0.1' : 'v2.0.0';
                    setAppVersion(next);
                    recordAction(`Updated minimum app version to ${next}.`);
                  }}
                  className="px-2.5 py-1.5 rounded-xl bg-[#7138F5] text-white text-[11px] font-bold cursor-pointer"
                >
                  + Update
                </button>
              </div>
              <div className="space-y-1.5">
                <label className="flex items-center gap-1.5 font-semibold text-slate-700 cursor-pointer">
                  <input type="checkbox" checked={forceUpdate} onChange={(e) => setForceUpdate(e.target.checked)} className="accent-emerald-500" />
                  Force Update
                </label>
                <div className="flex items-center gap-1.5 font-semibold text-slate-700">
                  <CheckCircle2 className="w-3.5 h-3.5 text-emerald-500" /> Update Message
                </div>
                <div className="flex items-center gap-1.5 font-semibold text-slate-700">
                  <CheckCircle2 className="w-3.5 h-3.5 text-emerald-500" /> Changelog Ready
                </div>
              </div>
              <a
                href="https://github.com/prio2002/voice-chat/raw/gh-pages/Fun Star-v0.9.1-arm64.apk"
                target="_blank"
                rel="noreferrer"
                className="w-full py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] flex items-center justify-center gap-1.5"
              >
                <Download className="w-3.5 h-3.5" /> Download APK
              </a>
            </div>
          </div>
        </div>

        {/* API Settings (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Code2 className="w-4 h-4 text-[#7138F5]" />
            API Settings
          </h2>
          <div className="space-y-2.5 text-xs">
            <div>
              <label className="block text-[10px] font-bold text-slate-400 mb-0.5">API Base URL</label>
              <input value={apiConfig.baseUrl} onChange={(e) => setApiConfig((a) => ({ ...a, baseUrl: e.target.value }))} className="w-full px-2.5 py-1.5 rounded-lg border border-slate-200 font-mono text-[11px]" />
            </div>
            <div>
              <label className="block text-[10px] font-bold text-slate-400 mb-0.5">Server API Key (Env Managed)</label>
              <div className="relative">
                <input readOnly type={showApiMask ? 'text' : 'password'} value="SUPABASE_EDGE_ENV_MANAGED" className="w-full px-2.5 py-1.5 pr-8 rounded-lg border border-slate-200 bg-slate-50 font-mono text-[11px]" />
                <button type="button" onClick={() => setShowApiMask((s) => !s)} className="absolute right-2 top-1/2 -translate-y-1/2 text-slate-400 cursor-pointer">
                  {showApiMask ? <EyeOff className="w-3.5 h-3.5" /> : <Eye className="w-3.5 h-3.5" />}
                </button>
              </div>
            </div>
            <div>
              <label className="block text-[10px] font-bold text-slate-400 mb-0.5">WebSocket URL</label>
              <input value={apiConfig.wsUrl} onChange={(e) => setApiConfig((a) => ({ ...a, wsUrl: e.target.value }))} className="w-full px-2.5 py-1.5 rounded-lg border border-slate-200 font-mono text-[11px]" />
            </div>
            <div className="flex items-center justify-between pt-1">
              <span className="font-semibold text-slate-600">Payment API</span>
              <span className="px-2.5 py-0.5 rounded-full bg-emerald-50 text-emerald-700 text-[10px] font-bold">
                ● {apiConfig.paymentApi}
              </span>
            </div>
          </div>
          <button
            onClick={() => recordAction('API & Edge Functions health check passed (42ms).', 'bg-blue-500')}
            className="w-full py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] flex items-center justify-center gap-1.5 cursor-pointer"
          >
            <Zap className="w-3.5 h-3.5" /> Test API
          </button>
        </div>
      </div>

      {/* Row 2: Server Monitoring + Security Settings + Admin Permissions + Database & Backup */}
      <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-12 gap-5">
        {/* Server Monitoring (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D]">Server Monitoring</h2>
          <div className="grid grid-cols-4 gap-1.5 text-center">
            {[
              { label: 'CPU', val: '28%', border: 'border-sky-400' },
              { label: 'RAM', val: '62%', border: 'border-emerald-400' },
              { label: 'Disk', val: '47%', border: 'border-amber-400' },
              { label: 'Net', val: '72%', border: 'border-purple-400' },
            ].map((m) => (
              <div key={m.label} className={`w-12 h-12 mx-auto rounded-full border-4 ${m.border} flex flex-col items-center justify-center`}>
                <span className="text-[10px] font-black text-[#17103D]">{m.val}</span>
                <span className="text-[8px] text-slate-400 font-bold">{m.label}</span>
              </div>
            ))}
          </div>
          <div className="h-24 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={SERVER_CHART}>
                <XAxis dataKey="t" tick={{ fontSize: 9, fill: '#94A3B8' }} axisLine={false} tickLine={false} />
                <Tooltip contentStyle={{ borderRadius: 8, fontSize: 10 }} />
                <Line type="monotone" dataKey="cpu" stroke="#0EA5E9" strokeWidth={2} dot={false} />
                <Line type="monotone" dataKey="mem" stroke="#10B981" strokeWidth={2} dot={false} />
                <Line type="monotone" dataKey="net" stroke="#7138F5" strokeWidth={2} dot={false} />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Security Settings (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-2.5">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-1.5">
            <Shield className="w-4 h-4 text-[#7138F5]" />
            Security Settings
          </h2>
          {(
            [
              { key: 'twoFaRequired', label: '2FA Required for Admin' },
              { key: 'newDeviceAlert', label: 'Login from New Device' },
              { key: 'bruteForce', label: 'Brute Force Protection' },
              { key: 'suspiciousAlert', label: 'Suspicious Activity Alert' },
            ] as const
          ).map((item) => {
            const on = security[item.key];
            return (
              <div key={item.key} className="flex items-center justify-between text-xs">
                <span className="font-semibold text-slate-700">{item.label}</span>
                <button
                  type="button"
                  onClick={() => {
                    setSecurity((s) => ({ ...s, [item.key]: !s[item.key] }));
                    recordAction(`Updated security rule: ${item.label}.`);
                  }}
                  className={`w-9 h-5 rounded-full p-0.5 transition cursor-pointer ${on ? 'bg-emerald-500' : 'bg-slate-300'}`}
                >
                  <div className={`w-4 h-4 rounded-full bg-white shadow transition-transform ${on ? 'translate-x-4' : 'translate-x-0'}`} />
                </button>
              </div>
            );
          })}
          <div className="flex items-center justify-between text-xs pt-1">
            <span className="font-semibold text-slate-700">Login Attempt Limit</span>
            <input
              type="number"
              min={3}
              max={10}
              value={security.loginAttemptLimit}
              onChange={(e) => setSecurity((s) => ({ ...s, loginAttemptLimit: Number(e.target.value) }))}
              className="w-14 px-2 py-1 rounded-lg border border-slate-200 text-center font-bold"
            />
          </div>
        </div>

        {/* Admin Permissions (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between space-y-2.5">
          <div className="space-y-2">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-1.5">
              <Users className="w-4 h-4 text-[#7138F5]" />
              Admin Permissions
            </h2>
            {(
              [
                { key: 'userMgmt', label: 'User Management' },
                { key: 'roomMgmt', label: 'Room Management' },
                { key: 'financeMgmt', label: 'Finance Management' },
                { key: 'reportsAccess', label: 'Reports Access' },
                { key: 'systemSettings', label: 'System Settings' },
                { key: 'fullAccess', label: 'Full Access (Super Admin)' },
              ] as const
            ).map((p) => (
              <label key={p.key} className="flex items-center gap-2 text-xs font-semibold text-slate-700 cursor-pointer">
                <input
                  type="checkbox"
                  checked={permissions[p.key]}
                  onChange={(e) => setPermissions((prev) => ({ ...prev, [p.key]: e.target.checked }))}
                  className="accent-[#7138F5]"
                />
                {p.label}
              </label>
            ))}
          </div>
          <button
            onClick={() => recordAction('Saved RBAC Admin Permissions & RLS policies.')}
            className="w-full py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] flex items-center justify-center gap-1.5 cursor-pointer"
          >
            <Lock className="w-3.5 h-3.5" /> Save Permissions
          </button>
        </div>

        {/* Database & Backup (3 cols) */}
        <div className="xl:col-span-3 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between space-y-3">
          <div className="space-y-2.5">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-1.5">
              <Database className="w-4 h-4 text-[#7138F5]" />
              Database &amp; Backup
            </h2>
            <div className="flex items-center justify-between text-xs">
              <span className="text-slate-500 font-semibold">Database Status</span>
              <span className="px-2 py-0.5 rounded-full bg-emerald-50 text-emerald-700 font-bold">● Connected</span>
            </div>
            <div className="flex items-center justify-between text-xs">
              <span className="text-slate-500 font-semibold">Last Backup</span>
              <span className="font-bold text-[#17103D] text-[11px]">{lastBackup}</span>
            </div>
            <div className="w-full h-2.5 rounded-full bg-slate-100 overflow-hidden">
              <div className="h-full w-full bg-gradient-to-r from-emerald-400 to-emerald-600 rounded-full" />
            </div>
          </div>
          <div className="grid grid-cols-2 gap-2">
            <button
              onClick={() => {
                setLastBackup('Just now');
                recordAction('Database snapshot backup completed successfully.');
              }}
              className="py-2 rounded-xl bg-blue-600 text-white text-xs font-bold hover:bg-blue-700 flex items-center justify-center gap-1 cursor-pointer"
            >
              <UploadCloud className="w-3.5 h-3.5" /> Backup Now
            </button>
            <button
              onClick={() => recordAction('Verified restore point integrity (100% healthy).', 'bg-purple-500')}
              className="py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] flex items-center justify-center gap-1 cursor-pointer"
            >
              <RefreshCw className="w-3.5 h-3.5" /> Restore
            </button>
          </div>
        </div>
      </div>

      {/* Row 3: Recent System Logs + Security First Banner */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        <div className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <FileText className="w-4 h-4 text-[#7138F5]" />
            Recent System Logs
          </h2>
          <div className="space-y-2 text-xs">
            {logs.map((l) => (
              <div key={l.id} className="flex items-center gap-2.5 p-2 rounded-xl bg-slate-50/70">
                <span className={`w-2 h-2 rounded-full shrink-0 ${l.dot}`} />
                <span className="text-[11px] font-semibold text-slate-400 shrink-0">{l.time}</span>
                <span className="font-semibold text-slate-700 truncate">{l.text}</span>
              </div>
            ))}
          </div>
        </div>

        <div className="xl:col-span-7 rounded-2xl p-6 text-white bg-gradient-to-r from-[#5B21B6] via-[#4C1D95] to-[#2563EB] shadow-lg flex flex-col sm:flex-row items-center justify-between gap-4">
          <div className="flex items-center gap-4">
            <div className="w-14 h-14 rounded-2xl bg-white/15 border border-white/25 flex items-center justify-center shrink-0">
              <ShieldCheck className="w-8 h-8 text-emerald-300" />
            </div>
            <div>
              <div className="text-lg font-black">Fun Star Security First</div>
              <p className="text-xs text-purple-100 mt-0.5">Your data is always safe with us.</p>
              <div className="flex items-center gap-3 flex-wrap mt-2 text-[11px] font-bold text-emerald-300">
                <span>✓ Advanced Security</span>
                <span>✓ Encrypted Data</span>
                <span>✓ 24/7 Monitoring</span>
              </div>
            </div>
          </div>
          <button
            onClick={() => recordAction('Security Center audit: RLS, 2FA & Webhook signatures verified.')}
            className="px-5 py-2.5 rounded-xl bg-white text-[#17103D] text-xs font-extrabold hover:bg-purple-50 shrink-0 cursor-pointer"
          >
            Security Center →
          </button>
        </div>
      </div>
    </div>
  );
}
