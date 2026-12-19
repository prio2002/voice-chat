import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/user_profile_model.dart';

/// 4Fun-inspired per-user Profile screen with Bengali labels, numeric ID,
/// stats row, wealth/charm levels, Bangladesh flag, wallet, SVIP, and menus.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  static const Color _pageBg = Color(0xFFF4F5F9);
  static const Color _cardBg = Colors.white;
  static const Color _inkDark = Color(0xFF1E2230);
  static const Color _inkMuted = Color(0xFF8A8F9E);
  static const Color _goldIcon = Color(0xFFE59536);
  static const Color _dividerColor = Color(0xFFEEEFF4);

  bool _showCompletionBanner = true;
  String? _editedName;
  String? _editedBio;

  UserProfileModel _buildProfile() {
    final authUser = ref.watch(authControllerProvider).user;
    final userId = authUser?.id ?? 'default-user-66099951';
    final numericId = authUser != null
        ? UserProfileModel.numericIdFromUserId(authUser.id)
        : '66099951';

    return UserProfileModel(
      userId: userId,
      numericId: numericId,
      displayName: _editedName ?? authUser?.displayName ?? 'Prio Sarkar',
      username: authUser?.username ?? 'prio_voice',
      bio: _editedBio ?? authUser?.bio ?? '',
      countryCode: 'BD',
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
    final nameController = TextEditingController(text: profile.displayName);
    final bioController = TextEditingController(text: profile.bio);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
              const Text(
                'প্রোফাইল সম্পাদনা করুন',
                style: TextStyle(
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
                  labelText: 'নাম (Display Name)',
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
                  labelText: 'বায়ো (Bio)',
                  hintText: 'আপনার সম্পর্কে কিছু লিখুন...',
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
                  setState(() {
                    if (nameController.text.trim().isNotEmpty) {
                      _editedName = nameController.text.trim();
                    }
                    _editedBio = bioController.text.trim();
                  });
                  Navigator.of(sheetContext).pop();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: _goldIcon,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'সেভ করুন',
                  style: TextStyle(fontWeight: FontWeight.w700),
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
        content: Text('$title — শীঘ্রই আসছে'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = _buildProfile();
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: _pageBg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: CustomScrollView(
            slivers: [
              // 1. Royal Red Banner + Floating Completion Card
              SliverToBoxAdapter(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.only(
                        top: MediaQuery.paddingOf(context).top + 10,
                        left: 16,
                        right: 16,
                        bottom: _showCompletionBanner ? 52 : 20,
                      ),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF7B0C18),
                            Color(0xFFC1202F),
                            Color(0xFF8F1222),
                          ],
                        ),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => context.go(AppRoutes.friends),
                            borderRadius: BorderRadius.circular(20),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Icon(
                                    Icons.person_add_alt_1_outlined,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                Positioned(
                                  right: -2,
                                  top: -2,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF9800),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1,
                                      ),
                                    ),
                                    child: const Text(
                                      '3',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Expanded(
                            child: Text(
                              'আমি',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _copyId(profile.numericId),
                            icon: const Icon(
                              Icons.share_outlined,
                              color: Colors.white,
                              size: 22,
                            ),
                            tooltip: 'Share Profile',
                          ),
                        ],
                      ),
                    ),
                    if (_showCompletionBanner)
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: -24,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: _cardBg.withValues(alpha: 0.96),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'আপনি ${profile.completionPercent}% প্রোফাইল ইনফরমেশন কমপ্লিট করেছেন',
                                  style: const TextStyle(
                                    color: _inkDark,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                onPressed: () => _openEditProfileSheet(profile),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: _goldIcon,
                                  side: const BorderSide(color: _goldIcon),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                                child: const Text(
                                  'পূরণ করো',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () {
                                  setState(() => _showCompletionBanner = false);
                                },
                                child: const Padding(
                                  padding: EdgeInsets.all(4),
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
                  ],
                ),
              ),

              // 2. Identity + Numeric ID + 4 Stats + Level & Flag Badges
              SliverToBoxAdapter(
                child: Container(
                  color: _cardBg,
                  padding: EdgeInsets.fromLTRB(
                    18,
                    _showCompletionBanner ? 40 : 18,
                    18,
                    18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar + Name + Edit Subtitle + Chevron
                      InkWell(
                        onTap: () => _openEditProfileSheet(profile),
                        borderRadius: BorderRadius.circular(14),
                        child: Row(
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFF3B352),
                                    Color(0xFFF9D796),
                                  ],
                                ),
                              ),
                              child: const Icon(
                                Icons.person_rounded,
                                size: 46,
                                color: Color(0xFFFFF4DC),
                              ),
                            ),
                            const SizedBox(width: 14),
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
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'আপনার প্রোফাইল দেখুন বা সম্পাদনা করুন',
                                    style: TextStyle(
                                      color: _inkMuted,
                                      fontSize: 13,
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
                      const SizedBox(height: 12),

                      // ID Shield + Numeric ID + Copy + @username
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFB5BAC6), Color(0xFF7D8494)],
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'ID',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Text(
                            profile.numericId,
                            style: const TextStyle(
                              color: _inkMuted,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          InkWell(
                            onTap: () => _copyId(profile.numericId),
                            child: const Icon(
                              Icons.copy_rounded,
                              size: 15,
                              color: _inkMuted,
                            ),
                          ),
                          Text(
                            '• @${profile.username}',
                            style: const TextStyle(
                              color: _inkMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // 4-Column Stats Row
                      Row(
                        children: [
                          Expanded(
                            child: _StatColumn(
                              value: '${profile.followingCount}',
                              label: 'অনুগামী',
                            ),
                          ),
                          _verticalDivider(),
                          Expanded(
                            child: _StatColumn(
                              value: '${profile.followersCount}',
                              label: 'অনুসরণকারী',
                            ),
                          ),
                          _verticalDivider(),
                          Expanded(
                            child: _StatColumn(
                              value: '${profile.likesCount}',
                              label: 'লাইক',
                            ),
                          ),
                          _verticalDivider(),
                          Expanded(
                            child: _StatColumn(
                              value: '${profile.visitorsCount}',
                              label: 'ভিজিটর',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Wealth Level + Charm Level + Bangladesh Flag
                      Row(
                        children: [
                          _LevelPill(
                            label: 'Lv.${profile.wealthLevel}',
                            icon: Icons.change_history_rounded,
                            bgColor: const Color(0xFF6B707B),
                            badgeColor: const Color(0xFF3E424B),
                          ),
                          const SizedBox(width: 8),
                          _LevelPill(
                            label: 'Lv.${profile.charmLevel}',
                            icon: Icons.star_rounded,
                            bgColor: const Color(0xFF9EA5B2),
                            badgeColor: const Color(0xFF7D8594),
                          ),
                          const SizedBox(width: 8),
                          const _BangladeshFlag(),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 10)),

              // 3. Moments Section
              SliverToBoxAdapter(
                child: _MenuSection(
                  children: [
                    _ProfileMenuRow(
                      icon: Icons.explore_outlined,
                      iconColor: _goldIcon,
                      title: 'মুহূর্ত',
                      trailing: const Text(
                        'পোস্টে চলুন',
                        style: TextStyle(color: _inkMuted, fontSize: 13),
                      ),
                      onTap: () => _showFeatureNotice('মুহূর্ত'),
                    ),
                  ],
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 10)),

              // 4. Wallet, Badges, Nobility, SVIP, CP, Club, Store, Level, Daily Tasks
              SliverToBoxAdapter(
                child: _MenuSection(
                  children: [
                    _ProfileMenuRow(
                      icon: Icons.account_balance_wallet_outlined,
                      iconColor: _goldIcon,
                      title: 'ওয়ালেট',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.monetization_on_rounded,
                            size: 16,
                            color: Color(0xFFF5A623),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${profile.beansBalance}',
                            style: const TextStyle(
                              color: _inkDark,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.diamond_rounded,
                            size: 16,
                            color: Color(0xFF9B51E0),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${profile.diamondsBalance}',
                            style: const TextStyle(
                              color: _inkDark,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      onTap: () => context.push(AppRoutes.wallet),
                    ),
                    _ProfileMenuRow(
                      icon: Icons.workspace_premium_outlined,
                      iconColor: _goldIcon,
                      title: 'ব্যাজ',
                      onTap: () => _showFeatureNotice('ব্যাজ'),
                    ),
                    _ProfileMenuRow(
                      icon: Icons.military_tech_outlined,
                      iconColor: _goldIcon,
                      title: 'আভিজাত্য',
                      onTap: () => _showFeatureNotice('আভিজাত্য'),
                    ),
                    _ProfileMenuRow(
                      icon: Icons.verified_outlined,
                      iconColor: _goldIcon,
                      title: 'SVIP',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFF4D4F),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'VIP+ পেতে 💎 ${profile.svipRechargeTarget} রিচার্জ করুন',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _goldIcon,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      onTap: () => _showFeatureNotice('SVIP'),
                    ),
                    _ProfileMenuRow(
                      icon: Icons.favorite_border_rounded,
                      iconColor: _goldIcon,
                      title: 'সিপি',
                      onTap: () => _showFeatureNotice('সিপি'),
                    ),
                    _ProfileMenuRow(
                      icon: Icons.shield_outlined,
                      iconColor: _goldIcon,
                      title: 'ক্লাব',
                      onTap: () => _showFeatureNotice('ক্লাব'),
                    ),
                    _ProfileMenuRow(
                      icon: Icons.storefront_outlined,
                      iconColor: _goldIcon,
                      title: 'দোকান',
                      onTap: () => _showFeatureNotice('দোকান'),
                    ),
                    _ProfileMenuRow(
                      icon: Icons.diamond_outlined,
                      iconColor: _goldIcon,
                      title: 'লেভেল',
                      onTap: () => _showFeatureNotice('লেভেল'),
                    ),
                    _ProfileMenuRow(
                      icon: Icons.calendar_today_outlined,
                      iconColor: _goldIcon,
                      title: 'দৈনিক টাস্ক',
                      trailing: const Text(
                        'বিনামূল্যে বিনিময় পুরস্কার',
                        style: TextStyle(
                          color: _goldIcon,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      showDivider: false,
                      onTap: () => _showFeatureNotice('দৈনিক টাস্ক'),
                    ),
                  ],
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 10)),

              // 5. Help & Feedback, Settings, Sign Out
              SliverToBoxAdapter(
                child: _MenuSection(
                  children: [
                    _ProfileMenuRow(
                      icon: Icons.help_outline_rounded,
                      iconColor: _inkMuted,
                      title: 'সাহায্য এবং প্রতিক্রিয়া',
                      onTap: () => _showFeatureNotice('সাহায্য এবং প্রতিক্রিয়া'),
                    ),
                    _ProfileMenuRow(
                      icon: Icons.settings_outlined,
                      iconColor: _inkMuted,
                      title: 'সেটিংস',
                      onTap: () => _openEditProfileSheet(profile),
                    ),
                    _ProfileMenuRow(
                      icon: Icons.logout_rounded,
                      iconColor: const Color(0xFFEF4444),
                      title: 'Sign Out',
                      titleColor: const Color(0xFFEF4444),
                      showDivider: false,
                      trailing: authState.isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : null,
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

              const SliverToBoxAdapter(child: SizedBox(height: 28)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 28,
      color: _dividerColor,
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF1E2230),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF8A8F9E),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _LevelPill extends StatelessWidget {
  const _LevelPill({
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.badgeColor,
  });

  final String label;
  final IconData icon;
  final Color bgColor;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(right: 8, top: 2, bottom: 2, left: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: badgeColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 11, color: Colors.white),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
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
      width: 24,
      height: 16,
      decoration: BoxDecoration(
        color: const Color(0xFF006A4E),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Center(
        child: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: Color(0xFFF42A41),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: Column(children: children),
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.titleColor = const Color(0xFF1E2230),
    this.trailing,
    this.showDivider = true,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final Color titleColor;
  final Widget? trailing;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            child: Row(
              children: [
                Icon(icon, color: iconColor, size: 22),
                const SizedBox(width: 14),
                Text(
                  title,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 10),
                if (trailing != null) ...[
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: trailing,
                    ),
                  ),
                ] else
                  const Spacer(),
                const SizedBox(width: 6),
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
              padding: EdgeInsets.only(left: 54),
              child: Divider(height: 1, color: Color(0xFFEEEFF4)),
            ),
        ],
      ),
    );
  }
}
