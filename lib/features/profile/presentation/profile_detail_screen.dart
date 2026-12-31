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
import '../../store/presentation/animated_store_previews.dart';
import '../../store/presentation/badge_detail_screen.dart';
import '../../store/presentation/medal_screen.dart';
import '../domain/user_profile_model.dart';
import 'profile_customization_provider.dart';
import 'profile_modify_screen.dart';
import 'widgets/profile_background_media.dart';
import 'widgets/profile_showcase_sections.dart';

/// Original Fun Star Full Profile Showcase Screen (`/profile/detail`).
/// Designed in Fun Star's Midnight-Aurora Indigo-Cyan aesthetic with:
/// Cover Photo picker, About Me, Family Club, CP Partner card, Close Friends (9/9),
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
          const SnackBar(content: Text('ব্যাকগ্রাউন্ড ছবি / GIF আপডেট হয়েছে!')),
        );
      }
    } catch (_) {}
  }

  Future<void> _pickCoverVideo() async {
    try {
      final picked = await ImagePicker().pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(seconds: 30),
      );
      if (picked == null) return;
      ref.read(profileCustomizationProvider.notifier).setCoverVideoPath(
            picked.path,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ব্যাকগ্রাউন্ড ভিডিও যুক্ত হয়েছে — অটোমেটিক প্লে হচ্ছে!'),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ভিডিও নির্বাচন করা যায়নি')),
        );
      }
    }
  }

  void _openBackgroundMediaPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD8DEE8),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Profile & Background Media',
                  style: TextStyle(
                    color: _inkDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEDE9FE),
                    child: Icon(Icons.videocam_rounded, color: Color(0xFF7C3AED)),
                  ),
                  title: const Text(
                    'Upload Background Video (Auto-Play)',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('গ্যালারি থেকে ভিডিও দিন — অটো প্লে হবে'),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    _pickCoverVideo();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFDCFCE7),
                    child: Icon(Icons.gif_box_rounded, color: Color(0xFF16A34A)),
                  ),
                  title: const Text(
                    'Upload Background Photo / Animated GIF',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('ছবি বা অ্যানিমেটেড GIF ব্যাকগ্রাউন্ড দিন'),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    _pickCoverPhoto();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE0F2FE),
                    child: Icon(Icons.person_pin_rounded, color: Color(0xFF0284C7)),
                  ),
                  title: const Text(
                    'Change Profile Picture',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('আপনার প্রোফাইল ছবি পরিবর্তন করুন'),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    _pickAvatarPhoto();
                  },
                ),
                const SizedBox(height: 10),
                const Text(
                  'Live Animated Themes',
                  style: TextStyle(
                    color: _inkMuted,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ('aurora', 'Aurora', const Color(0xFF7C3AED)),
                    ('galaxy', 'Galaxy', const Color(0xFF302B63)),
                    ('golden_rain', 'Royal Gold', const Color(0xFFD97706)),
                    ('neon_wave', 'Mint Neon', const Color(0xFF18D29B)),
                  ].map((item) {
                    return ActionChip(
                      backgroundColor: item.$3.withValues(alpha: 0.14),
                      label: Text(
                        item.$2,
                        style: TextStyle(
                          color: item.$3,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      onPressed: () {
                        ref
                            .read(profileCustomizationProvider.notifier)
                            .setAnimatedCoverTheme(item.$1);
                        Navigator.of(sheetCtx).pop();
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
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
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileModifyScreen(profile: profile),
      ),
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
                    // Full-bleed Auto-Playing Video / GIF / Photo / Animated Theme Background
                    Positioned.fill(
                      child: ProfileBackgroundMedia(
                        coverBytes: custom.coverBytes,
                        coverVideoPath: custom.coverVideoPath,
                        animatedTheme: custom.animatedCoverTheme,
                      ),
                    ),

                    // Hero Content Overlay
                    Padding(
                      padding: EdgeInsets.only(
                        top: MediaQuery.paddingOf(context).top + 10,
                        left: 18,
                        right: 18,
                        bottom: 34,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Navigation Row: Back + Picture (Video/GIF/Photo) + Edit
                          Row(
                            children: [
                              InkWell(
                                onTap: () => context.pop(),
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.35),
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
                                icon: Icons.photo_library_outlined,
                                label: 'Picture',
                                onTap: _openBackgroundMediaPicker,
                              ),
                              const SizedBox(width: 8),
                              _HeroActionChip(
                                icon: Icons.edit_outlined,
                                label: 'Edit',
                                onTap: () => _openEditBioSheet(profile),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Avatar Row (Animated 3D Frame + Optional CP Heart Crest & Partner)
                          Row(
                            children: [
                              GestureDetector(
                                onTap: _pickAvatarPhoto,
                                child: AnimatedAvatarFrameRing(
                                  frame: custom.equippedFrame,
                                  size: 86,
                                  avatarBytes: custom.avatarBytes,
                                  initials: _initials(profile.displayName),
                                ),
                              ),
                              if (custom.cpPartnerName != null &&
                                  custom.cpPartnerName!.isNotEmpty) ...[
                                const SizedBox(width: 12),
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF22C55E),
                                        Color(0xFFF59E0B),
                                      ],
                                    ),
                                    border: Border.all(
                                      color: const Color(0xFFFDE047),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF22C55E)
                                            .withValues(alpha: 0.45),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                  child: const Center(
                                    child: Text(
                                      '💚1',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  width: 68,
                                  height: 68,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white70,
                                      width: 2,
                                    ),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFEC4899),
                                        Color(0xFF7C3AED),
                                      ],
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      _initials(custom.cpPartnerName!),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Name + Gender/Age Pill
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
                                    shadows: [
                                      Shadow(
                                        color: Colors.black54,
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Builder(
                                builder: (_) {
                                  final isGirl = custom.gender == 'Girl' ||
                                      custom.gender == 'Female';
                                  final age = custom.birthDate != null
                                      ? (DateTime.now().year -
                                              custom.birthDate!.year)
                                          .clamp(13, 99)
                                      : 24;
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isGirl
                                          ? const Color(0xFFEC4899)
                                          : const Color(0xFF38BDF8),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${isGirl ? '♀' : '♂'} $age',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),

                          const SizedBox(height: 3),

                          // Username
                          Text(
                            '@${profile.username}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 6),

                          // Family Name Badge directly ABOVE the ID
                          if (custom.familyName != null &&
                              custom.familyName!.trim().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3.5,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFF59E0B),
                                      Color(0xFFD97706),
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
                                      Icons.groups_rounded,
                                      color: Colors.white,
                                      size: 13,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      'Family: ${custom.familyName}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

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
                                    color: Color(0xEEFFFFFF),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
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

                          // Badges Row: SVIP (if active) + Level Crest + Active Badge + BD Flag
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (custom.svipLevel > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF1F2937),
                                        Color(0xFF0F172A),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: const Color(0xFFF59E0B),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Text(
                                    '👑 SVIP ${custom.svipLevel}',
                                    style: const TextStyle(
                                      color: Color(0xFFFDE047),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              _SmallGlassBadge(
                                icon: Icons.shield_rounded,
                                label: 'Lv.${profile.wealthLevel}',
                                color: const Color(0xFF0284C7),
                              ),
                              _SmallGlassBadge(
                                icon: custom.equippedBadge.icon,
                                label: custom.equippedBadge.yearLabel,
                                color: const Color(0xFF92400E),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: Colors.white24),
                                ),
                                child: Text(
                                  '${(custom.countryCode ?? profile.countryCode) == 'IN' ? '🇮🇳' : (custom.countryCode ?? profile.countryCode) == 'PK' ? '🇵🇰' : '🇧🇩'} ${custom.countryCode ?? profile.countryCode}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Active 3D Medal / Badge Showcase Row (Matching Reference)
                          SizedBox(
                            height: 54,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                custom.equippedBadge,
                                ...BadgesAndVehiclesCatalog.badges
                                    .where((b) =>
                                        b.isUnlockedByDefault &&
                                        b.id != custom.equippedBadge.id)
                                    .take(5),
                              ].map((badge) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: GestureDetector(
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            BadgeDetailScreen(badge: badge),
                                      ),
                                    ),
                                    child: Metallic3dBadgeCrest(
                                      badge: badge,
                                      size: 50,
                                      isColored: true,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // 4-Column Frosted Glass Stats Bar: Followers | Following | Visitors | Likes
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.16),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _HeroStatColumn(
                                    value: '${profile.followersCount}',
                                    label: 'Followers',
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 22,
                                  color: Colors.white24,
                                ),
                                Expanded(
                                  child: _HeroStatColumn(
                                    value: '${profile.followingCount}',
                                    label: 'Following',
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 22,
                                  color: Colors.white24,
                                ),
                                Expanded(
                                  child: _HeroStatColumn(
                                    value: '${profile.visitorsCount}',
                                    label: 'Visitors',
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 22,
                                  color: Colors.white24,
                                ),
                                Expanded(
                                  child: _HeroStatColumn(
                                    value: '${profile.likesCount}',
                                    label: 'Likes',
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
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
                  sliver: SliverToBoxAdapter(
                    child: ProfileShowcaseSections(
                      profile: profile,
                      custom: custom,
                      onEditBio: () => _openEditBioSheet(profile),
                      onOpenFamily: _openFamilyPicker,
                      onOpenCp: _openCpInviteSheet,
                      onOpenFriends: () => context.push(AppRoutes.friends),
                      onTapFriendCard: _openInviteCloseFriendSheet,
                      onAddPhoto: _addAlbumPhoto,
                      onOpenVehicle: () => context.push(AppRoutes.store),
                      onOpenFrame: _openFramePicker,
                      onOpenMedal: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MedalScreen(),
                        ),
                      ),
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
          const SizedBox(height: 4),
          SizedBox(
            width: 24,
            height: 6,
            child: selected
                ? CustomPaint(painter: _MintSmilePainter())
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _MintSmilePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2DD4BF)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(2, 1)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + 2,
        size.width - 2,
        1,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

