import 'package:flutter/services.dart';
import '../../tasks/presentation/daily_tasks_screen.dart';
import '../../svip/presentation/svip_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../settings/presentation/settings_screen.dart';
import '../domain/user_profile_model.dart';
import 'profile_customization_provider.dart';

/// Original FunMela Midnight-Aurora per-user Profile screen.
/// Supports custom photo upload, 17 languages, 7 country currencies,
/// equipped annual badges & entrance vehicles, and full profile editing.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  static const Color _pageBg = Color(0xFFF3F4FA);
  static const Color _cardBg = Colors.white;
  static const Color _inkDark = Color(0xFF171A2B);
  static const Color _inkMuted = Color(0xFF7B8196);

  bool _showCompletionBanner = true;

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
      displayName:
          custom.customDisplayName ?? authUser?.displayName ?? 'Prio Sarkar',
      username: authUser?.username ?? 'prio_voice',
      bio: custom.customBio ?? authUser?.bio ?? '',
      countryCode: currency.countryCode,
    );
  }

  Future<void> _pickCustomAvatar() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      ref.read(profileCustomizationProvider.notifier).setAvatarBytes(bytes);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('কাস্টম প্রোফাইল ছবি আপডেট হয়েছে!')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ছবি সিলেক্ট করা যায়নি। গ্যালারি পারমিশন চেক করুন।'),
          ),
        );
      }
    }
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
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'ভাষা নির্বাচন করুন (17 Languages)',
                style: TextStyle(
                  color: _inkDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: SupportedLanguages.all.length,
                itemBuilder: (context, index) {
                  final lang = SupportedLanguages.all[index];
                  final selected = lang.code == current.code;
                  return ListTile(
                    title: Text(
                      '${lang.nativeName} (${lang.name})',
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
                            color: AppColors.primary,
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

  void _openCurrencyPicker() {
    final current = ref.read(appCurrencyProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                'দেশ ও মুদ্রা (Country & Currency)',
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
                subtitle: Text(
                  curr.paymentMethods.join(' • '),
                  style: const TextStyle(color: _inkMuted, fontSize: 12),
                ),
                trailing: selected
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.primary,
                      )
                    : null,
                onTap: () {
                  ref.read(appCurrencyProvider.notifier).setCurrency(curr);
                  Navigator.of(sheetContext).pop();
                },
              );
            }),
          ],
        );
      },
    );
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

  void _openEditProfileSheet(UserProfileModel profile) {
    final strings = ref.read(appStringsProvider);
    final nameController = TextEditingController(text: profile.displayName);
    final bioController = TextEditingController(text: profile.bio);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.t('edit_profile'),
                style: const TextStyle(
                  color: _inkDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameController,
                style: const TextStyle(color: _inkDark),
                decoration: InputDecoration(
                  labelText: 'Display Name',
                  labelStyle: const TextStyle(color: _inkMuted),
                  filled: true,
                  fillColor: _pageBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bioController,
                maxLines: 2,
                style: const TextStyle(color: _inkDark),
                decoration: InputDecoration(
                  labelText: 'Bio',
                  hintText: '...',
                  labelStyle: const TextStyle(color: _inkMuted),
                  filled: true,
                  fillColor: _pageBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () {
                  ref
                      .read(profileCustomizationProvider.notifier)
                      .updateDetails(
                        displayName: nameController.text,
                        bio: bioController.text,
                      );
                  Navigator.of(sheetContext).pop();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  strings.t('save_btn'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showFeatureNotice(String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title — Coming soon'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'MV';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final profile = _buildProfile();
    final authState = ref.watch(authControllerProvider);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: _pageBg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: CustomScrollView(
            slivers: [
              // 1. Original FunMela Aurora Indigo-Cyan Curved Header
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.paddingOf(context).top + 10,
                    left: 16,
                    right: 16,
                    bottom: 24,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF14082E),
                        Color(0xFF2E1065),
                        Color(0xFF4C1D95),
                      ],
                    ),
                    border: const Border(
                      bottom: BorderSide(
                        color: Color(0xFFF59E0B),
                        width: 1.6,
                      ),
                    ),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(30),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF4C1D95).withValues(alpha: 0.45),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Top Bar Row
                      Row(
                        children: [
                          InkWell(
                            onTap: () => context.push(AppRoutes.friends),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  const Icon(
                                    Icons.person_add_alt_1_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  Positioned(
                                    right: -6,
                                    top: -6,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.accentPink,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: const Text(
                                        '3',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              strings.t('profile_title'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => _copyId(profile.numericId),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.share_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // User Identity Row inside Aurora Hero
                      Row(
                        children: [
                          InkWell(
                            onTap: _pickCustomAvatar,
                            borderRadius: BorderRadius.circular(40),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 72,
                                  height: 72,
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: ref
                                          .watch(profileCustomizationProvider)
                                          .equippedFrame
                                          .colors,
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    backgroundColor: const Color(0xFF23194D),
                                    backgroundImage: ref
                                                .watch(
                                                  profileCustomizationProvider,
                                                )
                                                .avatarBytes !=
                                            null
                                        ? MemoryImage(
                                            ref
                                                .watch(
                                                  profileCustomizationProvider,
                                                )
                                                .avatarBytes!,
                                          )
                                        : null,
                                    child: ref
                                                .watch(
                                                  profileCustomizationProvider,
                                                )
                                                .avatarBytes ==
                                            null
                                        ? Text(
                                            _initials(profile.displayName),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 24,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          )
                                        : null,
                                  ),
                                ),
                                Positioned(
                                  right: -2,
                                  bottom: -2,
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondary,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF150E36),
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_rounded,
                                      size: 12,
                                      color: Color(0xFF150E36),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: InkWell(
                              onTap: () => context.push(AppRoutes.profileDetail),
                              borderRadius: BorderRadius.circular(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.18,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          'ID ${profile.numericId}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => _copyId(profile.numericId),
                                        child: const Icon(
                                          Icons.copy_rounded,
                                          size: 14,
                                          color: Color(0xCCFFFFFF),
                                        ),
                                      ),
                                      Text(
                                        '@${profile.username}',
                                        style: const TextStyle(
                                          color: Color(0xCCFFFFFF),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      _AuroraLevelPill(
                                        label: ref
                                            .watch(profileCustomizationProvider)
                                            .equippedBadge
                                            .yearLabel,
                                        icon: ref
                                            .watch(profileCustomizationProvider)
                                            .equippedBadge
                                            .icon,
                                        color: const Color(0xFF7C4DFF),
                                      ),
                                      _AuroraLevelPill(
                                        label: ref
                                            .watch(profileCustomizationProvider)
                                            .equippedVehicle
                                            .category,
                                        icon: ref
                                            .watch(profileCustomizationProvider)
                                            .equippedVehicle
                                            .icon,
                                        color: const Color(0xFF00B8D9),
                                      ),
                                      const _BangladeshFlag(),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                context.push(AppRoutes.profileDetail),
                            icon: const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // 2. 4-Column Tinted Stats Card
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: _cardBg,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF171A2B).withValues(alpha: 0.05),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatTile(
                            value: '${profile.followingCount}',
                            label: strings.t('following_stat'),
                          ),
                        ),
                        Expanded(
                          child: _StatTile(
                            value: '${profile.followersCount}',
                            label: strings.t('followers_stat'),
                          ),
                        ),
                        Expanded(
                          child: _StatTile(
                            value: '${profile.likesCount}',
                            label: strings.t('likes_stat'),
                          ),
                        ),
                        Expanded(
                          child: _StatTile(
                            value: '${profile.visitorsCount}',
                            label: strings.t('visitors_stat'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Profile Completion Slim Banner
              if (_showCompletionBanner)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.12),
                            AppColors.secondary.withValues(alpha: 0.12),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${profile.completionPercent}% — ${strings.t('edit_profile')}',
                              style: const TextStyle(
                                color: _inkDark,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () => _openEditProfileSheet(profile),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            child: Text(
                              strings.t('complete_btn'),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () =>
                                setState(() => _showCompletionBanner = false),
                            child: const Padding(
                              padding: EdgeInsets.only(left: 6),
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: _inkMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // 4. Original 2x2 Quick-Hub Cards (Wallet, Moments, SVIP, Store)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _QuickHubCard(
                              title: strings.t('wallet'),
                              subtitle:
                                  '🪙 ${profile.beansBalance} • 💎 ${profile.diamondsBalance}',
                              icon: Icons.account_balance_wallet_rounded,
                              colors: const [
                                Color(0xFF7C4DFF),
                                Color(0xFF5B21B6),
                              ],
                              onTap: () => context.push(AppRoutes.wallet),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickHubCard(
                              title: strings.t('moments'),
                              subtitle: strings.t('go_to_posts'),
                              icon: Icons.auto_awesome_rounded,
                              colors: const [
                                Color(0xFF0EA5E9),
                                Color(0xFF0369A1),
                              ],
                              onTap: () => context.go(AppRoutes.moments),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _QuickHubCard(
                              title: 'SVIP',
                              subtitle: 'VIP+ 💎 ${profile.svipRechargeTarget}',
                              icon: Icons.workspace_premium_rounded,
                              colors: const [
                                Color(0xFFEC4899),
                                Color(0xFF9D174D),
                              ],
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const SvipScreen(),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickHubCard(
                              title: strings.t('store'),
                              subtitle: strings.t('store_sub'),
                              icon: Icons.storefront_rounded,
                              colors: const [
                                Color(0xFF10B981),
                                Color(0xFF047857),
                              ],
                              onTap: () => context.push(AppRoutes.store),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // 5. Grouped Social Features Card
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: _GroupedMenuCard(
                    children: [
                      _AuroraMenuRow(
                        icon: Icons.person_add_alt_1_rounded,
                        badgeBg: const Color(0xFFFFEDD5),
                        iconColor: const Color(0xFFEA580C),
                        title: 'Invite Friends (বন্ধু ইনভাইট)',
                        trailingText: '+200 💎',
                        onTap: () => context.push(AppRoutes.inviteFriends),
                      ),
                      _AuroraMenuRow(
                        icon: Icons.inventory_2_rounded,
                        badgeBg: const Color(0xFFFEF3C7),
                        iconColor: const Color(0xFFD97706),
                        title: 'My Items (আমার আইটেম)',
                        trailingText:
                            '${ref.watch(profileCustomizationProvider).ownedFrameIds.length + ref.watch(profileCustomizationProvider).ownedVehicleIds.length} টি',
                        onTap: () => context.push(AppRoutes.myItems),
                      ),
                      _AuroraMenuRow(
                        icon: Icons.military_tech_rounded,
                        badgeBg: const Color(0xFFEDE9FE),
                        iconColor: const Color(0xFF7C3AED),
                        title: strings.t('badges_and_rides'),
                        trailingText: ref
                            .watch(profileCustomizationProvider)
                            .equippedBadge
                            .yearLabel,
                        onTap: () => context.push(AppRoutes.store),
                      ),
                      _AuroraMenuRow(
                        icon: Icons.translate_rounded,
                        badgeBg: const Color(0xFFE0F2FE),
                        iconColor: const Color(0xFF0284C7),
                        title: strings.t('language'),
                        trailingText: ref.watch(appLanguageProvider).nativeName,
                        onTap: _openLanguagePicker,
                      ),
                      _AuroraMenuRow(
                        icon: Icons.currency_exchange_rounded,
                        badgeBg: const Color(0xFFDCFCE7),
                        iconColor: const Color(0xFF16A34A),
                        title: strings.t('currency'),
                        trailingText:
                            '${ref.watch(appCurrencyProvider).currencyCode} (${ref.watch(appCurrencyProvider).symbol})',
                        onTap: _openCurrencyPicker,
                      ),
                      _AuroraMenuRow(
                        icon: Icons.event_available_rounded,
                        badgeBg: const Color(0xFFFCE7F3),
                        iconColor: const Color(0xFFDB2777),
                        title: strings.t('daily_tasks'),
                        trailingText: strings.t('free_reward'),
                        showDivider: false,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const DailyTasksScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 6. Support, Settings & Sign Out Card
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                sliver: SliverToBoxAdapter(
                  child: _GroupedMenuCard(
                    children: [
                      _AuroraMenuRow(
                        icon: Icons.support_agent_rounded,
                        badgeBg: const Color(0xFFF1F5F9),
                        iconColor: const Color(0xFF475569),
                        title: strings.t('help_feedback'),
                        onTap: () =>
                            _showFeatureNotice(strings.t('help_feedback')),
                      ),
                      _AuroraMenuRow(
                        icon: Icons.tune_rounded,
                        badgeBg: const Color(0xFFF1F5F9),
                        iconColor: const Color(0xFF475569),
                        title: strings.t('settings'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SettingsScreen(),
                          ),
                        ),
                      ),
                      _AuroraMenuRow(
                        icon: Icons.logout_rounded,
                        badgeBg: const Color(0xFFFEE2E2),
                        iconColor: const Color(0xFFEF4444),
                        title: strings.t('sign_out'),
                        titleColor: const Color(0xFFEF4444),
                        showDivider: false,
                        onTap: authState.isLoading
                            ? null
                            : () async {
                                final signedOut = await ref
                                    .read(authControllerProvider.notifier)
                                    .signOut();
                                if (signedOut && context.mounted) {
                                  context.go(AppRoutes.login);
                                }
                              },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF171A2B),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF7B8196),
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _AuroraLevelPill extends StatelessWidget {
  const _AuroraLevelPill({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: Colors.white),
          const SizedBox(width: 3),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _BangladeshFlag extends StatelessWidget {
  const _BangladeshFlag();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 15,
      decoration: BoxDecoration(
        color: const Color(0xFF006A4E),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Center(
        child: Container(
          width: 7.5,
          height: 7.5,
          decoration: const BoxDecoration(
            color: Color(0xFFF42A41),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _QuickHubCard extends StatelessWidget {
  const _QuickHubCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFFDE68A).withValues(alpha: 0.55),
            width: 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.first.withValues(alpha: 0.32),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFFF3C4),
                    Color(0xFFF59E0B),
                    Color(0xFF92400E),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.3, -0.35),
                    colors: [
                      colors.first.withValues(alpha: 0.85),
                      const Color(0xFF1A0B3B),
                    ],
                  ),
                ),
                child: Icon(icon, color: const Color(0xFFFFE082), size: 20),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupedMenuCard extends StatelessWidget {
  const _GroupedMenuCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF171A2B).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }
}

class _AuroraMenuRow extends StatelessWidget {
  const _AuroraMenuRow({
    required this.icon,
    required this.badgeBg,
    required this.iconColor,
    required this.title,
    this.titleColor = const Color(0xFF171A2B),
    this.trailingText,
    this.showDivider = true,
    required this.onTap,
  });

  final IconData icon;
  final Color badgeBg;
  final Color iconColor;
  final String title;
  final Color titleColor;
  final String? trailingText;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-0.3, -0.35),
                      colors: [
                        Colors.white,
                        badgeBg,
                      ],
                    ),
                    border: Border.all(
                      color: iconColor.withValues(alpha: 0.35),
                      width: 1.3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: iconColor.withValues(alpha: 0.18),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: iconColor, size: 19),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (trailingText != null) ...[
                  Text(
                    trailingText!,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFC2C6D2),
                  size: 20,
                ),
              ],
            ),
          ),
          if (showDivider)
            const Padding(
              padding: EdgeInsets.only(left: 64),
              child: Divider(height: 1, color: Color(0xFFF0F1F6)),
            ),
        ],
      ),
    );
  }
}
