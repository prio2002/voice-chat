import { useState } from 'react';
import {
  Building2,
  CheckCircle2,
  Download,
  FileBarChart2,
  Globe,
  ShieldAlert,
  ShieldCheck,
  Sliders,
  XCircle,
} from 'lucide-react';

// 9. AGENCY & HOST MANAGEMENT
export function AgencyHostModule() {
  const [tab, setTab] = useState<'hosts' | 'agencies' | 'applications'>('hosts');
  const [hosts] = useState([
    { name: 'Riya_Queen', level: 'VIP', agency: 'Dhaka Voice Hub', earnings: '৳ 125,450', status: 'Active' },
    { name: 'Gaming_Boy', level: 'SVIP', agency: 'Mumbai Live', earnings: '৳ 98,720', status: 'Active' },
    { name: 'Sweet_Dream', level: 'VIP', agency: 'Riyadh Stars', earnings: '৳ 76,550', status: 'Active' },
    { name: 'Cute_Pakhi', level: 'VIP', agency: 'SG Audio Club', earnings: '৳ 62,330', status: 'Active' },
  ]);
  const [apps, setApps] = useState([
    { id: 'AG-01', name: 'Chittagong Live Agency', country: 'Bangladesh', hostsCount: 18, status: 'Pending' },
    { id: 'AG-02', name: 'Delhi Star Network', country: 'India', hostsCount: 25, status: 'Pending' },
  ]);

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-extrabold text-[#17103D]">Agency &amp; Host Management</h1>
        <p className="text-sm text-slate-500">Manage agencies, host applications, commissions, and performance</p>
      </div>
      <div className="flex gap-2">
        {(['hosts', 'agencies', 'applications'] as const).map((t) => (
          <button key={t} type="button" onClick={() => setTab(t)} className={`px-4 py-2 rounded-xl text-xs font-extrabold capitalize cursor-pointer ${tab === t ? 'bg-[#7138F5] text-white' : 'bg-white border border-slate-200 text-slate-600'}`}>
            {t}
          </button>
        ))}
      </div>
      {tab === 'applications' ? (
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs space-y-3">
          {apps.map((a) => (
            <div key={a.id} className="flex items-center justify-between p-3.5 rounded-xl bg-[#F4F6FC] text-xs">
              <div>
                <div className="font-extrabold text-[#17103D]">{a.name} ({a.country})</div>
                <div className="text-slate-500">{a.hostsCount} Hosts • Status: {a.status}</div>
              </div>
              {a.status === 'Pending' && (
                <div className="flex gap-1.5">
                  <button type="button" onClick={() => setApps((p) => p.map((x) => (x.id === a.id ? { ...x, status: 'Approved' } : x)))} className="px-3 py-1 rounded-lg bg-emerald-50 text-[#10B981] font-bold cursor-pointer">Approve</button>
                  <button type="button" onClick={() => setApps((p) => p.map((x) => (x.id === a.id ? { ...x, status: 'Rejected' } : x)))} className="px-3 py-1 rounded-lg bg-red-50 text-[#EF4444] font-bold cursor-pointer">Reject</button>
                </div>
              )}
            </div>
          ))}
        </div>
      ) : (
        <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
          <table className="w-full text-left border-collapse min-w-[600px] text-xs">
            <thead>
              <tr className="border-b border-slate-100 text-slate-400 uppercase text-[11px]">
                <th className="py-2">Host</th>
                <th className="py-2">Agency</th>
                <th className="py-2">Level</th>
                <th className="py-2">Earnings</th>
                <th className="py-2 text-right">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {hosts.map((h) => (
                <tr key={h.name}>
                  <td className="py-3 font-bold text-[#17103D] flex items-center gap-2"><Building2 className="w-4 h-4 text-[#7138F5]" />{h.name}</td>
                  <td className="py-3 text-slate-600">{h.agency}</td>
                  <td className="py-3 font-bold text-amber-700">{h.level}</td>
                  <td className="py-3 font-extrabold text-[#17103D]">{h.earnings}</td>
                  <td className="py-3 text-right font-bold text-[#10B981]">{h.status}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}

// 11. MODERATION & SAFETY
export function ModerationSafetyModule() {
  const [reports, setReports] = useState([
    { id: 'REP-1', type: 'User', reason: 'Harassment in voice room', status: 'Pending' },
    { id: 'REP-2', type: 'Room', reason: 'Spam promotion room', status: 'Pending' },
    { id: 'REP-3', type: 'Moment', reason: 'Inappropriate image', status: 'Resolved' },
  ]);

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-extrabold text-[#17103D]">Moderation &amp; Safety</h1>
        <p className="text-sm text-slate-500">Review user, room, and content reports, enforce safety rules, and block spam</p>
      </div>
      <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs space-y-3">
        {reports.map((r) => (
          <div key={r.id} className="flex items-center justify-between p-3.5 rounded-xl bg-[#F4F6FC] text-xs">
            <div className="flex items-center gap-2.5">
              <ShieldAlert className="w-4 h-4 text-[#EF4444]" />
              <div>
                <div className="font-extrabold text-[#17103D]">{r.id} • {r.type} Report</div>
                <div className="text-slate-500">{r.reason}</div>
              </div>
            </div>
            {r.status === 'Pending' ? (
              <div className="flex gap-1.5">
                <button type="button" onClick={() => setReports((p) => p.map((x) => (x.id === r.id ? { ...x, status: 'Resolved' } : x)))} className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-emerald-50 text-[#10B981] font-bold cursor-pointer"><CheckCircle2 className="w-3.5 h-3.5" /> Resolve</button>
                <button type="button" onClick={() => setReports((p) => p.map((x) => (x.id === r.id ? { ...x, status: 'Dismissed' } : x)))} className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-slate-200 text-slate-600 font-bold cursor-pointer"><XCircle className="w-3.5 h-3.5" /> Dismiss</button>
              </div>
            ) : (
              <span className="font-bold text-[#10B981]">{r.status}</span>
            )}
          </div>
        ))}
      </div>
    </div>
  );
}

// 12. COUNTRY & LOCALIZATION
export function CountryLocalizationModule() {
  const [countries, setCountries] = useState([
    { code: 'BD', name: 'Bangladesh', currency: 'BDT (৳)', lang: 'Bengali (bn)', enabled: true },
    { code: 'IN', name: 'India', currency: 'INR (₹)', lang: 'Hindi + 8 Regional', enabled: true },
    { code: 'SA', name: 'Saudi Arabia', currency: 'SAR (﷼)', lang: 'Arabic (ar • RTL)', enabled: true },
    { code: 'PH', name: 'Philippines', currency: 'PHP (₱)', lang: 'Filipino (tl)', enabled: true },
    { code: 'SG', name: 'Singapore', currency: 'SGD (S$)', lang: 'English / Malay', enabled: true },
    { code: 'NG', name: 'Nigeria', currency: 'NGN (₦)', lang: 'English / Hausa / Yoruba', enabled: true },
  ]);

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-extrabold text-[#17103D]">Country &amp; Localization</h1>
        <p className="text-sm text-slate-500">Manage supported countries, 17 languages, local currencies, and regional restrictions</p>
      </div>
      <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
        <table className="w-full text-left border-collapse min-w-[600px] text-xs">
          <thead>
            <tr className="border-b border-slate-100 text-slate-400 uppercase text-[11px]">
              <th className="py-2">Country</th>
              <th className="py-2">Currency</th>
              <th className="py-2">Languages</th>
              <th className="py-2 text-right">Status</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {countries.map((c) => (
              <tr key={c.code}>
                <td className="py-3 font-bold text-[#17103D] flex items-center gap-2"><Globe className="w-4 h-4 text-[#2563EB]" />{c.name} ({c.code})</td>
                <td className="py-3 font-semibold">{c.currency}</td>
                <td className="py-3 text-slate-600">{c.lang}</td>
                <td className="py-3 text-right">
                  <button type="button" onClick={() => setCountries((p) => p.map((x) => (x.code === c.code ? { ...x, enabled: !x.enabled } : x)))} className={`px-3 py-1 rounded-full font-bold cursor-pointer ${c.enabled ? 'bg-emerald-50 text-[#10B981]' : 'bg-slate-100 text-slate-500'}`}>
                    {c.enabled ? 'Enabled' : 'Disabled'}
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}

// 13. REPORTS & AUDIT EXPORT CENTER
export function ReportsAuditModule() {
  const downloadReport = (name: string) => {
    const csv = `Report,GeneratedAt,Mode\n${name},${new Date().toISOString()},Demo`;
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `${name.toLowerCase().replace(/\s+/g, '-')}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  };

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-extrabold text-[#17103D]">Reports &amp; Audit Export Center</h1>
        <p className="text-sm text-slate-500">Download daily, weekly, monthly financial, user, host, and agency CSV reports</p>
      </div>
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
        {['User Growth Report', 'Revenue & Recharge Report', 'Host Withdrawal Report', 'Diamond Ledger Audit', 'Gift Economy Report', 'Admin Activity Audit'].map((rep) => (
          <div key={rep} className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs flex flex-col justify-between gap-3">
            <div className="flex items-center gap-2 font-extrabold text-sm text-[#17103D]">
              <FileBarChart2 className="w-4 h-4 text-[#7138F5]" /> {rep}
            </div>
            <button type="button" onClick={() => downloadReport(rep)} className="inline-flex items-center justify-center gap-1.5 py-2 rounded-xl bg-[#17103D] text-white text-xs font-bold cursor-pointer">
              <Download className="w-3.5 h-3.5" /> Export CSV
            </button>
          </div>
        ))}
      </div>
    </div>
  );
}

// 15. ENTERPRISE CONTROL (FEATURE FLAGS, 2-PERSON APPROVALS, PRIVACY, INCIDENTS)
export function EnterpriseControlModule() {
  const [flags, setFlags] = useState([
    { key: 'dual_approval_large_payouts', label: 'Require 2-Person Approval for Large Withdrawals', enabled: true },
    { key: 'mfa_admin_login', label: 'Enforce Admin MFA / 2FA Verification', enabled: true },
    { key: 'live_payment_gateways', label: 'Live Payment Gateways (Locked until Merchant Approval)', enabled: false },
    { key: 'gdpr_account_deletion', label: 'Self-Service Data Privacy & Account Deletion Queue', enabled: true },
  ]);

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-extrabold text-[#17103D]">Enterprise Control Center</h1>
        <p className="text-sm text-slate-500">Global permissions, feature flags, 2-person approval workflows, privacy &amp; incident controls</p>
      </div>
      <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs space-y-3">
        <div className="flex items-center gap-2 text-sm font-extrabold text-[#17103D]">
          <Sliders className="w-4 h-4 text-[#7138F5]" /> Feature Flags &amp; Security Policies
        </div>
        {flags.map((f) => (
          <label key={f.key} className="flex items-center justify-between p-3.5 rounded-xl bg-[#F4F6FC] text-xs font-bold text-[#17103D]">
            <span className="flex items-center gap-2"><ShieldCheck className="w-4 h-4 text-[#10B981]" />{f.label}</span>
            <input
              type="checkbox"
              checked={f.enabled}
              disabled={f.key === 'live_payment_gateways'}
              onChange={() => setFlags((p) => p.map((x) => (x.key === f.key ? { ...x, enabled: !x.enabled } : x)))}
            />
          </label>
        ))}
      </div>
    </div>
  );
}
