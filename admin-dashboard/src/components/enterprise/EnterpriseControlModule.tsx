import { useState } from 'react';
import {
  Activity,
  AlertTriangle,
  Ban,
  Bell,
  Check,
  CheckCircle2,
  Cloud,
  Code2,
  Crown,
  Database,
  FileText,
  Gem,
  Globe,
  Home,
  Lock,
  Mic,
  Palette,
  RotateCcw,
  Search,
  Server,
  Settings,
  ShieldCheck,
  ShoppingCart,
  Sliders,
  Sparkles,
  Trophy,
  UserPlus,
  Users,
  Video,
  Wrench,
  X,
} from 'lucide-react';

const GLOBAL_REGIONS = [
  { name: 'Asia', share: '48.5%', color: '#2563EB' },
  { name: 'Europe', share: '24.3%', color: '#22C55E' },
  { name: 'North America', share: '18.7%', color: '#F59E0B' },
  { name: 'Others', share: '8.5%', color: '#8B5CF6' },
];

const INITIAL_AUDIT_LOGS = [
  { id: 1, time: 'Dec 30, 2026 10:45', admin: 'admin', action: 'System Updated', module: 'Global', ip: '103.21.45.67' },
  { id: 2, time: 'Dec 30, 2026 10:42', admin: 'admin', action: 'User Blocked', module: 'Safety', ip: '103.21.45.67' },
  { id: 3, time: 'Dec 30, 2026 10:40', admin: 'manager', action: 'Payment Approved', module: 'Finance', ip: '103.21.45.68' },
  { id: 4, time: 'Dec 30, 2026 10:38', admin: 'admin', action: 'Config Changed', module: 'System', ip: '103.21.45.69' },
  { id: 5, time: 'Dec 30, 2026 10:35', admin: 'support', action: 'User Resolved', module: 'Support', ip: '103.21.45.70' },
];

const DEFAULT_CONTROLS = {
  maintenanceMode: false,
  newUserRegistration: true,
  diamondPurchase: true,
  liveStreaming: true,
  voiceRoomCreation: true,
  inAppPurchases: true,
};

