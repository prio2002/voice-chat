import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/data/test_users_registry.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/user_profile_model.dart';
import 'profile_customization_provider.dart';

/// Original Fun Star Full Profile Showcase Screen (`/profile/detail`).
/// Designed in Fun Star's Midnight-Aurora Indigo-Cyan aesthetic with:
/// Cover Photo picker, About Me, Family Club, CP Partner card, Close Friends (0/9),
/// Photo Album upload, Entrance Vehicle, Avatar Frames, Honor Medals, and Gift Wall.
class ProfileDetailScreen extends ConsumerStatefulWidget {
  const ProfileDetailScreen({super.key});

  @override
  ConsumerState<ProfileDetailScreen> createState() =>
      _ProfileDetailScreenState();
}

class _ProfileDetailScreenState extends ConsumerState<ProfileDetailScreen> {
  static const Color _inkDark = Color(0xFF171A2B);
  static const Color _inkMuted = Color(0xFF7B8196);
  static const Color _softBg = Color(0xFFF3F4FA);

  int _selectedSectionTab = 0; // 0 = Profile, 1 = Moments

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

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'MV';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _pickCoverPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      ref.read(profileCustomizationProvider.notifier).setCoverBytes(bytes);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cover photo updated!')),
        );
      }
    } catch (_) {}
  }

  Future<void> _pickAvatarPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      ref.read(profileCustomizationProvider.notifier).setAvatarBytes(bytes);
    } catch (_) {}
  }

  Future<void> _addAlbumPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 720,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      ref.read(profileCustomizationProvider.notifier).addAlbumPhoto(bytes);
    } catch (_) {}
  }

  void _openEditBioSheet(UserProfileModel profile) {
    final nameCtrl = TextEditingController(text: profile.displayName);
    final bioCtrl = TextEditingController(text: profile.bio);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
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
                'Edit Profile & About Me',
                style: TextStyle(
                  color: _inkDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                style: const TextStyle(color: _inkDark),
                decoration: InputDecoration(
                  labelText: 'Display Name',
                  filled: true,
                  fillColor: _softBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bioCtrl,
                maxLines: 3,
                style: const TextStyle(color: _inkDark),
                decoration: InputDecoration(
                  labelText: 'About Me',
                  hintText: 'Tell friends about yourself...',
                  filled: true,
                  fillColor: _softBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  ref.read(profileCustomizationProvider.notifier).updateDetails(
                        displayName: nameCtrl.text,
                        bio: bioCtrl.text,
                      );
                  Navigator.of(sheetContext).pop();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(46),
                ),
                child: const Text('Save Changes'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openFamilyPicker() {
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Create or Join a Family',
                style: TextStyle(
                  color: _inkDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Family Name',
                  hintText: 'Enter your family name',
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  final fam = controller.text.trim();
                  if (fam.isNotEmpty) {
                    ref
                        .read(profileCustomizationProvider.notifier)
                        .setFamily(fam);
                  }
                  Navigator.of(sheetContext).pop();
                },
                child: const Text('Save Family'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openCpInviteSheet() {
    final currentUserId = ref.read(authControllerProvider).user?.id;
    final candidates = TestUsersRegistry.accounts
        .where((acc) => acc.user.id != currentUserId)
        .map((acc) => acc.user.displayName)
        .toList();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Invite CP Partner',
                  style: TextStyle(
                    color: _inkDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ...candidates.map(
                (name) => ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFCE7F3),
                    child: Icon(
                      Icons.favorite_rounded,
                      color: AppColors.accentPink,
                    ),
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(
                      color: _inkDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.add_circle_outline_rounded,
                    color: AppColors.accentPink,
                  ),
                  onTap: () {
                    ref
                        .read(profileCustomizationProvider.notifier)
                        .setCpPartner(name);
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  void _openInviteCloseFriendSheet() {
    final currentUserId = ref.read(authControllerProvider).user?.id;
    final candidates = TestUsersRegistry.accounts
        .where((acc) => acc.user.id != currentUserId)
        .map((acc) => acc.user.displayName)
        .toList();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Add Close Friend',
                  style: TextStyle(
                    color: _inkDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ...candidates.map(
                (name) => ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFE0F2FE),
                    child: Text(
                      name[0],
                      style: const TextStyle(
                        color: Color(0xFF0284C7),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(
                      color: _inkDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.person_add_alt_1_rounded,
                    color: AppColors.primary,
                  ),
                  onTap: () {
                    ref
                        .read(profileCustomizationProvider.notifier)
                        .addCloseFriend(name);
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  void _openFramePicker() {
    final currentId = ref.read(profileCustomizationProvider).equippedFrameId;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Choose Avatar Frame',
                  style: TextStyle(
                    color: _inkDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ...AvatarFramesCatalog.all.map((frame) {
                final selected = frame.id == currentId;
                return ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: frame.colors),
                    ),
                    child: const CircleAvatar(
                      backgroundColor: Color(0xFF18113A),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                  title: Text(
                    frame.name,
                    style: const TextStyle(
                      color: _inkDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    frame.priceDiamonds == 0
                        ? 'Free'
                        : '💎 ${frame.priceDiamonds}',
                    style: const TextStyle(color: _inkMuted, fontSize: 12),
                  ),
                  trailing: selected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primary,
                        )
                      : const Text(
                          'Equip',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                  onTap: () {
                    ref
                        .read(profileCustomizationProvider.notifier)
                        .equipFrame(frame.id);
                    Navigator.of(sheetContext).pop();
                  },
                );
              }),
              const SizedBox(height: 12),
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

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: CustomScrollView(
            slivers: [
              // 1. Immersive Aurora Cover Hero with Picture & Edit Controls
              SliverToBoxAdapter(
                child: Stack(
                  children: [
                    // Cover Backdrop
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.only(
                        top: MediaQuery.paddingOf(context).top + 10,
                        left: 18,
                        right: 18,
                        bottom: 34,
                      ),
                      decoration: BoxDecoration(
                        gradient: custom.coverBytes == null
                            ? const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF140D33),
                                  Color(0xFF3A1C8C),
                                  Color(0xFF0B6E8C),
                                ],
                              )
                            : null,
                        image: custom.coverBytes != null
                            ? DecorationImage(
                                image: MemoryImage(custom.coverBytes!),
                                fit: BoxFit.cover,
                                colorFilter: ColorFilter.mode(
                                  const Color(0xFF140D33)
                                      .withValues(alpha: 0.58),
                                  BlendMode.darken,
                                ),
                              )
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Navigation Row: Back + Picture + Edit
                          Row(
                            children: [
                              InkWell(
                                onTap: () => context.pop(),
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.chevron_left_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              _HeroActionChip(
                                icon: Icons.photo_outlined,
                                label: 'Picture',
                                onTap: _pickCoverPhoto,
                              ),
                              const SizedBox(width: 8),
                              _HeroActionChip(
                                icon: Icons.edit_outlined,
                                label: 'Edit',
                                onTap: () => _openEditBioSheet(profile),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // Avatar with Equipped Frame
                          InkWell(
                            onTap: _pickAvatarPhoto,
                            borderRadius: BorderRadius.circular(48),
                            child: Container(
                              width: 82,
                              height: 82,
                              padding: const EdgeInsets.all(3.5),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: custom.equippedFrame.colors,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: custom.equippedFrame.colors.first
                                        .withValues(alpha: 0.45),
                                    blurRadius: 16,
                                  ),
                                ],
                              ),
                              child: CircleAvatar(
                                backgroundColor: const Color(0xFF281B5B),
                                backgroundImage: custom.avatarBytes != null
                                    ? MemoryImage(custom.avatarBytes!)
                                    : null,
                                child: custom.avatarBytes == null
                                    ? Text(
                                        _initials(profile.displayName),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 28,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Name + Gender Badge
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  profile.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF00D4FF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.verified_rounded,
                                  color: Color(0xFF140D33),
                                  size: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),

                          // ID + Copy Icon
                          InkWell(
                            onTap: () {
                              Clipboard.setData(
                                ClipboardData(text: profile.numericId),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('ID ${profile.numericId} copied'),
                                ),
                              );
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'ID: ${profile.numericId}',
                                  style: const TextStyle(
                                    color: Color(0xDDFFFFFF),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.copy_rounded,
                                  color: Color(0xCCFFFFFF),
                                  size: 14,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Badges Row: Level + Equipped Year Badge + Country Pill
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _SmallGlassBadge(
                                icon: Icons.shield_rounded,
                                label: 'Lv.${profile.wealthLevel}',
                                color: const Color(0xFF7C4DFF),
                              ),
                              _SmallGlassBadge(
                                icon: custom.equippedBadge.icon,
                                label: custom.equippedBadge.yearLabel,
                                color: const Color(0xFF00B8D9),
                              ),
                              _SmallGlassBadge(
                                icon: Icons.public_rounded,
                                label: profile.countryCode,
                                color: const Color(0xFF10B981),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // 3-Column Frosted Glass Stats Bar
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _HeroStatColumn(
                                    value: '${profile.followersCount}',
                                    label: strings.t('followers_stat'),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 24,
                                  color: Colors.white24,
                                ),
                                Expanded(
                                  child: _HeroStatColumn(
                                    value: '${profile.followingCount}',
                                    label: strings.t('following_stat'),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 24,
                                  color: Colors.white24,
                                ),
                                Expanded(
                                  child: _HeroStatColumn(
                                    value: '${profile.visitorsCount}',
                                    label: strings.t('visitors_stat'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Rounded White Sheet Cap
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Profile / Moments Sub-Tab Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                  child: Row(
                    children: [
                      _SectionTab(
                        label: 'Profile',
                        selected: _selectedSectionTab == 0,
                        onTap: () => setState(() => _selectedSectionTab = 0),
                      ),
                      const SizedBox(width: 24),
                      _SectionTab(
                        label: strings.t('moments'),
                        selected: _selectedSectionTab == 1,
                        onTap: () => setState(() => _selectedSectionTab = 1),
                      ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(
                child: Divider(height: 1, color: Color(0xFFEEEFF4)),
              ),

              // 3. Showcase Body
              if (_selectedSectionTab == 1)
                SliverPadding(
                  padding: const EdgeInsets.all(24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 48,
                          color: AppColors.primary,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Share your voice & photo moments with friends!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _inkMuted, fontSize: 14),
                        ),
                        const SizedBox(height: 14),
                        FilledButton(
                          onPressed: () => context.go(AppRoutes.moments),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(strings.t('go_to_posts')),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 40),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- About Me ---
                        const _SectionTitle(title: 'About Me'),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: () => _openEditBioSheet(profile),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: _softBg,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: profile.bio.isEmpty
                                  ? MainAxisAlignment.center
                                  : MainAxisAlignment.spaceBetween,
                              children: [
                                if (profile.bio.isEmpty) ...[
                                  const Icon(
                                    Icons.edit_rounded,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'Edit Bio',
                                    style: TextStyle(
                                      color: _inkMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ] else ...[
                                  Expanded(
                                    child: Text(
                                      profile.bio,
                                      style: const TextStyle(
                                        color: _inkDark,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.edit_rounded,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),

                        // --- Family ---
                        _SectionTitle(
                          title: 'Family',
                          actionLabel:
                              custom.familyName == null ? 'Join >' : 'Change >',
                          onActionTap: _openFamilyPicker,
                        ),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: _openFamilyPicker,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 18,
                            ),
                            decoration: BoxDecoration(
                              color: _softBg,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: custom.familyName == null
                                ? const Text(
                                    'Not in a Family yet — Tap to join a Club',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: _inkMuted,
                                      fontSize: 13.5,
                                    ),
                                  )
                                : Row(
                                    children: [
                                      const CircleAvatar(
                                        backgroundColor: AppColors.primary,
                                        child: Icon(
                                          Icons.groups_rounded,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          custom.familyName!,
                                          style: const TextStyle(
                                            color: _inkDark,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: _inkMuted,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 22),

                        // --- CP (Aurora Partner Showcase Card) ---
                        _SectionTitle(
                          title: 'CP',
                          actionLabel: 'CP Center >',
                          onActionTap: _openCpInviteSheet,
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 18,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF6D28D9),
                                Color(0xFFEC4899),
                                Color(0xFFF43F5E),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFEC4899)
                                    .withValues(alpha: 0.28),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  CircleAvatar(
                                    radius: 28,
                                    backgroundColor: const Color(0xFF281B5B),
                                    backgroundImage: custom.avatarBytes != null
                                        ? MemoryImage(custom.avatarBytes!)
                                        : null,
                                    child: custom.avatarBytes == null
                                        ? Text(
                                            _initials(profile.displayName),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          )
                                        : null,
                                  ),
                                  const SizedBox(height: 6),
                                  SizedBox(
                                    width: 88,
                                    child: Text(
                                      profile.displayName,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.favorite_rounded,
                                      color: Color(0xFFFFE042),
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'CP Lv.1',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              InkWell(
                                onTap: _openCpInviteSheet,
                                child: Column(
                                  children: [
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white
                                            .withValues(alpha: 0.16),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1.8,
                                        ),
                                      ),
                                      child: Icon(
                                        custom.cpPartnerName == null
                                            ? Icons.add_rounded
                                            : Icons.favorite_rounded,
                                        color: Colors.white,
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    SizedBox(
                                      width: 88,
                                      child: Text(
                                        custom.cpPartnerName ?? 'Invite CP',
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // --- Close Friends (0/9) ---
                        _SectionTitle(
                          title: 'Friend (${custom.closeFriends.length}/9)',
                          actionLabel: 'Friend Center >',
                          onActionTap: () => context.push(AppRoutes.friends),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 118,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              // Invite Slot Card
                              InkWell(
                                onTap: _openInviteCloseFriendSheet,
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  width: 96,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        AppColors.primary
                                            .withValues(alpha: 0.14),
                                        AppColors.secondary
                                            .withValues(alpha: 0.18),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CircleAvatar(
                                        radius: 22,
                                        backgroundColor: Colors.white,
                                        child: Icon(
                                          Icons.add_rounded,
                                          color: AppColors.primary,
                                          size: 24,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Invite',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              ...custom.closeFriends.map(
                                (friend) => Container(
                                  width: 96,
                                  margin: const EdgeInsets.only(left: 10),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: _softBg,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CircleAvatar(
                                        radius: 22,
                                        backgroundColor: AppColors.primary,
                                        child: Text(
                                          friend[0].toUpperCase(),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        friend,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: _inkDark,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // --- Photos Album ---
                        const _SectionTitle(title: 'Photos'),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 88,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              InkWell(
                                onTap: _addAlbumPhoto,
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  width: 88,
                                  height: 88,
                                  decoration: BoxDecoration(
                                    color: _softBg,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.add_photo_alternate_rounded,
                                    color: AppColors.primary,
                                    size: 28,
                                  ),
                                ),
                              ),
                              ...custom.albumPhotos.map(
                                (bytes) => Container(
                                  width: 88,
                                  height: 88,
                                  margin: const EdgeInsets.only(left: 10),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.memory(
                                      bytes,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // --- Vehicle Showcase ---
                        const _SectionTitle(title: 'Vehicle'),
                        const SizedBox(height: 10),
                        _ShowcaseItemCard(
                          icon: custom.equippedVehicle.icon,
                          colors: custom.equippedVehicle.colors,
                          title: custom.equippedVehicle.name,
                          subtitle: custom.equippedVehicle.category,
                          actionLabel: '+ Buy / Change',
                          onTap: () => context.push(AppRoutes.store),
                        ),
                        const SizedBox(height: 18),

                        // --- Frame Showcase ---
                        const _SectionTitle(title: 'Frame'),
                        const SizedBox(height: 10),
                        _ShowcaseItemCard(
                          icon: Icons.filter_tilt_shift_rounded,
                          colors: custom.equippedFrame.colors,
                          title: custom.equippedFrame.name,
                          subtitle: 'Avatar Frame',
                          actionLabel: '+ Equip',
                          onTap: _openFramePicker,
                        ),
                        const SizedBox(height: 18),

                        // --- Medal / Year Badges Showcase ---
                        _SectionTitle(
                          title: 'Medal',
                          actionLabel: 'More >',
                          onActionTap: () => context.push(AppRoutes.store),
                        ),
                        const SizedBox(height: 10),
                        _ShowcaseItemCard(
                          icon: custom.equippedBadge.icon,
                          colors: custom.equippedBadge.colors,
                          title: custom.equippedBadge.title,
                          subtitle: 'Year ${custom.equippedBadge.yearLabel}',
                          actionLabel: '+ Get',
                          onTap: () => context.push(AppRoutes.store),
                        ),
                        const SizedBox(height: 22),

                        // --- Gift Wall ---
                        const _SectionTitle(title: 'Gift'),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 22,
                          ),
                          decoration: BoxDecoration(
                            color: _softBg,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Column(
                            children: [
                              Icon(
                                Icons.card_giftcard_rounded,
                                color: Color(0xFFB0B5C4),
                                size: 32,
                              ),
                              SizedBox(height: 6),
                              Text(
                                'No gifts received yet — Join voice rooms to collect gifts!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _inkMuted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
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

class _HeroActionChip extends StatelessWidget {
  const _HeroActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 15),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallGlassBadge extends StatelessWidget {
  const _SmallGlassBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 12),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStatColumn extends StatelessWidget {
  const _HeroStatColumn({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.82),
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SectionTab extends StatelessWidget {
  const _SectionTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: selected
                  ? const Color(0xFF171A2B)
                  : const Color(0xFF8A8F9E),
              fontSize: 16,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: 24,
            height: 3.5,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    this.actionLabel,
    this.onActionTap,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF171A2B),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (actionLabel != null && onActionTap != null)
          InkWell(
            onTap: onActionTap,
            child: Text(
              actionLabel!,
              style: const TextStyle(
                color: Color(0xFF7B8196),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

class _ShowcaseItemCard extends StatelessWidget {
  const _ShowcaseItemCard({
    required this.icon,
    required this.colors,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
  });

  final IconData icon;
  final List<Color> colors;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4FA),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF171A2B),
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF7B8196),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              actionLabel,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
