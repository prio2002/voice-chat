import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../core/config/demo_showcase_config.dart';
import '../../domain/user_profile_model.dart';
import '../profile_customization_provider.dart';

/// Exact reference-matched Profile Detail body sections:
/// About Me, Golden Family Card, Pink Sparkle CP Card, 9-Card Purple/Blue Friend Grid,
/// Photos box, 4-column Vehicle/Frame/Medal star grids, and 16-item Gift Wall.
class ProfileShowcaseSections extends StatelessWidget {
  const ProfileShowcaseSections({
    super.key,
    required this.profile,
    required this.custom,
    required this.onEditBio,
    required this.onOpenFamily,
    required this.onOpenCp,
    required this.onOpenFriends,
    required this.onTapFriendCard,
    required this.onAddPhoto,
    required this.onOpenVehicle,
    required this.onOpenFrame,
    required this.onOpenMedal,
  });

  final UserProfileModel profile;
  final ProfileCustomizationState custom;
  final VoidCallback onEditBio;
  final VoidCallback onOpenFamily;
  final VoidCallback onOpenCp;
  final VoidCallback onOpenFriends;
  final VoidCallback onTapFriendCard;
  final VoidCallback onAddPhoto;
  final VoidCallback onOpenVehicle;
  final VoidCallback onOpenFrame;
  final VoidCallback onOpenMedal;

  static const Color _inkDark = Color(0xFF181C28);
  static const Color _inkMuted = Color(0xFF8B90A0);

  @override
  Widget build(BuildContext context) {
    final friends = _buildFriendList();
    final familyDisplayName = custom.familyName ?? 'ROYAL 👑';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. About Me (clean plain bio text on white background)
        const _SectionHeading(title: 'About Me'),
        const SizedBox(height: 8),
        InkWell(
          onTap: onEditBio,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              profile.bio.trim().isNotEmpty
                  ? profile.bio
                  : 'Tap to add your bio...',
              style: TextStyle(
                color: profile.bio.trim().isNotEmpty
                    ? const Color(0xFF374151)
                    : _inkMuted,
                fontSize: 13.5,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // 2. Family (Golden Cream Luxury Card)
        const _SectionHeading(title: 'Family'),
        const SizedBox(height: 10),
        _GoldenFamilyCard(
          familyName: familyDisplayName,
          avatarBytes: custom.avatarBytes,
          onTap: onOpenFamily,
        ),
        const SizedBox(height: 20),

        // 3. CP (Pink/Magenta Sparkle Banner Card)
        _SectionHeading(
          title: 'CP',
          actionLabel: 'CP Center >',
          onActionTap: onOpenCp,
        ),
        const SizedBox(height: 10),
        _SparkleCpCard(
          userName: profile.displayName,
          userAvatarBytes: custom.avatarBytes,
          partnerName: custom.cpPartnerName ?? '💎 RIYA...',
          onTap: onOpenCp,
        ),
        const SizedBox(height: 20),

        // 4. Friend (9/9) — 3x3 Purple & Sky-Blue Gradient Grid
        _SectionHeading(
          title: 'Friend',
          countSuffix: ' (${friends.length}/9)',
          actionLabel: 'Friend Center >',
          onActionTap: onOpenFriends,
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: friends.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.72,
          ),
          itemBuilder: (context, index) => _FriendLevelCard(
            friend: friends[index],
            onTap: onTapFriendCard,
          ),
        ),
        const SizedBox(height: 20),

        // 5. Photos
        const _SectionHeading(title: 'Photos'),
        const SizedBox(height: 10),
        _PhotosSection(
          photos: custom.albumPhotos,
          onAddPhoto: onAddPhoto,
        ),
        const SizedBox(height: 20),

        // 6. Vehicle (4-column star grid, 3 vehicles)
        const _SectionHeading(title: 'Vehicle'),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: _kDemoVehicles.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.86,
          ),
          itemBuilder: (context, index) => _VehicleGridTile(
            item: _kDemoVehicles[index],
            onTap: onOpenVehicle,
          ),
        ),
        const SizedBox(height: 20),