export function EnterpriseControlModule() {
  const [controls, setControls] = useState(DEFAULT_CONTROLS);
  const [auditLogs, setAuditLogs] = useState(INITIAL_AUDIT_LOGS);
  const [activeConfigModal, setActiveConfigModal] = useState<string | null>(null);
  const [toast, setToast] = useState<string | null>(null);

  const recordLog = (action: string, module = 'Global') => {
    setToast(`${action} (${module})`);
    setAuditLogs((prev) => [
      { id: Date.now(), time: 'Just now', admin: 'super_admin', action, module, ip: '103.21.45.67' },
      ...prev.slice(0, 5),
    ]);
    setTimeout(() => setToast(null), 4000);
  };

  return (
    <div className="space-y-5">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#4F46E5] text-white flex items-center justify-center shadow-md shadow-purple-500/20">
            <Crown className="w-5 h-5 text-amber-300" />
          </div>
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h1 className="text-2xl font-extrabold text-[#17103D] tracking-tight">
                Enterprise Control
              </h1>
              <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                Demo Mode
              </span>
            </div>
            <p className="text-xs text-slate-500">
              Global control, advanced management and enterprise-level settings for Fun Star platform.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5 text-xs font-medium text-slate-400">
          <Home className="w-3.5 h-3.5" />
          <span>/</span>
          <span className="text-[#17103D] font-bold">Enterprise Control</span>
        </div>
      </div>

      {/* Audit Toast */}
      {toast && (
        <div className="flex items-center justify-between px-4 py-2.5 rounded-xl bg-purple-50 border border-purple-200 text-xs font-semibold text-[#7138F5]">
          <span>✓ {toast}</span>
          <button onClick={() => setToast(null)} className="text-purple-400 cursor-pointer"><X className="w-4 h-4" /></button>
        </div>
      )}

      {/* 5 Vibrant Gradient KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#06B6D4] to-[#2563EB] shadow-md shadow-blue-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-cyan-100">Global Users</span>
            <Globe className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">12,480,550</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +12.5%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#22C55E] to-[#10B981] shadow-md shadow-emerald-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-emerald-100">Total Rooms</span>
            <Users className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">245,320</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +8.3%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#8B5CF6] to-[#6D28D9] shadow-md shadow-purple-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-purple-100">Total Revenue</span>
            <Gem className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">$482,750</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +16.8%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#F59E0B] to-[#EA580C] shadow-md shadow-orange-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-amber-100">System Uptime</span>
            <Activity className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">99.98%</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ +0.01%
          </div>
        </div>

        <div className="rounded-2xl p-4 text-white bg-gradient-to-br from-[#0EA5E9] to-[#06B6D4] shadow-md shadow-cyan-500/20">
          <div className="flex items-center justify-between mb-1.5">
            <span className="text-xs font-semibold text-cyan-100">Active Servers</span>
            <Server className="w-4 h-4 text-white/90" />
          </div>
          <div className="text-2xl font-extrabold">24/24</div>
          <div className="mt-1 inline-flex items-center gap-1 text-[11px] font-bold bg-white/20 px-2 py-0.5 rounded-full">
            ↑ 100%
          </div>
        </div>
      </div>

      {/* Row 1: Global Dashboard (4 cols) + System Controls (4 cols) + Security Center (4 cols) */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Global Dashboard (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D]">Global Dashboard</h2>
            <span className="text-xs font-bold text-[#7138F5]">Last 30 Days</span>
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-12 gap-3 items-center">
            <div className="sm:col-span-7 rounded-2xl bg-indigo-50/70 border border-indigo-100 p-3 flex items-center justify-center">
              <svg viewBox="0 0 240 130" className="w-full h-32">
                <path d="M18,28 Q42,16 70,26 L78,48 Q58,62 34,58 Z" fill="#6366F1" opacity="0.85" />
                <path d="M52,68 Q70,72 78,94 L64,120 Q48,110 46,84 Z" fill="#8B5CF6" opacity="0.85" />
                <path d="M104,24 Q128,18 142,34 L132,54 Q112,52 102,40 Z" fill="#4F46E5" opacity="0.85" />
                <path d="M106,58 Q132,54 146,74 L134,114 Q114,108 104,80 Z" fill="#7C3AED" opacity="0.85" />
                <path d="M144,22 Q192,16 222,44 L206,78 Q168,80 148,56 Z" fill="#3B82F6" opacity="0.9" />
                <circle cx="182" cy="54" r="5" fill="#F43F5E" />
                <circle cx="122" cy="36" r="4" fill="#F43F5E" />
                <circle cx="52" cy="40" r="4" fill="#F43F5E" />
              </svg>
            </div>
            <div className="sm:col-span-5 space-y-2.5 text-xs">
              {GLOBAL_REGIONS.map((r) => (
                <div key={r.name} className="flex items-center justify-between">
                  <span className="flex items-center gap-1.5 font-semibold text-slate-600">
                    <span className="w-2.5 h-2.5 rounded-full" style={{ backgroundColor: r.color }} />
                    {r.name}
                  </span>
                  <span className="font-extrabold text-[#17103D]">{r.share}</span>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* System Controls (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between space-y-3">
          <div className="space-y-2.5">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <Settings className="w-4 h-4 text-[#7138F5]" />
              System Controls
            </h2>
            {(
              [
                { key: 'maintenanceMode', label: 'Platform Maintenance Mode', icon: Wrench },
                { key: 'newUserRegistration', label: 'New User Registration', icon: UserPlus },
                { key: 'diamondPurchase', label: 'Diamond Purchase', icon: Gem },
                { key: 'liveStreaming', label: 'Live Streaming', icon: Video },
                { key: 'voiceRoomCreation', label: 'Voice Room Creation', icon: Mic },
                { key: 'inAppPurchases', label: 'In-App Purchases', icon: ShoppingCart },
              ] as const
            ).map((item) => {
              const Icon = item.icon;
              const on = controls[item.key];
              return (
                <div key={item.key} className="flex items-center justify-between text-xs">
                  <span className="flex items-center gap-2 font-semibold text-slate-700">
                    <Icon className="w-3.5 h-3.5 text-[#7138F5]" />
                    {item.label}
                  </span>
                  <button
                    type="button"
                    onClick={() => setControls((c) => ({ ...c, [item.key]: !c[item.key] }))}
                    className={`w-9 h-5 rounded-full p-0.5 transition cursor-pointer ${
                      on ? (item.key === 'maintenanceMode' ? 'bg-amber-500' : 'bg-emerald-500') : 'bg-slate-300'
                    }`}
                  >
                    <div className={`w-4 h-4 rounded-full bg-white shadow transition-transform ${on ? 'translate-x-4' : 'translate-x-0'}`} />
                  </button>
                </div>
              );
            })}
          </div>
          <div className="grid grid-cols-2 gap-2 pt-2">
            <button
              onClick={() => recordLog('Applied System-wide Module Controls', 'System')}
              className="py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold hover:bg-[#5E28DC] flex items-center justify-center gap-1 cursor-pointer"
            >
              <Check className="w-3.5 h-3.5" /> Apply Changes
            </button>
            <button
              onClick={() => {
                setControls(DEFAULT_CONTROLS);
                recordLog('Reset System Controls to defaults', 'System');
              }}
              className="py-2 rounded-xl border border-slate-200 text-slate-600 text-xs font-bold hover:bg-slate-50 flex items-center justify-center gap-1 cursor-pointer"
            >
              <RotateCcw className="w-3.5 h-3.5" /> Reset
            </button>
          </div>
        </div>

        {/* Security Center (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
              <ShieldCheck className="w-4 h-4 text-[#7138F5]" />
              Security Center
            </h2>
            <span className="text-xs font-bold text-emerald-600">All Systems Secure</span>
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-12 gap-3 items-center">
            <div className="sm:col-span-5 rounded-2xl bg-emerald-50/80 border border-emerald-200/70 p-4 text-center">
              <div className="w-12 h-12 mx-auto rounded-2xl bg-emerald-500 text-white flex items-center justify-center mb-2 shadow-md">
                <ShieldCheck className="w-7 h-7" />
              </div>
              <div className="text-[11px] font-bold text-slate-500">Security Status</div>
              <div className="text-base font-black text-emerald-600">Excellent</div>
              <div className="text-[10px] text-slate-400 mt-0.5">All systems are secure</div>
            </div>
            <div className="sm:col-span-7 space-y-2 text-xs">
              <div className="flex items-center justify-between p-2 rounded-xl bg-slate-50">
                <span className="flex items-center gap-1.5 font-semibold text-slate-600"><Ban className="w-3.5 h-3.5 text-rose-500" /> Threats Blocked</span>
                <span className="font-extrabold text-[#17103D]">24,850</span>
              </div>
              <div className="flex items-center justify-between p-2 rounded-xl bg-slate-50">
                <span className="flex items-center gap-1.5 font-semibold text-slate-600"><AlertTriangle className="w-3.5 h-3.5 text-amber-500" /> Suspicious</span>
                <span className="font-extrabold text-[#17103D]">1,240</span>
              </div>
              <div className="flex items-center justify-between p-2 rounded-xl bg-slate-50">
                <span className="flex items-center gap-1.5 font-semibold text-slate-600"><Bell className="w-3.5 h-3.5 text-blue-500" /> Security Alerts</span>
                <span className="font-extrabold text-[#17103D]">12</span>
              </div>
              <div className="flex items-center justify-between p-2 rounded-xl bg-slate-50">
                <span className="flex items-center gap-1.5 font-semibold text-slate-600"><Lock className="w-3.5 h-3.5 text-emerald-600" /> 2FA Enabled</span>
                <span className="font-extrabold text-emerald-600">98.7%</span>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Row 2: Global Configuration + Approval Workflows + Enterprise Audit Logs */}
      <div className="grid grid-cols-1 xl:grid-cols-12 gap-5">
        {/* Global Configuration (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <Sliders className="w-4 h-4 text-[#7138F5]" />
            Global Configuration
          </h2>
          <div className="grid grid-cols-4 gap-2">
            {[
              { label: 'Platform Settings', icon: Globe, bg: 'bg-blue-50 text-blue-700' },
              { label: 'Feature Flags', icon: Sparkles, bg: 'bg-emerald-50 text-emerald-700' },
              { label: 'API Config', icon: Code2, bg: 'bg-purple-50 text-[#7138F5]' },
              { label: 'Notifications', icon: Bell, bg: 'bg-amber-50 text-amber-700' },
              { label: 'UI/UX Theme', icon: Palette, bg: 'bg-pink-50 text-pink-700' },
              { label: 'Database', icon: Database, bg: 'bg-sky-50 text-sky-700' },
              { label: 'Cloud Storage', icon: Cloud, bg: 'bg-indigo-50 text-indigo-700' },
              { label: 'Advanced', icon: Settings, bg: 'bg-slate-100 text-slate-700' },
            ].map((item) => {
              const Icon = item.icon;
              return (
                <button
                  key={item.label}
                  onClick={() => setActiveConfigModal(item.label)}
                  className={`p-2.5 rounded-xl ${item.bg} hover:opacity-90 flex flex-col items-center gap-1 text-[10px] font-bold text-center cursor-pointer`}
                >
                  <Icon className="w-4 h-4" />
                  <span className="leading-tight">{item.label}</span>
                </button>
              );
            })}
          </div>
        </div>

        {/* Approval Workflows (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between space-y-4">
          <h2 className="text-base font-extrabold text-[#17103D]">Approval Workflows</h2>
          <div className="grid grid-cols-4 gap-2 text-center">
            {[
              { label: 'Submit Request', icon: FileText, color: 'bg-blue-600' },
              { label: 'Review by Admin', icon: Search, color: 'bg-[#7138F5]' },
              { label: 'Approve / Reject', icon: CheckCircle2, color: 'bg-emerald-500' },
              { label: 'Notify User', icon: Bell, color: 'bg-indigo-600' },
            ].map((step) => {
              const Icon = step.icon;
              return (
                <div key={step.label} className="flex flex-col items-center gap-1.5">
                  <div className={`w-10 h-10 rounded-full ${step.color} text-white flex items-center justify-center shadow-sm`}>
                    <Icon className="w-4 h-4" />
                  </div>
                  <span className="text-[10px] font-bold text-slate-600 leading-tight">{step.label}</span>
                </div>
              );
            })}
          </div>
          <div className="space-y-1">
            <div className="flex justify-between text-xs font-bold">
              <span className="text-slate-600">Workflow Automation</span>
              <span className="text-emerald-600">87%</span>
            </div>
            <div className="w-full h-2.5 rounded-full bg-slate-100 overflow-hidden">
              <div className="h-full w-[87%] bg-gradient-to-r from-emerald-400 to-emerald-600 rounded-full" />
            </div>
          </div>
        </div>

        {/* Enterprise Audit Logs (4 cols) */}
        <div className="xl:col-span-4 bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 space-y-3">
          <h2 className="text-base font-extrabold text-[#17103D] flex items-center gap-2">
            <FileText className="w-4 h-4 text-[#7138F5]" />
            Enterprise Audit Logs
          </h2>
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-[11px]">
              <thead>
                <tr className="border-b border-slate-100 font-bold text-slate-400">
                  <th className="py-1.5">Admin</th>
                  <th className="py-1.5">Action</th>
                  <th className="py-1.5">Module</th>
                  <th className="py-1.5 text-right">IP</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {auditLogs.slice(0, 5).map((l) => (
                  <tr key={l.id}>
                    <td className="py-2 font-bold text-[#17103D]">{l.admin}</td>
                    <td className="py-2 text-slate-600">{l.action}</td>
                    <td className="py-2 font-semibold text-[#7138F5]">{l.module}</td>
                    <td className="py-2 text-right font-mono text-slate-400">{l.ip}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      {/* Bottom Enterprise Control Center Banner */}
      <div className="rounded-2xl p-5 text-white bg-gradient-to-r from-[#5B21B6] via-[#4C1D95] to-[#2563EB] shadow-lg flex flex-col md:flex-row items-center justify-between gap-4">
        <div className="flex items-center gap-3.5">
          <div className="w-12 h-12 rounded-2xl bg-amber-400/20 border border-amber-300/30 flex items-center justify-center shrink-0">
            <Trophy className="w-7 h-7 text-amber-300" />
          </div>
          <div>
            <div className="text-base font-black">Fun Star Enterprise Control Center</div>
            <div className="text-xs text-purple-100">Complete control. Greater possibilities.</div>
          </div>
        </div>
        <div className="flex items-center gap-4 flex-wrap text-xs font-bold text-emerald-300">
          <span>✓ Global Management</span>
          <span>✓ Advanced Security</span>
          <span>✓ Business Growth</span>
        </div>
        <button
          onClick={() => recordLog('Triggered Enterprise Health & Sync Check', 'Global')}
          className="px-4 py-2 rounded-xl bg-white/15 border border-white/25 text-white text-xs font-extrabold hover:bg-white/25 shrink-0 cursor-pointer"
        >
          🚀 Keep Fun Star Growing →
        </button>
      </div>

      {/* Global Config Quick Modal */}
      {activeConfigModal && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-extrabold text-[#17103D]">{activeConfigModal}</h3>
              <button onClick={() => setActiveConfigModal(null)} className="text-slate-400 cursor-pointer"><X className="w-4 h-4" /></button>
            </div>
            <p className="text-xs text-slate-600">
              Enterprise-level configuration for <strong>{activeConfigModal}</strong> is protected by Super Admin RBAC and Row Level Security. All changes are recorded in the immutable Enterprise Audit Log.
            </p>
            <div className="flex justify-end gap-2">
              <button onClick={() => setActiveConfigModal(null)} className="px-4 py-2 rounded-xl border border-slate-200 text-xs font-bold cursor-pointer">Close</button>
              <button
                onClick={() => {
                  recordLog(`Updated ${activeConfigModal}`, 'Enterprise');
                  setActiveConfigModal(null);
                }}
                className="px-4 py-2 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer"
              >
                Save &amp; Sync
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
