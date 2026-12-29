import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../social/presentation/cp_friend_star_screen.dart';
import '../../social/presentation/family_honor_screen.dart';
import '../../svip/presentation/svip_screen.dart';
import '../../tasks/presentation/daily_tasks_screen.dart';
import '../domain/user_profile_model.dart';
import 'profile_customization_provider.dart';

/// FunMela Profile Screen matching the exact Mint-Teal & Crisp White layout:
/// Soft mint gradient header, avatar + name + copyable ID pill + chevron,
/// 3-column stats row (Followers / Following / Visitors),
/// 11-item primary white card, and 3-item utility card (Language / Feedback / Settings).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  static const Color _pageBg = Color(0xFFF4F6F8);
  static const Color _cardBg = Colors.white;
  static const Color _inkDark = Color(0xFF1A1F2C);
  static const Color _inkMuted = Color(0xFF8C93A3);
  static const Color _mintAccent = Color(0xFF18D29B);

  UserProfileModel _buildProfile() {
    final authUser = ref.watch(authControllerProvider).user;
    final custom = ref.watch(profileCustomizationProvider);
    final currency = ref.watch(appCurrencyProvider);
    final userId = authUser?.id ?? 'default-user-66099951';
    final numericId = authUser != null
        ? UserProfileModel.numericIdFromUserId(authUser.id)
        : '66099951';

    return UserProfileModel(
      userId: userId,
      numericId: numericId,
      displayName: custom.customDisplayName ??
          authUser?.displayName ??
          'FunMela User',
      username: authUser?.username ?? 'funmela_user',
      bio: custom.customBio ?? '',
      countryCode: currency.countryCode,
      followersCount: 0,
      followingCount: 0,
      likesCount: 0,
      visitorsCount: 0,
      wealthLevel: 1,
      charmLevel: 1,
      diamondsBalance: 0,
      beansBalance: 0,
      svipRechargeTarget: 100000,
    );
  }

  Future<void> _pickAvatarPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      ref.read(profileCustomizationProvider.notifier).setAvatarBytes(bytes);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('প্রোফাইল ছবি আপডেট করা হয়েছে'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ছবি নির্বাচন করা যায়নি')),
      );
    }
  }

  void _copyId(String numericId) {
    Clipboard.setData(ClipboardData(text: numericId));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ID $numericId কপি করা হয়েছে'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openLanguagePicker() {
    final current = ref.read(appLanguageProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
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
                    subtitle: Text(
                      lang.region,
                      style: const TextStyle(color: _inkMuted, fontSize: 12),
                    ),
                    trailing: selected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: _mintAccent,
                          )
                        : null,
                    onTap: () {
                      ref.read(appLanguageProvider.notifier).setLanguage(lang);
                      Navigator.of(sheetContext).pop();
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

  void _openFeedbackSheet() {
    final ctrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Feedback',
                style: TextStyle(
                  color: _inkDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ctrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'আপনার মতামত বা সমস্যার কথা লিখুন...',
                  filled: true,
                  fillColor: _pageBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('আপনার ফিডব্যাক সফলভাবে পাঠানো হয়েছে!'),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: _mintAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Submit Feedback',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openLevelSheet(UserProfileModel profile) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDE2EA),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'My Level (লেভেল প্রোগ্রেস)',
                style: TextStyle(
                  color: _inkDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2FE),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Wealth Level',
                            style: TextStyle(
                              color: Color(0xFF0369A1),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Lv.${profile.wealthLevel}',
                            style: const TextStyle(
                              color: Color(0xFF0C4A6E),
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCE7F3),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Charm Level',
                            style: TextStyle(
                              color: Color(0xFFBE185D),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Lv.${profile.charmLevel}',
                            style: const TextStyle(
                              color: Color(0xFF831843),
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = _buildProfile();
    final custom = ref.watch(profileCustomizationProvider);
    final strings = ref.watch(appStringsProvider);
    final currentLang = ref.watch(appLanguageProvider);
    final initials = profile.displayName.trim().isNotEmpty
        ? profile.displayName.trim()[0].toUpperCase()
        : 'F';

    return Scaffold(
      backgroundColor: _pageBg,
      body: Stack(
        children: [
          // Top Mint-Teal Gradient Backdrop (matching reference screenshot)
          Container(
            height: 290,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                stops: [0.0, 0.45, 1.0],
                colors: [
                  Color(0xFF2CE2AC),
                  Color(0xFFC5F7E6),
                  _pageBg,
                ],
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 108),
                  children: [
                    // 1. User Header Row (Avatar + Name + Copyable ID Pill + Chevron)
                    InkWell(
                      onTap: () => context.push(AppRoutes.profileDetail),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            // Circular Avatar (tap to pick photo)
                            GestureDetector(
                              onTap: _pickAvatarPhoto,
                              child: Container(
                                width: 68,
                                height: 68,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    width: 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.08),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: custom.avatarBytes != null
                                      ? Image.memory(
                                          custom.avatarBytes!,
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          color: const Color(0xFFE6FBF4),
                                          child: Center(
                                            child: Text(
                                              initials,
                                              style: const TextStyle(
                                                color: Color(0xFF0E9F6E),
                                                fontSize: 26,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Display Name + ID Pill
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: _inkDark,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  GestureDetector(
                                    onTap: () => _copyId(profile.numericId),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white
                                            .withValues(alpha: 0.82),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Text(
                                            'ID ',
                                            style: TextStyle(
                                              color: Color(0xFF14B8A6),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          Text(
                                            profile.numericId,
                                            style: const TextStyle(
                                              color: Color(0xFF475569),
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.copy_rounded,
                                            size: 13,
                                            color: Color(0xFF94A3B8),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const Icon(
                              Icons.chevron_right_rounded,
                              color: _inkDark,
                              size: 26,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // 2. 3-Column Stats Row: Followers | Following | Visitors
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: _CleanStatColumn(
                              value: '${profile.followersCount}',
                              label: 'Followers',
                            ),
                          ),
                          Expanded(
                            child: _CleanStatColumn(
                              value: '${profile.followingCount}',
                              label: 'Following',
                            ),
                          ),
                          Expanded(
                            child: _CleanStatColumn(
                              value: '${profile.visitorsCount}',
                              label: 'Visitors',
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 3. Main White Feature Card (11 Rows — Exact Order & Icons)
                    Container(
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: [
                          _MintMenuRow(
                            leading: const Icon(
                              Icons.account_balance_wallet_rounded,
                              color: Color(0xFF14C9A4),
                              size: 24,
                            ),
                            title: strings.t('wallet'),
                            onTap: () => context.push(AppRoutes.wallet),
                          ),
                          _MintMenuRow(
                            leading: const Icon(
                              Icons.monetization_on_rounded,
                              color: Color(0xFF22C55E),
                              size: 24,
                            ),
                            title: 'Earn Cash',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const DailyTasksScreen(),
                              ),
                            ),
                          ),
                          _MintMenuRow(
                            leading: Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF59E0B),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Text(
                                  'F',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                            title: 'Invite Friends',
                            trailingWidget: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('🎁', style: TextStyle(fontSize: 12)),
                                  SizedBox(width: 4),
                                  Text(
                                    'Earn Coins',
                                    style: TextStyle(
                                      color: Color(0xFFB45309),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            onTap: () => context.push(AppRoutes.inviteFriends),
                          ),
                          _MintMenuRow(
                            leading: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF1F2937),
                                    Color(0xFF111827),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(7),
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
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                            title: 'SVIP',
                            trailingText: 'Join Now',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const SvipScreen(),
                              ),
                            ),
                          ),
                          _MintMenuRow(
                            leading: const Icon(
                              Icons.savings_rounded,
                              color: Color(0xFFF59E0B),
                              size: 24,
                            ),
                            title: 'Gold Mine',
                            trailingText: 'Join Now',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const DailyTasksScreen(),
                              ),
                            ),
                          ),
                          _MintMenuRow(
                            leading: const Icon(
                              Icons.military_tech_rounded,
                              color: Color(0xFF3B82F6),
                              size: 24,
                            ),
                            title: 'Medal',
                            onTap: () => context.push(AppRoutes.store),
                          ),
                          _MintMenuRow(
                            leading: const Icon(
                              Icons.workspace_premium_rounded,
                              color: Color(0xFFF97316),
                              size: 24,
                            ),
                            title: 'Level',
                            trailingWidget: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3.5,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF0EA5E9),
                                    Color(0xFF0284C7),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: const Color(0xFFFDE047),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.shield_rounded,
                                    color: Color(0xFFFDE047),
                                    size: 13,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Lv.${profile.wealthLevel}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            onTap: () => _openLevelSheet(profile),
                          ),
                          _MintMenuRow(
                            leading: const Icon(
                              Icons.favorite_rounded,
                              color: Color(0xFFF43F5E),
                              size: 24,
                            ),
                            title: 'CP/Friend',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const CpFriendStarScreen(),
                              ),
                            ),
                          ),
                          _MintMenuRow(
                            leading: const Icon(
                              Icons.groups_rounded,
                              color: Color(0xFFF59E0B),
                              size: 24,
                            ),
                            title: 'Family',
                            trailingText: custom.familyName ?? 'Join Now',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const FamilyHonorScreen(),
                              ),
                            ),
                          ),
                          _MintMenuRow(
                            leading: const Icon(
                              Icons.shopping_bag_rounded,
                              color: Color(0xFF8B5CF6),
                              size: 24,
                            ),
                            title: strings.t('store'),
                            onTap: () => context.push(AppRoutes.store),
                          ),
                          _MintMenuRow(
                            leading: const Icon(
                              Icons.checkroom_rounded,
                              color: Color(0xFF38BDF8),
                              size: 24,
                            ),
                            title: 'My Items',
                            onTap: () => context.push(AppRoutes.myItems),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // 4. Bottom White Utility Card (Language / Feedback / Settings)
                    Container(
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: [
                          _MintMenuRow(
                            leading: const Icon(
                              Icons.language_rounded,
                              color: _inkDark,
                              size: 23,
                            ),
                            title: strings.t('language'),
                            trailingText: currentLang.nativeName,
                            onTap: _openLanguagePicker,
                          ),
                          _MintMenuRow(
                            leading: const Icon(
                              Icons.mail_outline_rounded,
                              color: _inkDark,
                              size: 23,
                            ),
                            title: 'Feedback',
                            onTap: _openFeedbackSheet,
                          ),
                          _MintMenuRow(
                            leading: const Icon(
                              Icons.settings_outlined,
                              color: _inkDark,
                              size: 23,
                            ),
                            title: strings.t('settings'),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const SettingsScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CleanStatColumn extends StatelessWidget {
  const _CleanStatColumn({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF1A1F2C),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF8C93A3),
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _MintMenuRow extends StatelessWidget {
  const _MintMenuRow({
    required this.leading,
    required this.title,
    required this.onTap,
    this.trailingText,
    this.trailingWidget,
  });

  final Widget leading;
  final String title;
  final VoidCallback onTap;
  final String? trailingText;
  final Widget? trailingWidget;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SizedBox(width: 28, child: Center(child: leading)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF1A1F2C),
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (trailingWidget != null) ...[
              trailingWidget!,
              const SizedBox(width: 6),
            ] else if (trailingText != null) ...[
              Text(
                trailingText!,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFFCBD5E1),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
