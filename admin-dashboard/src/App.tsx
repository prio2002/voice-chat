import { useState } from 'react';
import { AdminManagementModule } from './components/admins/AdminManagementModule';
import { AdminLoginScreen } from './components/auth/AdminLoginScreen';
import { MainDashboard } from './components/dashboard/MainDashboard';
import { AgencyHostModule } from './components/agency/AgencyHostModule';
import { AgencyHostEarningsModule } from './components/agency/AgencyHostEarningsModule';
import { CountryLocalizationModule } from './components/localization/CountryLocalizationModule';
import { FraudRiskCenterModule } from './components/moderation/FraudRiskCenterModule';
import { ModerationSafetyModule } from './components/moderation/ModerationSafetyModule';
import { ReportsAuditModule } from './components/reports/ReportsAuditModule';
import { ApprovalCenterModule } from './components/enterprise/ApprovalCenterModule';
import { EnterpriseControlModule } from './components/enterprise/EnterpriseControlModule';
import { AdminPaymentCenter } from './components/finance/AdminPaymentCenter';
import { CoinResellerModule } from './components/finance/CoinResellerModule';
import { DiamondWalletLedgerModule } from './components/finance/DiamondWalletLedgerModule';
import { PaymentGatewayConfigModule } from './components/finance/PaymentGatewayConfigModule';
import { AdminSidebar } from './components/layout/AdminSidebar';
import { TopNavbar } from './components/layout/TopNavbar';
import { GrowthMarketingModule } from './components/marketing/GrowthMarketingModule';
import { CommunicationSupportModule } from './components/communication/CommunicationSupportModule';
import { GamesAndRewardsModule } from './components/games/GamesAndRewardsModule';
import { CosmeticsUploadStudio } from './components/gifts/CosmeticsUploadStudio';
import { GiftsAndVipModule } from './components/gifts/GiftsAndVipModule';
import { MomentsModerationModule } from './components/operations/OperationsModules';
import { SystemControlModule } from './components/system/SystemControlModule';
import { VoiceRoomManagementModule } from './components/rooms/VoiceRoomManagementModule';
import { UserManagementModule } from './components/users/UserManagementModule';
import type { AdminSession, NavSectionId } from './types/admin';

const IS_SUPABASE_CONFIGURED = Boolean(
  import.meta.env.VITE_SUPABASE_URL && import.meta.env.VITE_SUPABASE_ANON_KEY
);

export function App() {
  const [session, setSession] = useState<AdminSession | null>(null);
  const [activeSection, setActiveSection] = useState<NavSectionId>('dashboard');
  const [activeMenuKey, setActiveMenuKey] = useState<string>('dashboard');
  const [mobileSidebarOpen, setMobileSidebarOpen] = useState(false);
  const [globalSearch, setGlobalSearch] = useState('');
  const [toast, setToast] = useState<string | null>(null);

  const navigateSection = (section: NavSectionId, menuKey?: string) => {
    setActiveSection(section);
    if (menuKey) {
      setActiveMenuKey(menuKey);
    } else if (section === 'dashboard') {
      setActiveMenuKey('dashboard');
    } else if (section === 'coin-resellers') {
      setActiveMenuKey('coin-seller');
    } else if (section === 'vip-svip') {
      setActiveMenuKey('vip-tier');
    } else if (section === 'cosmetics-studio') {
      setActiveMenuKey('store-entry');
    } else if (section === 'users-all') {
      setActiveMenuKey('user-real');
    } else if (section === 'users-reports') {
      setActiveMenuKey('reported-user');
    }
  };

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

  const renderActiveSection = () => {
    switch (activeSection) {
      case 'dashboard':
      case 'regional-dashboard':
        return (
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
        );
      case 'growth-marketing':
        return <GrowthMarketingModule isDemo={session.isDemo} />;
      case 'users-all':
      case 'users-online':
      case 'users-reports':
        return (
          <UserManagementModule
            initialFilter={
              activeSection === 'users-online'
                ? 'online'
                : activeSection === 'users-reports'
                  ? 'reports'
                  : 'all'
            }
          />
        );
      case 'admins-hierarchy':
      case 'admins-roles':
        return <AdminManagementModule />;
      case 'rooms-all':
      case 'rooms-live':
        return <VoiceRoomManagementModule />;
      case 'moments-all':
        return <MomentsModerationModule />;
      case 'games-ludo':
      case 'rewards-weekly':
      case 'rewards-events':
        return <GamesAndRewardsModule />;
      case 'gifts-catalog':
      case 'vip-svip':
        return <GiftsAndVipModule />;
      case 'cosmetics-studio':
        return <CosmeticsUploadStudio />;
      case 'payment-gateways':
        return <PaymentGatewayConfigModule />;
      case 'diamond-ledger':
        return <DiamondWalletLedgerModule />;
      case 'finance-recharge':
      case 'finance-withdraw':
      case 'finance-merchants':
        return <AdminPaymentCenter />;
      case 'coin-resellers':
        return <CoinResellerModule />;
      case 'comm-notices':
      case 'comm-support':
        return <CommunicationSupportModule />;
      case 'agency-hosts':
        return <AgencyHostModule />;
      case 'agency-earnings':
        return <AgencyHostEarningsModule />;
      case 'moderation-safety':
        return <ModerationSafetyModule />;
      case 'fraud-risk':
        return <FraudRiskCenterModule />;
      case 'approval-center':
        return <ApprovalCenterModule />;
      case 'country-localization':
        return <CountryLocalizationModule />;
      case 'reports-audit':
        return <ReportsAuditModule />;
      case 'enterprise-control':
        return <EnterpriseControlModule />;
      case 'system-settings':
      case 'system-logs':
        return <SystemControlModule />;
    }
  };

  return (
    <div className="min-h-screen bg-[#0D111C] text-slate-100 admin-dark-shell">
      <AdminSidebar
        session={session}
        activeSection={activeSection}
        activeMenuKey={activeMenuKey}
        mobileOpen={mobileSidebarOpen}
        onSelectItem={(menuKey, target) => navigateSection(target, menuKey)}
        onLogout={() => setSession(null)}
        onCloseMobile={() => setMobileSidebarOpen(false)}
      />

      <div className="lg:pl-60 flex flex-col min-h-screen">
        <TopNavbar
          session={session}
          searchQuery={globalSearch}
          onSearchChange={setGlobalSearch}
          onOpenMobileSidebar={() => setMobileSidebarOpen(true)}
          onOpenNotifications={() =>
            showToast('5 unread alerts: 3 pending withdrawals, 2 room reports.')
          }
          onLogout={() => setSession(null)}
          notificationCount={5}
        />

        <main className="flex-1 p-4 lg:p-6 max-w-[1680px] w-full mx-auto">
          {renderActiveSection()}
        </main>
      </div>

      {toast && (
        <div className="fixed bottom-5 right-5 z-50 bg-[#131B2E] text-slate-100 text-xs font-semibold px-4 py-3 rounded-xl shadow-2xl border border-[#EC4899]/40">
          {toast}
        </div>
      )}
    </div>
  );
}

export default App;
