import { useState } from 'react';
import { ArrowLeft, Layers, Sparkles } from 'lucide-react';
import { AdminManagementModule } from './components/admins/AdminManagementModule';
import { AdminLoginScreen } from './components/auth/AdminLoginScreen';
import { MainDashboard } from './components/dashboard/MainDashboard';
import { AdminPaymentCenter } from './components/finance/AdminPaymentCenter';
import { AdminSidebar } from './components/layout/AdminSidebar';
import { TopNavbar } from './components/layout/TopNavbar';
import { GrowthMarketingModule } from './components/marketing/GrowthMarketingModule';
import { VoiceRoomManagementModule } from './components/rooms/VoiceRoomManagementModule';
import { UserManagementModule } from './components/users/UserManagementModule';
import { ADMIN_NAV_GROUPS } from './data/demoData';
import type { AdminSession, NavSectionId } from './types/admin';

const IS_SUPABASE_CONFIGURED = Boolean(
  import.meta.env.VITE_SUPABASE_URL && import.meta.env.VITE_SUPABASE_ANON_KEY
);

export function App() {
  const [session, setSession] = useState<AdminSession | null>(null);
  const [activeSection, setActiveSection] = useState<NavSectionId>('dashboard');
  const [mobileSidebarOpen, setMobileSidebarOpen] = useState(false);
  const [globalSearch, setGlobalSearch] = useState('');
  const [toast, setToast] = useState<string | null>(null);

  const showToast = (msg: string) => {
    setToast(msg);
    window.setTimeout(() => setToast(null), 3200);
  };

  if (!session) {
    return (
      <AdminLoginScreen
        isSupabaseConfigured={IS_SUPABASE_CONFIGURED}
        onLoginSuccess={(nextSession) => setSession(nextSession)}
      />
    );
  }

  const activeNavMeta = ADMIN_NAV_GROUPS.flatMap((g) => g.items).find(
    (item) => item.id === activeSection
  );

  return (
    <div className="min-h-screen bg-[#F4F6FC] text-[#17103D]">
      <AdminSidebar
        session={session}
        activeSection={activeSection}
        mobileOpen={mobileSidebarOpen}
        onSelectSection={setActiveSection}
        onCloseMobile={() => setMobileSidebarOpen(false)}
        onLogout={() => setSession(null)}
      />

      <div className="lg:pl-64 flex flex-col min-h-screen">
        <TopNavbar
          session={session}
          searchQuery={globalSearch}
          onSearchChange={setGlobalSearch}
          onOpenMobileSidebar={() => setMobileSidebarOpen(true)}
          onOpenNotifications={() =>
            showToast('5 unread alerts: 3 pending withdrawals, 2 room reports.')
          }
          notificationCount={5}
        />

        <main className="flex-1 p-4 lg:p-6 max-w-[1600px] w-full mx-auto">
          {activeSection === 'dashboard' ||
          activeSection === 'regional-dashboard' ? (
            <MainDashboard
              session={session}
              globalSearch={globalSearch}
              onNavigate={setActiveSection}
              onQuickAction={(action) => {
                if (action === 'add-user') setActiveSection('users-all');
                if (action === 'create-room') setActiveSection('rooms-all');
                if (action === 'send-notice') setActiveSection('comm-notices');
                if (action === 'settings') setActiveSection('system-settings');
              }}
            />
          ) : activeSection === 'users-all' ||
            activeSection === 'users-online' ||
            activeSection === 'users-reports' ? (
            <UserManagementModule
              initialFilter={
                activeSection === 'users-online'
                  ? 'online'
                  : activeSection === 'users-reports'
                    ? 'reports'
                    : 'all'
              }
            />
          ) : activeSection === 'admins-hierarchy' ||
            activeSection === 'admins-roles' ? (
            <AdminManagementModule />
          ) : activeSection === 'rooms-all' || activeSection === 'rooms-live' ? (
            <VoiceRoomManagementModule />
          ) : activeSection === 'growth-marketing' ? (
            <GrowthMarketingModule isDemo={session.isDemo} />
          ) : activeSection === 'finance-recharge' ||
            activeSection === 'finance-withdraw' ||
            activeSection === 'finance-merchants' ? (
            <AdminPaymentCenter />
          ) : (
            <div className="bg-white rounded-3xl p-8 border border-slate-200/80 shadow-xs max-w-2xl mx-auto mt-6 text-center space-y-4">
              <div className="w-14 h-14 mx-auto rounded-2xl bg-gradient-to-br from-[#7138F5] to-[#2563EB] text-white flex items-center justify-center shadow-lg shadow-[#7138F5]/30">
                <Layers className="w-7 h-7" />
              </div>
              <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-purple-50 text-[#7138F5] text-xs font-extrabold">
                <Sparkles className="w-3.5 h-3.5" />
                <span>Phase {activeNavMeta?.phase ?? 2} Module Ready to Build</span>
              </div>
              <h2 className="text-2xl font-extrabold text-[#17103D]">
                {activeNavMeta?.label ?? 'Module'}
              </h2>
              <p className="text-sm text-slate-500 leading-relaxed">
                Phase 1 (Project Structure, Design System, RBAC Auth, Responsive
                Sidebar, Top Navigation &amp; Main Dashboard) is complete. Reply{' '}
                <strong className="text-[#7138F5]">&ldquo;Start Phase 2&rdquo;</strong>{' '}
                to build full CRUD, Supabase integration, and audit logging for
                User Management, Admin Management, and Voice Room Management.
              </p>
              <button
                type="button"
                onClick={() => setActiveSection('dashboard')}
                className="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-[#17103D] text-white text-xs font-bold hover:opacity-90 cursor-pointer"
              >
                <ArrowLeft className="w-4 h-4" />
                Back to Main Dashboard
              </button>
            </div>
          )}
        </main>
      </div>

      {toast && (
        <div className="fixed bottom-5 right-5 z-50 bg-[#17103D] text-white text-xs font-bold px-4 py-3 rounded-xl shadow-2xl border border-white/10">
          {toast}
        </div>
      )}
    </div>
  );
}

export default App;
