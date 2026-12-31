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
import '../../store/presentation/medal_screen.dart';
import '../../svip/presentation/svip_screen.dart';
import '../../tasks/presentation/daily_tasks_screen.dart';
import '../domain/user_profile_model.dart';
import 'profile_customization_provider.dart';

/// Fun Star Profile Screen matching the dark emerald-aurora & glowing gold luxury design:
/// Emerald aurora background with gold sparkles & gold/blue bottom wave,
/// gold-glow avatar + white name + cyan-bordered ID pill + chevron,
/// 3-column stats row with vertical hairlines (Followers | Following | Visitors),
/// 9-item gold-bordered dark navy card, and 3-item gold-bordered utility card.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  static const Color _bgDeep = Color(0xFF03111A);
  static const Color _cardSurface = Color(0xEB0B172B);
  static const Color _goldBright = Color(0xFFFFD863);
  static const Color _goldGlow = Color(0xFFF5B82E);
  static const Color _cyanAccent = Color(0xFF28E7D8);
  static const Color _textWhite = Color(0xFFF8FAFC);
  static const Color _textMuted = Color(0xFFCBD5E1);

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
          custom.customDisplayName ?? authUser?.displayName ?? 'Fun Star User',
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('ছবি নির্বাচন করা যায়নি')));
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
      backgroundColor: const Color(0xFF0C182D),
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
                  color: _textWhite,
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
                        color: _textWhite,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      lang.region,
                      style: const TextStyle(color: _textMuted, fontSize: 12),
                    ),
                    trailing: selected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: _goldBright,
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
      backgroundColor: const Color(0xFF0C182D),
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
                  color: _textWhite,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ctrl,
                maxLines: 3,
                style: const TextStyle(color: _textWhite),
                decoration: InputDecoration(
                  hintText: 'আপনার মতামত বা সমস্যার কথা লিখুন...',
                  hintStyle: TextStyle(
                    color: _textMuted.withValues(alpha: 0.7),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF13233F),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: _goldBright.withValues(alpha: 0.4),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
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
                  backgroundColor: _goldBright,
                  foregroundColor: const Color(0xFF14110A),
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
      backgroundColor: const Color(0xFF0C182D),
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
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'My Level (লেভেল প্রোগ্রেস)',
                style: TextStyle(
                  color: _textWhite,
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
                        color: const Color(0xFF102A49),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF38BDF8)
                              .withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Wealth Level',
                            style: TextStyle(
                              color: Color(0xFF7DD3FC),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Lv.${profile.wealthLevel}',
                            style: const TextStyle(
                              color: _textWhite,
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
                        color: const Color(0xFF2D1635),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFF472B6)
                              .withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Charm Level',
                            style: TextStyle(
                              color: Color(0xFFF9A8D4),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Lv.${profile.charmLevel}',
                            style: const TextStyle(
                              color: _textWhite,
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _bgDeep,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Full-bleed dark emerald aurora + golden sparkles + gold/blue bottom wave
            Image.asset(
              'assets/images/ui/profile_luxury_bg.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, _, _) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      Color(0xFF063D38),
                      Color(0xFF041A23),
                      Color(0xFF030E18),
                    ],
                  ),
                ),
              ),
            ),

            // Subtle dark vignette for crisp readability of header & cards
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.28, 0.82, 1.0],
                    colors: [
                      Colors.black.withValues(alpha: 0.14),
                      const Color(0xFF03111A).withValues(alpha: 0.35),
                      const Color(0xFF03111A).withValues(alpha: 0.28),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                    children: [
                      // 1. User Header Row (Gold-Glow Avatar + White Name + Cyan ID Pill + Chevron)
                      InkWell(
                        onTap: () => context.push(AppRoutes.profileDetail),
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              // Circular Avatar with Golden Glow Ring (tap to pick photo)
                              GestureDetector(
                                onTap: _pickAvatarPhoto,
                                child: Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFF0E2133),
                                    border: Border.all(
                                      color: _goldBright,
                                      width: 2.6,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _goldGlow.withValues(
                                          alpha: 0.62,
                                        ),
                                        blurRadius: 16,
                                        spreadRadius: 1.5,
                                      ),
                                      BoxShadow(
                                        color: _goldBright.withValues(
                                          alpha: 0.32,
                                        ),
                                        blurRadius: 6,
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
                                            decoration: const BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: [
                                                  Color(0xFF134E4A),
                                                  Color(0xFF0B253A),
                                                ],
                                              ),
                                            ),
                                            child: Center(
                                              child: Text(
                                                initials,
                                                style: const TextStyle(
                                                  color: _goldBright,
                                                  fontSize: 27,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),

                              // Display Name + Cyan-Bordered Glass ID Pill
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      profile.displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: _textWhite,
                                        fontSize: 21,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.1,
                                      ),
                                    ),
                                    const SizedBox(height: 7),
                                    GestureDetector(
                                      onTap: () => _copyId(profile.numericId),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 4.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF06252E)
                                              .withValues(alpha: 0.78),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: _cyanAccent.withValues(
                                              alpha: 0.65,
                                            ),
                                            width: 1.1,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: _cyanAccent.withValues(
                                                alpha: 0.18,
                                              ),
                                              blurRadius: 8,
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Text(
                                              'ID ',
                                              style: TextStyle(
                                                color: _cyanAccent,
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            Text(
                                              profile.numericId,
                                              style: const TextStyle(
                                                color: _textWhite,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.2,
                                              ),
                                            ),
                                            const SizedBox(width: 7),
                                            Icon(
                                              Icons.copy_rounded,
                                              size: 13.5,
                                              color: _textMuted.withValues(
                                                alpha: 0.85,
                                              ),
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
                                color: _textWhite,
                                size: 26,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 2. 3-Column Stats Row with Vertical Dividers: Followers | Following | Visitors
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: _LuxuryStatColumn(
                                value: '${profile.followersCount}',
                                label: 'Followers',
                              ),
                            ),
                            _buildStatDivider(),
                            Expanded(
                              flex: 3,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 14),
                                child: _LuxuryStatColumn(
                                  value: '${profile.followingCount}',
                                  label: 'Following',
                                ),
                              ),
                            ),
                            _buildStatDivider(),
                            Expanded(
                              flex: 3,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 14),
                                child: _LuxuryStatColumn(
                                  value: '${profile.visitorsCount}',
                                  label: 'Visitors',
                                ),
                              ),
                            ),
                            const Spacer(flex: 2),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 3. Main Gold-Bordered Dark Navy Feature Card (9 Rows)
                      _LuxuryGoldCard(
                        surfaceColor: _cardSurface,
                        borderColor: _goldBright,
                        glowColor: _goldGlow,
                        children: [
                          _LuxuryMenuRow(
                            leading: const _GlowingIcon(
                              icon: Icons.account_balance_wallet_rounded,
                              colors: [Color(0xFF3BF0FF), Color(0xFF0EA5E9)],
                              glowColor: Color(0xFF22D3EE),
                            ),
                            title: strings.t('wallet'),
                            onTap: () => context.push(AppRoutes.wallet),
                          ),
                          _LuxuryMenuRow(
                            leading: const _GlowingIcon(
                              icon: Icons.monetization_on_rounded,
                              colors: [Color(0xFF34F585), Color(0xFF16A34A)],
                              glowColor: Color(0xFF22C55E),
                            ),
                            title: 'Earn Cash',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const DailyTasksScreen(),
                              ),
                            ),
                          ),
                          _LuxuryMenuRow(
                            leading: const _GlowingIcon(
                              icon: Icons.group_rounded,
                              colors: [Color(0xFFFFD84D), Color(0xFFF59E0B)],
                              glowColor: Color(0xFFFBBF24),
                            ),
                            title: 'Invite Friends',
                            trailingWidget: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFFE559),
                                    Color(0xFFF5B718),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFF5B82E)
                                        .withValues(alpha: 0.38),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('🎁', style: TextStyle(fontSize: 12.5)),
                                  SizedBox(width: 5),
                                  Text(
                                    'Earn Coins',
                                    style: TextStyle(
                                      color: Color(0xFF1F1605),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            onTap: () => context.push(AppRoutes.inviteFriends),
                          ),
                          _LuxuryMenuRow(
                            leading: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A1220),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _goldBright,
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _goldGlow.withValues(alpha: 0.45),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Text(
                                  'S',
                                  style: TextStyle(
                                    color: _goldBright,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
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
                          _LuxuryMenuRow(
                            leading: const _GlowingIcon(
                              icon: Icons.military_tech_rounded,
                              colors: [Color(0xFF56CCFF), Color(0xFF2563EB)],
                              glowColor: Color(0xFF38BDF8),
                            ),
                            title: 'Medal',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const MedalScreen(),
                              ),
                            ),
                          ),
                          _LuxuryMenuRow(
                            leading: const _GlowingIcon(
                              icon: Icons.verified_user_rounded,
                              colors: [Color(0xFFFFC13B), Color(0xFFF97316)],
                              glowColor: Color(0xFFFB923C),
                              overlayStar: true,
                            ),
                            title: 'Level',
                            trailingWidget: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 4.5,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF258BFF),
                                    Color(0xFF1D64E8),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: const Color(0xFF67D7FF),
                                  width: 1.1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF258BFF)
                                        .withValues(alpha: 0.45),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.favorite_rounded,
                                    color: _goldBright,
                                    size: 13,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Lv.${profile.wealthLevel}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            onTap: () => _openLevelSheet(profile),
                          ),
                          _LuxuryMenuRow(
                            leading: const _GlowingIcon(
                              icon: Icons.favorite_rounded,
                              colors: [Color(0xFFFF6296), Color(0xFFE11D48)],
                              glowColor: Color(0xFFF43F5E),
                            ),
                            title: 'Couple Stars',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const CpFriendStarScreen(),
                              ),
                            ),
                          ),
                          _LuxuryMenuRow(
                            leading: const _GlowingIcon(
                              icon: Icons.groups_rounded,
                              colors: [Color(0xFFFFDF5D), Color(0xFFF59E0B)],
                              glowColor: Color(0xFFFBBF24),
                            ),
                            title: 'Family Honor',
                            trailingText: custom.familyName ?? 'Join Now',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const FamilyHonorScreen(),
                              ),
                            ),
                          ),
                          _LuxuryMenuRow(
                            leading: const _GlowingIcon(
                              icon: Icons.shopping_bag_rounded,
                              colors: [Color(0xFFB37BFF), Color(0xFF7C3AED)],
                              glowColor: Color(0xFF8B5CF6),
                            ),
                            title: strings.t('store'),
                            showDivider: false,
                            onTap: () => context.push(AppRoutes.store),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // 4. Bottom Gold-Bordered Utility Card (Language / Feedback / Settings)
                      _LuxuryGoldCard(
                        surfaceColor: _cardSurface,
                        borderColor: _goldBright,
                        glowColor: _goldGlow,
                        children: [
                          _LuxuryMenuRow(
                            leading: const Icon(
                              Icons.language_rounded,
                              color: _textWhite,
                              size: 24,
                            ),
                            title: strings.t('language'),
                            trailingText: currentLang.nativeName,
                            trailingTextColor: _textWhite,
                            onTap: _openLanguagePicker,
                          ),
                          _LuxuryMenuRow(
                            leading: const Icon(
                              Icons.mail_outline_rounded,
                              color: _textWhite,
                              size: 24,
                            ),
                            title: 'Feedback',
                            onTap: _openFeedbackSheet,
                          ),
                          _LuxuryMenuRow(
                            leading: const Icon(
                              Icons.settings_rounded,
                              color: _textWhite,
                              size: 24,
                            ),
                            title: strings.t('settings'),
                            showDivider: false,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const SettingsScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 36,
      color: Colors.white.withValues(alpha: 0.25),
    );
  }
}

class _LuxuryGoldCard extends StatelessWidget {
  const _LuxuryGoldCard({
    required this.surfaceColor,
    required this.borderColor,
    required this.glowColor,
    required this.children,
  });

  final Color surfaceColor;
  final Color borderColor;
  final Color glowColor;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.36),
            blurRadius: 16,
            spreadRadius: 0.5,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.5),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(children: children),
        ),
      ),
    );
  }
}

