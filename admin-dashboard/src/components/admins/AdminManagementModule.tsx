import { useState, type FormEvent } from 'react';
import { Plus, ShieldCheck } from 'lucide-react';
import type { AdminRole } from '../../types/admin';

interface AdminMember {
  id: string;
  name: string;
  email: string;
  role: AdminRole;
  region: string;
  active: boolean;
}

const ALL_ROLES: AdminRole[] = [
  'Super Admin',
  'Manager',
  'Super Admin Assistant',
  'Regional Admin',
  'BD Admin',
  'Agency Admin',
  'Customer Support Admin',
  'Finance Admin',
];

const INITIAL_ADMINS: AdminMember[] = [
  { id: 'ADM-1', name: 'Prio Sarkar', email: 'superadmin@myvoice.app', role: 'Super Admin', region: 'Global', active: true },
  { id: 'ADM-2', name: 'Tanvir Ahmed', email: 'bd.admin@myvoice.app', role: 'BD Admin', region: 'Bangladesh', active: true },
  { id: 'ADM-3', name: 'Nadia Islam', email: 'finance@myvoice.app', role: 'Finance Admin', region: 'Bangladesh / India', active: true },
  { id: 'ADM-4', name: 'Rafi Hasan', email: 'support@myvoice.app', role: 'Customer Support Admin', region: 'Global', active: true },
];

export function AdminManagementModule() {
  const [admins, setAdmins] = useState<AdminMember[]>(INITIAL_ADMINS);
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [role, setRole] = useState<AdminRole>('Regional Admin');
  const [region, setRegion] = useState('Bangladesh');

  const handleAddAdmin = (e: FormEvent) => {
    e.preventDefault();
    if (!name.trim() || !email.trim()) return;
    setAdmins((prev) => [
      {
        id: `ADM-${prev.length + 1}`,
        name: name.trim(),
        email: email.trim(),
        role,
        region,
        active: true,
      },
      ...prev,
    ]);
    setName('');
    setEmail('');
  };

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-extrabold text-[#17103D]">
          Admin Hierarchy &amp; RBAC
        </h1>
        <p className="text-sm text-slate-500">
          Manage all 8 administrative roles, regional assignments, and account status
        </p>
      </div>

      {/* Create Admin Form */}
      <form
        onSubmit={handleAddAdmin}
        className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs grid grid-cols-1 sm:grid-cols-5 gap-3 items-end"
      >
        <div>
          <label className="block text-[11px] font-bold text-slate-500 mb-1">Full Name</label>
          <input value={name} onChange={(e) => setName(e.target.value)} placeholder="Admin Name" className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold" />
        </div>
        <div>
          <label className="block text-[11px] font-bold text-slate-500 mb-1">Email</label>
          <input value={email} onChange={(e) => setEmail(e.target.value)} placeholder="admin@myvoice.app" className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold" />
        </div>
        <div>
          <label className="block text-[11px] font-bold text-slate-500 mb-1">Role</label>
          <select value={role} onChange={(e) => setRole(e.target.value as AdminRole)} className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs font-bold">
            {ALL_ROLES.map((r) => (
              <option key={r} value={r}>{r}</option>
            ))}
          </select>
        </div>
        <div>
          <label className="block text-[11px] font-bold text-slate-500 mb-1">Region</label>
          <input value={region} onChange={(e) => setRegion(e.target.value)} className="w-full px-3 py-2 rounded-xl border border-slate-200 text-xs font-semibold" />
        </div>
        <button type="submit" className="inline-flex items-center justify-center gap-1.5 py-2.5 px-4 rounded-xl bg-[#7138F5] text-white text-xs font-bold cursor-pointer">
          <Plus className="w-4 h-4" /> Create Admin
        </button>
      </form>

      {/* Admin Table */}
      <div className="bg-white rounded-2xl p-5 border border-slate-200/70 shadow-xs overflow-x-auto">
        <table className="w-full text-left border-collapse min-w-[640px] text-xs">
          <thead>
            <tr className="border-b border-slate-100 text-slate-400 uppercase text-[11px]">
              <th className="py-2">Admin</th>
              <th className="py-2">Email</th>
              <th className="py-2">Role</th>
              <th className="py-2">Region</th>
              <th className="py-2 text-right">Status</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {admins.map((a) => (
              <tr key={a.id}>
                <td className="py-3 font-bold text-[#17103D] flex items-center gap-2">
                  <ShieldCheck className="w-4 h-4 text-[#7138F5]" />
                  {a.name}
                </td>
                <td className="py-3 text-slate-600">{a.email}</td>
                <td className="py-3">
                  <span className="px-2.5 py-0.5 rounded-full bg-purple-50 text-[#7138F5] font-bold text-[10px]">
                    {a.role}
                  </span>
                </td>
                <td className="py-3 text-slate-600">{a.region}</td>
                <td className="py-3 text-right">
                  <button
                    type="button"
                    onClick={() =>
                      setAdmins((prev) =>
                        prev.map((x) => (x.id === a.id ? { ...x, active: !x.active } : x))
                      )
                    }
                    className={`px-3 py-1 rounded-full text-[11px] font-bold cursor-pointer ${
                      a.active ? 'bg-emerald-50 text-[#10B981]' : 'bg-slate-100 text-slate-500'
                    }`}
                  >
                    {a.active ? 'Active' : 'Inactive'}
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