        // 7. Frame (4-column star grid, 6 ornate avatar frames)
        const _SectionHeading(title: 'Frame'),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: _kDemoFrames.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 12,
            childAspectRatio: 0.86,
          ),
          itemBuilder: (context, index) => _FrameGridTile(
            item: _kDemoFrames[index],
            onTap: onOpenFrame,
          ),
        ),
        const SizedBox(height: 20),

        // 8. Medal (4-column star grid, 23 3D honor medals)
        const _SectionHeading(title: 'Medal'),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: _kDemoMedals.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 12,
            childAspectRatio: 0.82,
          ),
          itemBuilder: (context, index) => _MedalGridTile(
            item: _kDemoMedals[index],
            onTap: onOpenMedal,
          ),
        ),
        const SizedBox(height: 20),

        // 9. Gift (4-column grid, 16 received gifts with quantities)
        const _SectionHeading(title: 'Gift'),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: _kDemoGifts.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 14,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (context, index) => _GiftGridTile(
            item: _kDemoGifts[index],
          ),
        ),
      ],
    );
  }

  List<_DemoFriendEntry> _buildFriendList() {
    if (!kEnableShowcaseDemoData && custom.closeFriends.isEmpty) {
      return const [];
    }
    final list = List<_DemoFriendEntry>.from(_kDemoFriends);
    for (int i = 0; i < custom.closeFriends.length && i < list.length; i++) {
      list[i] = _DemoFriendEntry(
        level: list[i].level,
        name: custom.closeFriends[i],
        days: list[i].days,
        avatarAsset: list[i].avatarAsset,
        isPurple: list[i].isPurple,
      );
    }
    return list;
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    this.countSuffix,
    this.actionLabel,
    this.onActionTap,
  });

  final String title;
  final String? countSuffix;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: RichText(
            text: TextSpan(
              text: title,
              style: const TextStyle(
                color: ProfileShowcaseSections._inkDark,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
              children: [
                if (countSuffix != null)
                  TextSpan(
                    text: countSuffix,
                    style: const TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (actionLabel != null && onActionTap != null)
          InkWell(
            onTap: onActionTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              child: Text(
                actionLabel!,
                style: const TextStyle(
                  color: Color(0xFF9CA3AF),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Golden luxury Family banner card matching the reference screenshot.
class _GoldenFamilyCard extends StatelessWidget {
  const _GoldenFamilyCard({
    required this.familyName,
    required this.avatarBytes,
    required this.onTap,
  });

  final String familyName;
  final Uint8List? avatarBytes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFFFFF7DA),
              Color(0xFFFFEAB0),
              Color(0xFFFFDC85),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFF6C967),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Ornate Gold-Framed Family Avatar + Lv.16 ribbon
            SizedBox(
              width: 60,
              height: 62,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFB45309)],
                      ),
                      border: Border.all(
                        color: const Color(0xFFFFF3B0),
                        width: 2,
                      ),
                    ),
                    padding: const EdgeInsets.all(2.5),
                    child: ClipOval(
                      child: avatarBytes != null
                          ? Image.memory(avatarBytes!, fit: BoxFit.cover)
                          : Image.asset(
                              'assets/images/moments/moment_mehedi.jpg',
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF991B1B), Color(0xFFDC2626)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFFDE047),
                          width: 1,
                        ),
                      ),
                      child: const Text(
                        'Lv.16',
                        style: TextStyle(
                          color: Color(0xFFFEF08A),
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nameplate crest + Leader badge
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF991B1B),
                                Color(0xFFD97706),
                                Color(0xFF991B1B),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFFDE047),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            familyName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFFFBEB),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFCD34D),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.workspace_premium_rounded,
                              size: 12,
                              color: Color(0xFF92400E),
                            ),
                            SizedBox(width: 2),
                            Text(
                              'Leader',
                              style: TextStyle(
                                color: Color(0xFF92400E),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Lv.16 >   No.99+ >
                  const Row(
                    children: [
                      Icon(
                        Icons.home_rounded,
                        size: 13,
                        color: Color(0xFFB45309),
                      ),
                      SizedBox(width: 3),
                      Text(
                        'Lv.16 >',
                        style: TextStyle(
                          color: Color(0xFF78350F),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 12),
                      Icon(
                        Icons.military_tech_rounded,
                        size: 14,
                        color: Color(0xFFD97706),
                      ),
                      SizedBox(width: 2),
                      Text(
                        'No.99+ >',
                        style: TextStyle(
                          color: Color(0xFF78350F),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Family ID + member count
                  const Row(
                    children: [
                      Text(
                        'Family ID:91124401',
                        style: TextStyle(
                          color: Color(0xFF92400E),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: 12),
                      Icon(
                        Icons.groups_rounded,
                        size: 13,
                        color: Color(0xFF92400E),
                      ),
                      SizedBox(width: 3),
                      Text(
                        '14/1800',
                        style: TextStyle(
                          color: Color(0xFF92400E),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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

/// Pink/Magenta Sparkle CP Card matching the reference screenshot.
class _SparkleCpCard extends StatelessWidget {
  const _SparkleCpCard({
    required this.userName,
    required this.userAvatarBytes,
    required this.partnerName,
    required this.onTap,
  });

  final String userName;
  final Uint8List? userAvatarBytes;
  final String partnerName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 118,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF472D0),
              Color(0xFFE866F7),
              Color(0xFFC056F5),
              Color(0xFFEC4899),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFEC4899).withValues(alpha: 0.24),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Soft sparkle overlays
            Positioned(
              left: 14,
              top: 10,
              child: Icon(
                Icons.auto_awesome,
                size: 16,
                color: Colors.white.withValues(alpha: 0.45),
              ),
            ),
            Positioned(
              right: 16,
              bottom: 12,
              child: Icon(
                Icons.auto_awesome,
                size: 18,
                color: Colors.white.withValues(alpha: 0.45),
              ),
            ),
            Positioned(
              left: 104,
              bottom: 18,
              child: Icon(
                Icons.favorite,
                size: 12,
                color: Colors.white.withValues(alpha: 0.28),
              ),
            ),
            // Top center "Lv.3" pill
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.78),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(10),
                  ),
                ),
                child: const Text(
                  'Lv.3',
                  style: TextStyle(
                    color: Color(0xFF7E22CE),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            // Main 3-column CP row
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
              child: Row(
                children: [
                  // Left: Current user
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: ClipOval(
                            child: userAvatarBytes != null
                                ? Image.memory(
                                    userAvatarBytes!,
                                    fit: BoxFit.cover,
                                  )
                                : Image.asset(
                                    'assets/images/moments/moment_rafi.jpg',
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Center: Golden-winged crystal heart crest + "95 Days"
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.workspace_premium_rounded,
                              size: 54,
                              color: Color(0xFFFDE047),
                            ),
                            Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF38BDF8),
                                    Color(0xFF1D4ED8),
                                  ],
                                ),
                              ),
                              child: const Center(
                                child: Text(
                                  '3',
                                  style: TextStyle(
                                    color: Color(0xFFFFFBEB),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          '95 Days',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Right: CP Partner
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/moments/moment_nadia.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          partnerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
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

class _DemoFriendEntry {
  const _DemoFriendEntry({
    required this.level,
    required this.name,
    required this.days,
    required this.avatarAsset,
    required this.isPurple,
  });

  final int level;
  final String name;
  final int days;
  final String avatarAsset;
  final bool isPurple;
}

const List<_DemoFriendEntry> _kDemoFriends = [
  _DemoFriendEntry(
    level: 6,
    name: 'VIP Ar...',
    days: 689,
    avatarAsset: 'assets/images/moments/moment_mehedi.jpg',
    isPurple: true,
  ),
  _DemoFriendEntry(
    level: 6,
    name: '💎 RE...',
    days: 431,
    avatarAsset: 'assets/images/moments/moment_tanvir.jpg',
    isPurple: true,
  ),
  _DemoFriendEntry(
    level: 5,
    name: 'May...',
    days: 392,
    avatarAsset: 'assets/images/moments/moment_sadia.jpg',
    isPurple: true,
  ),
  _DemoFriendEntry(
    level: 5,
    name: 'JAMIRBO...',
    days: 332,
    avatarAsset: 'assets/images/moments/moment_rafi.jpg',
    isPurple: true,
  ),
  _DemoFriendEntry(
    level: 5,
    name: 'Saddam',
    days: 319,
    avatarAsset: 'assets/images/rooms/gaming.jpg',
    isPurple: true,
  ),
  _DemoFriendEntry(
    level: 4,
    name: '💎 RIY...',
    days: 238,
    avatarAsset: 'assets/images/moments/moment_nadia.jpg',
    isPurple: false,
  ),
  _DemoFriendEntry(
    level: 2,
    name: '@Rah...',
    days: 218,
    avatarAsset: 'assets/images/rooms/music.jpg',
    isPurple: false,
  ),
  _DemoFriendEntry(
    level: 2,
    name: 'Akash',
    days: 206,
    avatarAsset: 'assets/images/rooms/adda.jpg',
    isPurple: false,
  ),
  _DemoFriendEntry(
    level: 2,
    name: 'Good girl😊',
    days: 140,
    avatarAsset: 'assets/images/rooms/butterfly.jpg',
    isPurple: false,
  ),
];

class _FriendLevelCard extends StatelessWidget {
  const _FriendLevelCard({required this.friend, required this.onTap});

  final _DemoFriendEntry friend;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = friend.isPurple
        ? const [Color(0xFFC084FC), Color(0xFF9333EA), Color(0xFF7E22CE)]
        : const [Color(0xFF7DD3FC), Color(0xFF38BDF8), Color(0xFF0EA5E9)];

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Lv.${friend.level}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.85),
                  width: 1.8,
                ),
              ),
              child: ClipOval(
                child: Image.asset(friend.avatarAsset, fit: BoxFit.cover),
              ),
            ),
            Text(
              friend.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 11,
                  color: friend.isPurple
                      ? const Color(0xFFFDE047)
                      : const Color(0xFFFFEDD5),
                ),
                const SizedBox(width: 2),
                Text(
                  '${friend.days} days',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotosSection extends StatelessWidget {
  const _PhotosSection({
    required this.photos,
    required this.onAddPhoto,
  });

  final List<Uint8List> photos;
  final VoidCallback onAddPhoto;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) {
      return InkWell(
        onTap: onAddPhoto,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: double.infinity,
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F6F8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            'No photo yet',
            style: TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 82,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ...photos.map(
            (bytes) => Container(
              width: 82,
              height: 82,
              margin: const EdgeInsets.only(right: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.memory(bytes, fit: BoxFit.cover),
              ),
            ),
          ),
          InkWell(
            onTap: onAddPhoto,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F6F8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.add_photo_alternate_rounded,
                color: Color(0xFF9CA3AF),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        stars,
        (_) => const Icon(
          Icons.star_rounded,
          size: 11.5,
          color: Color(0xFFF59E0B),
        ),
      ),
    );
  }
}

class _DemoVehicleItem {
  const _DemoVehicleItem({
    required this.icon,
    required this.bgColors,
    required this.accentColor,
    required this.stars,
  });

  final IconData icon;
  final List<Color> bgColors;
  final Color accentColor;
  final int stars;
}

const List<_DemoVehicleItem> _kDemoVehicles = [
  _DemoVehicleItem(
    icon: Icons.favorite_rounded,
    bgColors: [Color(0xFFFCE7F3), Color(0xFFFBCFE8)],
    accentColor: Color(0xFFEC4899),
    stars: 3,
  ),
  _DemoVehicleItem(
    icon: Icons.directions_car_filled_rounded,
    bgColors: [Color(0xFFEDE9FE), Color(0xFFDDD6FE)],
    accentColor: Color(0xFF7C3AED),
    stars: 2,
  ),
  _DemoVehicleItem(
    icon: Icons.sports_motorsports_rounded,
    bgColors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
    accentColor: Color(0xFFD97706),
    stars: 1,
  ),
];

class _VehicleGridTile extends StatelessWidget {
  const _VehicleGridTile({required this.item, required this.onTap});

  final _DemoVehicleItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: item.bgColors,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: item.accentColor.withValues(alpha: 0.25),
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    item.icon,
                    size: 36,
                    color: item.accentColor,
                  ),
                  Positioned(
                    top: 4,
                    child: Icon(
                      Icons.workspace_premium_rounded,
                      size: 13,
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          _StarRow(stars: item.stars),
        ],
      ),
    );
  }
}

class _DemoFrameItem {
  const _DemoFrameItem({
    required this.ringColors,
    required this.gemColor,
    required this.stars,
  });

  final List<Color> ringColors;
  final Color gemColor;
  final int stars;
}

const List<_DemoFrameItem> _kDemoFrames = [
  _DemoFrameItem(
    ringColors: [Color(0xFF10B981), Color(0xFFF43F5E), Color(0xFFFBBF24)],
    gemColor: Color(0xFFEF4444),
    stars: 2,
  ),
  _DemoFrameItem(
    ringColors: [Color(0xFFA855F7), Color(0xFFEC4899), Color(0xFFFDE047)],
    gemColor: Color(0xFFC084FC),
    stars: 2,
  ),
  _DemoFrameItem(
    ringColors: [Color(0xFF9333EA), Color(0xFFD946EF), Color(0xFFF59E0B)],
    gemColor: Color(0xFFE879F9),
    stars: 2,
  ),
  _DemoFrameItem(
    ringColors: [Color(0xFFF59E0B), Color(0xFFFDE047), Color(0xFFB45309)],
    gemColor: Color(0xFFFBBF24),
    stars: 2,
  ),
  _DemoFrameItem(
    ringColors: [Color(0xFF38BDF8), Color(0xFF2563EB), Color(0xFFE0F2FE)],
    gemColor: Color(0xFF0EA5E9),
    stars: 1,
  ),
  _DemoFrameItem(
    ringColors: [Color(0xFF34D399), Color(0xFFFB7185), Color(0xFFFDE68A)],
    gemColor: Color(0xFF10B981),
    stars: 1,
  ),
];

class _FrameGridTile extends StatelessWidget {
  const _FrameGridTile({required this.item, required this.onTap});

  final _DemoFrameItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SizedBox(
                width: 60,
                height: 60,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: SweepGradient(colors: item.ringColors),
                      ),
                      padding: const EdgeInsets.all(5),
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      child: Icon(
                        Icons.diamond_rounded,
                        size: 14,
                        color: item.gemColor,
                      ),
                    ),
                    Positioned(
                      bottom: 1,
                      child: Icon(
                        Icons.auto_awesome,
                        size: 13,
                        color: item.ringColors.first,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          _StarRow(stars: item.stars),
        ],
      ),
    );
  }
}

class _DemoMedalItem {
  const _DemoMedalItem({
    required this.asset,
    required this.stars,
    required this.borderColor,
  });

  final String asset;
  final int stars;
  final Color borderColor;
}

const List<_DemoMedalItem> _kDemoMedals = [
  _DemoMedalItem(
    asset: 'assets/images/ui/medal_multi_millionaire.jpg',
    stars: 5,
    borderColor: Color(0xFFF59E0B),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/svip10_crest.jpg',
    stars: 5,
    borderColor: Color(0xFFD97706),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/medal_lv40.jpg',
    stars: 5,
    borderColor: Color(0xFFFBBF24),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/svip9_crest.jpg',
    stars: 5,
    borderColor: Color(0xFFEA580C),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/svip8_crest.jpg',
    stars: 4,
    borderColor: Color(0xFFD97706),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/medal_charm_star.jpg',
    stars: 4,
    borderColor: Color(0xFF38BDF8),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/svip7_crest.jpg',
    stars: 4,
    borderColor: Color(0xFFDC2626),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/svip6_crest.jpg',
    stars: 4,
    borderColor: Color(0xFF7C3AED),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/medal_crazy_fruit.jpg',
    stars: 3,
    borderColor: Color(0xFFEA580C),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/svip5_crest.jpg',
    stars: 3,
    borderColor: Color(0xFF9333EA),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/svip4_crest.jpg',
    stars: 3,
    borderColor: Color(0xFFD97706),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/svip3_crest.jpg',
    stars: 3,
    borderColor: Color(0xFFEC4899),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/svip2_crest.jpg',
    stars: 3,
    borderColor: Color(0xFF10B981),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/svip1_crest.jpg',
    stars: 3,
    borderColor: Color(0xFF3B82F6),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/medal_lv40.jpg',
    stars: 3,
    borderColor: Color(0xFF16A34A),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/invite_treasure_hero.jpg',
    stars: 3,
    borderColor: Color(0xFFB45309),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/medal_charm_star.jpg',
    stars: 2,
    borderColor: Color(0xFF2563EB),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/medal_multi_millionaire.jpg',
    stars: 2,
    borderColor: Color(0xFFDC2626),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/svip9_crest.jpg',
    stars: 2,
    borderColor: Color(0xFFEC4899),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/svip10_crest.jpg',
    stars: 2,
    borderColor: Color(0xFF991B1B),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/svip2_crest.jpg',
    stars: 2,
    borderColor: Color(0xFF06B6D4),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/medal_crazy_fruit.jpg',
    stars: 1,
    borderColor: Color(0xFFF59E0B),
  ),
  _DemoMedalItem(
    asset: 'assets/images/ui/svip4_crest.jpg',
    stars: 1,
    borderColor: Color(0xFFEF4444),
  ),
];

class _MedalGridTile extends StatelessWidget {
  const _MedalGridTile({required this.item, required this.onTap});

  final _DemoMedalItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: item.borderColor,
                    width: 2.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: item.borderColor.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(item.asset, fit: BoxFit.cover),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          _StarRow(stars: item.stars),
        ],
      ),
    );
  }
}