class _LuxuryStatColumn extends StatelessWidget {
  const _LuxuryStatColumn({required this.value, required this.label});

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
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _GlowingIcon extends StatelessWidget {
  const _GlowingIcon({
    required this.icon,
    required this.colors,
    required this.glowColor,
    this.overlayStar = false,
  });

  final IconData icon;
  final List<Color> colors;
  final Color glowColor;
  final bool overlayStar;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.35),
            blurRadius: 10,
            spreadRadius: -1,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ).createShader(bounds),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          if (overlayStar)
            const Icon(Icons.star_rounded, color: Colors.white, size: 13),
        ],
      ),
    );
  }
}

class _LuxuryMenuRow extends StatelessWidget {
  const _LuxuryMenuRow({
    required this.leading,
    required this.title,
    required this.onTap,
    this.trailingText,
    this.trailingTextColor,
    this.trailingWidget,
    this.showDivider = true,
  });

  final Widget leading;
  final String title;
  final VoidCallback onTap;
  final String? trailingText;
  final Color? trailingTextColor;
  final Widget? trailingWidget;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          splashColor: const Color(0xFFFFD863).withValues(alpha: 0.10),
          highlightColor: Colors.white.withValues(alpha: 0.05),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                SizedBox(width: 30, child: Center(child: leading)),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFF8FAFC),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
                if (trailingWidget != null) ...[
                  trailingWidget!,
                  const SizedBox(width: 8),
                ] else if (trailingText != null) ...[
                  Text(
                    trailingText!,
                    style: TextStyle(
                      color:
                          trailingTextColor ??
                          Colors.white.withValues(alpha: 0.85),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white.withValues(alpha: 0.9),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 0.7,
            thickness: 0.7,
            indent: 18,
            endIndent: 18,
            color: Colors.white.withValues(alpha: 0.09),
          ),
      ],
    );
  }
}
