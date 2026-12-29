import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../auth/data/test_users_registry.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/user_settings_service.dart';

/// Main Fun Star Settings Screen matching the clean modern mobile settings layout:
/// Account, SVIP Settings, Privacy Settings, Clean Cache, Legal/About/Contact, Logout.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const Color _bgGrey = Color(0xFFF3F5F7);
  static const Color _inkDark = Color(0xFF1E2230);
  static const Color _teal = Color(0xFF14CE9C);

  @override
  void initState() {
    super.initState();
    Future.microtask(_initSettings);
  }

  Future<void> _initSettings() async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;
    final testAccount = TestUsersRegistry.findByUserId(user.id);
    await ref.read(userSettingsProvider.notifier).loadForUser(
          userId: user.id,
          defaultEmail: user.email,
          defaultPhone: testAccount?.phone,
        );
  }

  void _openTextPage(String title, String body) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: _inkDark,
            elevation: 0.5,
            leading: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            ),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Text(
              body,
              style: const TextStyle(
                color: Color(0xFF334155),
                fontSize: 14.5,
                height: 1.6,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openLanguageSheet() {
    final current = ref.read(appLanguageProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Language (ভাষা নির্বাচন করুন)',
                style: TextStyle(
                  color: _inkDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: SupportedLanguages.all.length,
                itemBuilder: (context, index) {
                  final lang = SupportedLanguages.all[index];
                  final selected = lang.code == current.code;
                  return ListTile(
                    title: Text(
                      lang.nativeName,
                      style: const TextStyle(
                        color: _inkDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(lang.region),
                    trailing: selected
                        ? const Icon(Icons.check_circle_rounded, color: _teal)
                        : null,
                    onTap: () {
                      ref.read(appLanguageProvider.notifier).setLanguage(lang);
                      Navigator.of(sheetCtx).pop();
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void _openCurrencySheet() {
    final current = ref.read(appCurrencyProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Text(
                'Country & Currency (দেশ ও মুদ্রা)',
                style: TextStyle(
                  color: _inkDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ...SupportedCurrencies.all.map((curr) {
              final selected = curr.countryCode == current.countryCode;
              return ListTile(
                title: Text(
                  '${curr.countryName} — ${curr.currencyCode} (${curr.symbol})',
                  style: const TextStyle(
                    color: _inkDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(curr.paymentMethods.join(' • ')),
                trailing: selected
                    ? const Icon(Icons.check_circle_rounded, color: _teal)
                    : null,
                onTap: () {
                  ref.read(appCurrencyProvider.notifier).setCurrency(curr);
                  Navigator.of(sheetCtx).pop();
                },
              );
            }),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(userSettingsProvider);
    final authState = ref.watch(authControllerProvider);
    final currentLang = ref.watch(appLanguageProvider);
    final currentCurrency = ref.watch(appCurrencyProvider);

    return Scaffold(
      backgroundColor: _bgGrey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _inkDark,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            color: _inkDark,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: ListView(
        children: [
          // Section 1: Account, SVIP Settings, Privacy Settings, Clean Cache
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _SettingsRow(
                  leading: const Icon(
                    Icons.person_rounded,
                    color: Color(0xFF374151),
                    size: 24,
                  ),
                  title: 'Account',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!settings.isAccountProtected) ...[
                        const Icon(
                          Icons.error_rounded,
                          color: Color(0xFFEF4444),
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'Unprotected',
                          style: TextStyle(
                            color: Color(0xFFEF4444),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ] else ...[
                        const Icon(
                          Icons.verified_user_rounded,
                          color: Color(0xFF10B981),
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'Protected',
                          style: TextStyle(
                            color: Color(0xFF10B981),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFFBDBDBD),
                      ),
                    ],
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AccountSettingsScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),
                _SettingsRow(
                  leading: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1F2937), Color(0xFF0F172A)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFF59E0B),
                        width: 1.2,
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'S',
                        style: TextStyle(
                          color: Color(0xFFFDE047),
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  title: 'SVIP Settings',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SvipSettingsScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),
                _SettingsRow(
                  leading: const Icon(
                    Icons.admin_panel_settings_rounded,
                    color: Color(0xFF374151),
                    size: 24,
                  ),
                  title: 'Privacy Settings',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PrivacySettingsScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),
                _SettingsRow(
                  leading: const Icon(
                    Icons.cleaning_services_rounded,
                    color: Color(0xFF374151),
                    size: 22,
                  ),
                  title: 'Clean Cache',
                  trailing: Text(
                    '(${settings.cacheSizeMb.toStringAsFixed(settings.cacheSizeMb == 0 ? 0 : 1)}MB)',
                    style: const TextStyle(
                      color: Color(0xFF1E2230),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    await ref.read(userSettingsProvider.notifier).cleanCache();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('ক্যাশ সফলভাবে পরিষ্কার করা হয়েছে!'),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Section 2: Notifications, Room & 3D Effects, Language, Currency
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _SettingsRow(
                  leading: const Icon(
                    Icons.notifications_active_rounded,
                    color: Color(0xFF7C3AED),
                    size: 23,
                  ),
                  title: 'Notifications & Sound',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const NotificationSoundSettingsScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),
                _SettingsRow(
                  leading: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Color(0xFFEC4899),
                    size: 23,
                  ),
                  title: 'Room & 3D Effects',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const RoomEffectsSettingsScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),
                _SettingsRow(
                  leading: const Icon(
                    Icons.translate_rounded,
                    color: Color(0xFF0284C7),
                    size: 23,
                  ),
                  title: 'Language (ভাষা)',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        currentLang.nativeName,
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFFBDBDBD),
                      ),
                    ],
                  ),
                  onTap: _openLanguageSheet,
                ),
                const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),
                _SettingsRow(
                  leading: const Icon(
                    Icons.currency_exchange_rounded,
                    color: Color(0xFF16A34A),
                    size: 23,
                  ),
                  title: 'Country & Currency',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${currentCurrency.currencyCode} (${currentCurrency.symbol})',
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFFBDBDBD),
                      ),
                    ],
                  ),
                  onTap: _openCurrencySheet,
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Section 3: Policies, About Us, Version, Contact Us
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _SettingsRow(
                  title: 'Term of Service',
                  onTap: () => _openTextPage(
                    'Term of Service',
                    'Fun Star Terms of Service\n\n'
                        '1. Respect all voice room hosts, speakers, and listeners.\n'
                        '2. Diamonds are virtual in-app currency and non-transferable.\n'
                        '3. Harassment, hate speech, or fraud results in account suspension.\n'
                        '4. You are responsible for keeping your login credentials secure.',
                  ),
                ),
                const Divider(height: 1, indent: 18, color: Color(0xFFF1F5F9)),
                _SettingsRow(
                  title: 'Privacy Policy',
                  onTap: () => _openTextPage(
                    'Privacy Policy',
                    'Fun Star Privacy Policy\n\n'
                        '• We collect only the profile details you provide (name, email, phone, photo).\n'
                        '• Voice audio is streamed in real time and never sold to third parties.\n'
                        '• You can update your email, phone, password, or request deletion anytime.',
                  ),
                ),
                const Divider(height: 1, indent: 18, color: Color(0xFFF1F5F9)),
                _SettingsRow(
                  title: 'Community Policy',
                  onTap: () => _openTextPage(
                    'Community Policy',
                    'Fun Star Community Guidelines\n\n'
                        '• Keep voice rooms welcoming, fun, and safe for everyone.\n'
                        '• Zero tolerance for spam, scams, or abusive behavior.\n'
                        '• Report violating users or rooms directly to our moderation team.',
                  ),
                ),
                const Divider(height: 1, indent: 18, color: Color(0xFFF1F5F9)),
                _SettingsRow(
                  title: 'About Us',
                  onTap: () => _openTextPage(
                    'About Us',
                    'Fun Star — Social Voice Chat & Gaming Platform\n\n'
                        'Version: 1.0.15 (Build 114)\n'
                        'Connect with friends through live voice rooms, Ludo games, Moments, animated 3D frames & vehicles, and virtual gifts.',
                  ),
                ),
                const Divider(height: 1, indent: 18, color: Color(0xFFF1F5F9)),
                _SettingsRow(
                  title: 'App Version',
                  trailing: const Text(
                    'v1.0.15 (Latest)',
                    style: TextStyle(
                      color: Color(0xFF10B981),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('আপনি Fun Star-এর সর্বশেষ ভার্সন v1.0.15 ব্যবহার করছেন!'),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 18, color: Color(0xFFF1F5F9)),
                _SettingsRow(
                  title: 'Contact Us',
                  onTap: () => _openTextPage(
                    'Contact Us',
                    'Need help with your Fun Star account?\n\n'
                        '• Support Email: support@funstar.app\n'
                        '• Response Time: Within 24 hours\n'
                        '• Available for account recovery, payments, and safety reports.',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 36),

          // Prominent Emerald-Teal Logout Pill Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: authState.isLoading
                    ? null
                    : () async {
                        final signedOut = await ref
                            .read(authControllerProvider.notifier)
                            .signOut();
                        if (signedOut && context.mounted) {
                          context.go(AppRoutes.login);
                        }
                      },
                style: FilledButton.styleFrom(
                  backgroundColor: _teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: const Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),
          const Center(
            child: Text(
              '—  Version: 1.0.8  —',
              style: TextStyle(
                color: Color(0xFF9CA3AF),
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

/// Account Security Screen: Phone, Email, Password, Google, Facebook.
class AccountSettingsScreen extends ConsumerWidget {
  const AccountSettingsScreen({super.key});

  static const Color _inkDark = Color(0xFF1E2230);

  void _openEditPhoneSheet(BuildContext context, WidgetRef ref, String current) {
    final controller = TextEditingController(text: current);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'ফোন নম্বর পরিবর্তন / যুক্ত করুন',
                style: TextStyle(
                  color: _inkDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  hintText: '+8801XXXXXXXXX',
                  prefixIcon: Icon(Icons.phone_android_rounded),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final phone = controller.text.trim();
                  if (phone.length < 10) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('সঠিক ফোন নম্বর লিখুন (কমপক্ষে ১০ সংখ্যা)।'),
                      ),
                    );
                    return;
                  }
                  await ref
                      .read(userSettingsProvider.notifier)
                      .updatePhone(phone);
                  if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('ফোন নম্বর সফলভাবে আপডেট হয়েছে!'),
                      ),
                    );
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF14CE9C),
                  minimumSize: const Size.fromHeight(46),
                ),
                child: const Text('Save Phone'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openEditEmailSheet(BuildContext context, WidgetRef ref, String current) {
    final controller = TextEditingController(text: current);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'ইমেইল পরিবর্তন করুন (Change Email)',
                style: TextStyle(
                  color: _inkDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'New Email Address',
                  hintText: 'name@example.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final email = controller.text.trim();
                  if (!email.contains('@') || !email.contains('.')) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('সঠিক ইমেইল অ্যাড্রেস লিখুন।'),
                      ),
                    );
                    return;
                  }
                  await ref
                      .read(userSettingsProvider.notifier)
                      .updateEmail(email);
                  await ref
                      .read(authControllerProvider.notifier)
                      .updateCurrentUserEmail(email);
                  if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('ইমেইল সফলভাবে পরিবর্তন হয়েছে!'),
                      ),
                    );
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF14CE9C),
                  minimumSize: const Size.fromHeight(46),
                ),
                child: const Text('Save Email'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openChangePasswordSheet(BuildContext context, WidgetRef ref) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String? errorText;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'পাসওয়ার্ড পরিবর্তন করুন (Change Password)',
                    style: TextStyle(
                      color: _inkDark,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (errorText != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        errorText!,
                        style: const TextStyle(
                          color: Color(0xFFB91C1C),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  TextField(
                    controller: currentCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'বর্তমান পাসওয়ার্ড (Current Password)',
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: newCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'নতুন পাসওয়ার্ড (New Password)',
                      prefixIcon: Icon(Icons.lock_reset_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: confirmCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'নতুন পাসওয়ার্ড নিশ্চিত করুন',
                      prefixIcon: Icon(Icons.verified_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () async {
                      if (newCtrl.text != confirmCtrl.text) {
                        setModalState(
                          () => errorText = 'নতুন পাসওয়ার্ড দুটি মিলছে না।',
                        );
                        return;
                      }
                      final err = await ref
                          .read(userSettingsProvider.notifier)
                          .changePassword(
                            currentPassword: currentCtrl.text,
                            newPassword: newCtrl.text,
                          );
                      if (err != null) {
                        setModalState(() => errorText = err);
                        return;
                      }
                      if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('পাসওয়ার্ড সফলভাবে পরিবর্তন হয়েছে!'),
                          ),
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF14CE9C),
                      minimumSize: const Size.fromHeight(46),
                    ),
                    child: const Text('Update Password'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(userSettingsProvider);
    final user = ref.watch(authControllerProvider).user;
    final displayName = user?.displayName ?? 'Fun Star User';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _inkDark,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: const Text(
          'Account',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: Container(
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Phone
            _SettingsRow(
              leading: const Icon(
                Icons.smartphone_rounded,
                color: Color(0xFF14CE9C),
                size: 26,
              ),
              title: 'Phone',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (settings.phone.isEmpty) ...[
                    const Icon(
                      Icons.error_rounded,
                      color: Color(0xFFEF4444),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Unprotected',
                      style: TextStyle(
                        color: Color(0xFFEF4444),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ] else
                    Text(
                      settings.phone,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 13.5,
                      ),
                    ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFFBDBDBD),
                  ),
                ],
              ),
              onTap: () => _openEditPhoneSheet(context, ref, settings.phone),
            ),
            const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),

            // Email
            _SettingsRow(
              leading: const Icon(
                Icons.email_rounded,
                color: Color(0xFF6366F1),
                size: 24,
              ),
              title: 'Email',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    settings.email.isEmpty ? 'Not Set' : settings.email,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFFBDBDBD),
                  ),
                ],
              ),
              onTap: () => _openEditEmailSheet(context, ref, settings.email),
            ),
            const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),

            // Password
            _SettingsRow(
              leading: const Icon(
                Icons.lock_reset_rounded,
                color: Color(0xFFF59E0B),
                size: 25,
              ),
              title: 'Change Password',
              trailing: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '••••••••',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                  ),
                  SizedBox(width: 6),
                  Icon(Icons.chevron_right_rounded, color: Color(0xFFBDBDBD)),
                ],
              ),
              onTap: () => _openChangePasswordSheet(context, ref),
            ),
            const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),

            // Google
            _SettingsRow(
              leading: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Center(
                  child: Text(
                    'G',
                    style: TextStyle(
                      color: Color(0xFFEA4335),
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              title: 'Google',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    settings.googleLinkedName ?? 'Unbound',
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFFBDBDBD),
                  ),
                ],
              ),
              onTap: () => ref
                  .read(userSettingsProvider.notifier)
                  .toggleGoogleLink(displayName),
            ),
            const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),

            // Facebook
            _SettingsRow(
              leading: const Icon(
                Icons.facebook_rounded,
                color: Color(0xFF1877F2),
                size: 26,
              ),
              title: 'Facebook',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    settings.facebookLinkedName ?? 'Unbound',
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFFBDBDBD),
                  ),
                ],
              ),
              onTap: () => ref
                  .read(userSettingsProvider.notifier)
                  .toggleFacebookLink(displayName),
            ),
          ],
        ),
      ),
    );
  }
}