class _DemoGiftWallItem {
  const _DemoGiftWallItem({
    required this.name,
    required this.count,
    required this.asset,
    required this.bgColor,
  });

  final String name;
  final int count;
  final String asset;
  final Color bgColor;
}

const List<_DemoGiftWallItem> _kDemoGifts = [
  _DemoGiftWallItem(
    name: 'Galaxy Firewor...',
    count: 187,
    asset: 'assets/images/ui/banner_couple_stars.jpg',
    bgColor: Color(0xFFF3E8FF),
  ),
  _DemoGiftWallItem(
    name: 'Finger Firewo...',
    count: 648,
    asset: 'assets/images/ui/banner_cash_rewards.jpg',
    bgColor: Color(0xFFFFE4E6),
  ),
  _DemoGiftWallItem(
    name: 'Flower Yacht',
    count: 21,
    asset: 'assets/images/ui/banner_vip_royal.jpg',
    bgColor: Color(0xFFFEF3C7),
  ),
  _DemoGiftWallItem(
    name: 'Ferris Wheel',
    count: 77,
    asset: 'assets/images/ui/banner_music_party.jpg',
    bgColor: Color(0xFFFCE7F3),
  ),
  _DemoGiftWallItem(
    name: 'Rose Stairs',
    count: 37,
    asset: 'assets/images/ui/banner_family_honor.jpg',
    bgColor: Color(0xFFFFEDD5),
  ),
  _DemoGiftWallItem(
    name: 'Flowers For U',
    count: 20,
    asset: 'assets/images/moments/moment_sadia.jpg',
    bgColor: Color(0xFFF3E8FF),
  ),
  _DemoGiftWallItem(
    name: 'Peacock',
    count: 160,
    asset: 'assets/images/ui/svip9_crest.jpg',
    bgColor: Color(0xFFFEF9C3),
  ),
  _DemoGiftWallItem(
    name: 'UR_BABY',
    count: 43,
    asset: 'assets/images/moments/moment_nadia.jpg',
    bgColor: Color(0xFFFCE7F3),
  ),
  _DemoGiftWallItem(
    name: 'Lion',
    count: 22,
    asset: 'assets/images/ui/svip8_crest.jpg',
    bgColor: Color(0xFFFFEDD5),
  ),
  _DemoGiftWallItem(
    name: 'Salute',
    count: 89,
    asset: 'assets/images/ui/banner_ludo_tournament.jpg',
    bgColor: Color(0xFFECFCCB),
  ),
  _DemoGiftWallItem(
    name: 'Love Melody',
    count: 33,
    asset: 'assets/images/rooms/music.jpg',
    bgColor: Color(0xFFFEF3C7),
  ),
  _DemoGiftWallItem(
    name: 'Desert Eagle',
    count: 98,
    asset: 'assets/images/ui/svip3_crest.jpg',
    bgColor: Color(0xFFFEF9C3),
  ),
  _DemoGiftWallItem(
    name: 'Rose Queen',
    count: 102,
    asset: 'assets/images/rooms/butterfly.jpg',
    bgColor: Color(0xFFFFE4E6),
  ),
  _DemoGiftWallItem(
    name: 'Cupid',
    count: 1079,
    asset: 'assets/images/rooms/party.jpg',
    bgColor: Color(0xFFDBEAFE),
  ),
  _DemoGiftWallItem(
    name: 'Raid and win',
    count: 39,
    asset: 'assets/images/ui/svip10_crest.jpg',
    bgColor: Color(0xFFFEE2E2),
  ),
  _DemoGiftWallItem(
    name: 'Joint photo',
    count: 20,
    asset: 'assets/images/moments/moment_rafi.jpg',
    bgColor: Color(0xFFFFEDD5),
  ),
];

class _GiftGridTile extends StatelessWidget {
  const _GiftGridTile({required this.item});

  final _DemoGiftWallItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: item.bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(item.asset, fit: BoxFit.cover),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          item.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          'x${item.count}',
          style: const TextStyle(
            color: Color(0xFF181C28),
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