/// SVIP Settings Screen matching the screenshot with SVIP2, SVIP4, SVIP10 toggles,
/// Honorary privileges (SVIP1..SVIP6), and Other privileges (SVIP7, SVIP9).
class SvipSettingsScreen extends ConsumerWidget {
  const SvipSettingsScreen({super.key});

  static const Color _inkDark = Color(0xFF1E2230);

  void _showPrivilegeNotice(BuildContext context, String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label — SVIP মেম্বারশিপ সক্রিয় হলে ব্যবহার করা যাবে।')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(userSettingsProvider);
    final ctrl = ref.read(userSettingsProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _inkDark,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: const Text(
          'SVIP Settings',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: ListView(
        children: [
          const _SectionHeader('SVIP Settings'),
          _SvipSwitchTile(
            badges: const [_SvipPill('SVIP2', [Color(0xFF94A3B8), Color(0xFF475569)])],
            title: 'Hide visitor records',
            subtitle:
                "When you turn on the switch, no visiting records will be left when you visit other people's profiles.",
            value: settings.hideVisitorRecords,
            onChanged: ctrl.setHideVisitorRecords,
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _SvipSwitchTile(
            badges: const [
              _SvipPill('SVIP4', [Color(0xFF22C55E), Color(0xFF15803D)]),
              _SvipPill('M1', [Color(0xFF16A34A), Color(0xFF059669)]),
            ],
            title: 'Avoid Disturbing',
            subtitle:
                'After turning it on, only users I follow can chat with me privately.',
            value: settings.avoidDisturbing,
            onChanged: ctrl.setAvoidDisturbing,
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _SvipSwitchTile(
            badges: const [_SvipPill('SVIP4', [Color(0xFF22C55E), Color(0xFF15803D)])],
            title: 'Hide Online Status',
            subtitle:
                'When you enter a room, others will not be able to see you.',
            value: settings.hideOnlineStatus,
            onChanged: ctrl.setHideOnlineStatus,
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _SvipSwitchTile(
            badges: const [_SvipPill('SVIP10', [Color(0xFFF59E0B), Color(0xFFB45309)])],
            title: 'Invisible in Games',
            subtitle:
                'Hide your identity on game leaderboards and in winning displays.',
            value: settings.invisibleInGames,
            onChanged: ctrl.setInvisibleInGames,
          ),

          const _SectionHeader('Honorary privilege'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _SvipLinkTile(
                  badges: const [
                    _SvipPill('SVIP1', [Color(0xFFA16207), Color(0xFF713F12)]),
                    _SvipPill('M1', [Color(0xFF16A34A), Color(0xFF059669)]),
                  ],
                  title: 'View visitor records',
                  onTap: () => _showPrivilegeNotice(context, 'View visitor records'),
                ),
                const Divider(height: 1, indent: 16, color: Color(0xFFF1F5F9)),
                _SvipLinkTile(
                  badges: const [_SvipPill('SVIP1', [Color(0xFFA16207), Color(0xFF713F12)])],
                  title: 'Profile background',
                  onTap: () => context.push(AppRoutes.profileDetail),
                ),
                const Divider(height: 1, indent: 16, color: Color(0xFFF1F5F9)),
                _SvipLinkTile(
                  badges: const [_SvipPill('SVIP3', [Color(0xFF9333EA), Color(0xFF6B21A8)])],
                  title: 'Customized theme',
                  onTap: () => _showPrivilegeNotice(context, 'Customized theme'),
                ),
                const Divider(height: 1, indent: 16, color: Color(0xFFF1F5F9)),
                _SvipLinkTile(
                  badges: const [_SvipPill('SVIP5', [Color(0xFF0EA5E9), Color(0xFF0369A1)])],
                  title: 'Special ID',
                  onTap: () => _showPrivilegeNotice(context, 'Special ID'),
                ),
                const Divider(height: 1, indent: 16, color: Color(0xFFF1F5F9)),
                _SvipLinkTile(
                  badges: const [_SvipPill('SVIP6', [Color(0xFFFACC15), Color(0xFFCA8A04)])],
                  title: 'Dynamic Avatar(Gif)',
                  onTap: () => context.push(AppRoutes.profileDetail),
                ),
              ],
            ),
          ),

          const _SectionHeader('Other privilege'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _SvipLinkTile(
                  badges: const [_SvipPill('SVIP7', [Color(0xFFF59E0B), Color(0xFFEA580C)])],
                  title: 'Unban account',
                  onTap: () => _showPrivilegeNotice(context, 'Unban account'),
                ),
                const Divider(height: 1, indent: 16, color: Color(0xFFF1F5F9)),
                _SvipLinkTile(
                  badges: const [_SvipPill('SVIP9', [Color(0xFFEF4444), Color(0xFFB91C1C)])],
                  title: 'Ban account',
                  onTap: () => _showPrivilegeNotice(context, 'Ban account'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

/// Privacy Settings Screen: Blocked List + Avoid Disturbing toggle.
class PrivacySettingsScreen extends ConsumerWidget {
  const PrivacySettingsScreen({super.key});

  static const Color _inkDark = Color(0xFF1E2230);

  void _openBlockedListSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Consumer(
          builder: (ctx, sheetRef, _) {
            final blocked = sheetRef.watch(userSettingsProvider).blockedUsers;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Blocked List',
                      style: TextStyle(
                        color: _inkDark,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (blocked.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          'আপনি এখনো কাউকে ব্লক করেননি।',
                          style: TextStyle(color: Color(0xFF64748B)),
                        ),
                      )
                    else
                      ...blocked.map(
                        (u) => ListTile(
                          title: Text(u),
                          trailing: TextButton(
                            onPressed: () => sheetRef
                                .read(userSettingsProvider.notifier)
                                .unblockUser(u),
                            child: const Text('Unblock'),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(userSettingsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _inkDark,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: const Text(
          'Privacy Settings',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            child: InkWell(
              onTap: () => _openBlockedListSheet(context, ref),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Blocked List',
                            style: TextStyle(
                              color: _inkDark,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Manage people who you have blocked',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: Color(0xFFBDBDBD)),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _SvipSwitchTile(
            badges: const [
              _SvipPill('SVIP4', [Color(0xFF22C55E), Color(0xFF15803D)]),
              _SvipPill('M1', [Color(0xFF16A34A), Color(0xFF059669)]),
            ],
            title: 'Avoid Disturbing',
            subtitle:
                'After turning it on, only users I follow can chat with me privately.',
            value: settings.avoidDisturbing,
            onChanged: ref.read(userSettingsProvider.notifier).setAvoidDisturbing,
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    this.leading,
    required this.title,
    this.trailing,
    required this.onTap,
  });

  final Widget? leading;
  final String title;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF1E2230),
                  fontSize: 15.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFBDBDBD),
                ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF334155),
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SvipPill extends StatelessWidget {
  const _SvipPill(this.label, this.colors);

  final String label;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _SvipSwitchTile extends StatelessWidget {
  const _SvipSwitchTile({
    required this.badges,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final List<Widget> badges;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ...badges,
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF1E2230),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: const Color(0xFF14CE9C),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _SvipLinkTile extends StatelessWidget {
  const _SvipLinkTile({
    required this.badges,
    required this.title,
    required this.onTap,
  });

  final List<Widget> badges;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            ...badges,
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF1E2230),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFFBDBDBD)),
          ],
        ),
      ),
    );
  }
}

/// Notifications & Sound preferences sub-screen (persisted via UserSettingsController).
class NotificationSoundSettingsScreen extends ConsumerWidget {
  const NotificationSoundSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(userSettingsProvider);
    final ctrl = ref.read(userSettingsProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E2230),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Notifications & Sound',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 10),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                SwitchListTile(
                  value: settings.pushNotifications,
                  activeThumbColor: const Color(0xFF14CE9C),
                  title: const Text(
                    'Push Notifications',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Receive new messages, follower & reward alerts',
                    style: TextStyle(fontSize: 12),
                  ),
                  onChanged: ctrl.setPushNotifications,
                ),
                const Divider(height: 1, indent: 16, color: Color(0xFFF1F5F9)),
                SwitchListTile(
                  value: settings.roomInviteAlerts,
                  activeThumbColor: const Color(0xFF14CE9C),
                  title: const Text(
                    'Voice Room Invite Alerts',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Notify when friends invite you to a live room',
                    style: TextStyle(fontSize: 12),
                  ),
                  onChanged: ctrl.setRoomInviteAlerts,
                ),
                const Divider(height: 1, indent: 16, color: Color(0xFFF1F5F9)),
                SwitchListTile(
                  value: settings.giftSoundEffects,
                  activeThumbColor: const Color(0xFF14CE9C),
                  title: const Text(
                    'Gift & Diamond Sound Effects',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Play celebratory chimes when sending/receiving gifts',
                    style: TextStyle(fontSize: 12),
                  ),
                  onChanged: ctrl.setGiftSoundEffects,
                ),
                const Divider(height: 1, indent: 16, color: Color(0xFFF1F5F9)),
                SwitchListTile(
                  value: settings.messageVibration,
                  activeThumbColor: const Color(0xFF14CE9C),
                  title: const Text(
                    'Message Vibration',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Vibrate on incoming direct messages',
                    style: TextStyle(fontSize: 12),
                  ),
                  onChanged: ctrl.setMessageVibration,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Voice Room & 3D Visual Effects settings sub-screen.
class RoomEffectsSettingsScreen extends ConsumerWidget {
  const RoomEffectsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(userSettingsProvider);
    final ctrl = ref.read(userSettingsProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E2230),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Room & 3D Effects',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 10),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                SwitchListTile(
                  value: settings.vehicleAnimations,
                  activeThumbColor: const Color(0xFF14CE9C),
                  title: const Text(
                    'Entrance Vehicle Animations',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Show 3D ride entrance effects when users join a room',
                    style: TextStyle(fontSize: 12),
                  ),
                  onChanged: ctrl.setVehicleAnimations,
                ),
                const Divider(height: 1, indent: 16, color: Color(0xFFF1F5F9)),
                SwitchListTile(
                  value: settings.frameAnimations,
                  activeThumbColor: const Color(0xFF14CE9C),
                  title: const Text(
                    'Animated 3D Profile Frames',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Enable glowing rotating avatar rings on mic seats & profiles',
                    style: TextStyle(fontSize: 12),
                  ),
                  onChanged: ctrl.setFrameAnimations,
                ),
                const Divider(height: 1, indent: 16, color: Color(0xFFF1F5F9)),
                SwitchListTile(
                  value: settings.giftAnimations,
                  activeThumbColor: const Color(0xFF14CE9C),
                  title: const Text(
                    'Full-Screen Gift Animations',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Play luxury animated gift effects inside voice rooms',
                    style: TextStyle(fontSize: 12),
                  ),
                  onChanged: ctrl.setGiftAnimations,
                ),
                const Divider(height: 1, indent: 16, color: Color(0xFFF1F5F9)),
                SwitchListTile(
                  value: settings.lowDataAudio,
                  activeThumbColor: const Color(0xFF14CE9C),
                  title: const Text(
                    'Low-Data Voice Mode',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Optimize voice streaming bandwidth for slower mobile data',
                    style: TextStyle(fontSize: 12),
                  ),
                  onChanged: ctrl.setLowDataAudio,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
