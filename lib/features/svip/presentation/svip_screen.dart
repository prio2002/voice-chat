import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';

class _SvipTierSpec {
  const _SvipTierSpec({
    required this.level,
    required this.code,
    required this.animalName,
    required this.crestAsset,
    required this.unlockedPrivileges,
    required this.requiredDiamonds,
    required this.accent,
    required this.accentDark,
    required this.dressUpKinds,
  });

  final int level;
  final String code;
  final String animalName;
  final String crestAsset;
  final int unlockedPrivileges;
  final int requiredDiamonds;
  final Color accent;
  final Color accentDark;
  final List<_DressUpKind> dressUpKinds;
}

enum _DressUpKind {
  svipTag,
  svipBubble,
  svipFrame,
  svipBadge,
  exclusiveVehicle,
  exclusiveGift,
  micSoundWave,
  svipEmoji,
  roomPersonalCard,
  luxuryMicTheme,
}

class _PrivilegeSpec {
  const _PrivilegeSpec({
    required this.title,
    required this.icon,
    required this.description,
    this.badgeText,
  });

  final String title;
  final IconData icon;
  final String description;
  final String? badgeText;
}

/// Fun Star SVIP Screen matching the exact Royal Obsidian & Gold reference design:
/// Golden stage spotlight, SVIP1–SVIP10 tabs, 10 royal animal crests,
/// diamond-gem arched panel, 3-column Dress-Up preview cards,
/// and 30 hexagonal Exclusive Privileges (gold unlocked / grey locked).
class SvipScreen extends ConsumerStatefulWidget {
  const SvipScreen({super.key});

  @override
  ConsumerState<SvipScreen> createState() => _SvipScreenState();
}

class _SvipScreenState extends ConsumerState<SvipScreen> {
  static const Color _bgObsidian = Color(0xFF0D0907);
  static const Color _panelBg = Color(0xFF15100D);
  static const Color _tileBg = Color(0xFF1F1814);
  static const Color _goldBright = Color(0xFFF6D58E);
  static const Color _goldDeep = Color(0xFFC89B4B);
  static const Color _textCream = Color(0xFFE6D1AE);
  static const Color _textLocked = Color(0xFF6E655E);

  int _selectedIndex = 0;
  final ScrollController _tabScrollController = ScrollController();

  static const List<_SvipTierSpec> _tiers = [
    _SvipTierSpec(
      level: 1,
      code: 'SVIP1',
      animalName: 'Royal Antelope',
      crestAsset: 'assets/images/ui/svip1_crest.jpg',
      unlockedPrivileges: 5,
      requiredDiamonds: 100000,
      accent: Color(0xFFD69A64),
      accentDark: Color(0xFF6E3524),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipEmoji,
      ],
    ),
    _SvipTierSpec(
      level: 2,
      code: 'SVIP2',
      animalName: 'White Stallion',
      crestAsset: 'assets/images/ui/svip2_crest.jpg',
      unlockedPrivileges: 8,
      requiredDiamonds: 300000,
      accent: Color(0xFF5BC2FF),
      accentDark: Color(0xFF1B4F8A),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipEmoji,
      ],
    ),
    _SvipTierSpec(
      level: 3,
      code: 'SVIP3',
      animalName: 'Golden Eagle',
      crestAsset: 'assets/images/ui/svip3_crest.jpg',
      unlockedPrivileges: 9,
      requiredDiamonds: 600000,
      accent: Color(0xFF39D9A9),
      accentDark: Color(0xFF0E6B53),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
      ],
    ),
    _SvipTierSpec(
      level: 4,
      code: 'SVIP4',
      animalName: 'Arctic Wolf',
      crestAsset: 'assets/images/ui/svip4_crest.jpg',
      unlockedPrivileges: 11,
      requiredDiamonds: 1200000,
      accent: Color(0xFFC084FC),
      accentDark: Color(0xFF5B21B6),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
    _SvipTierSpec(
      level: 5,
      code: 'SVIP5',
      animalName: 'Golden Leopard',
      crestAsset: 'assets/images/ui/svip5_crest.jpg',
      unlockedPrivileges: 13,
      requiredDiamonds: 2500000,
      accent: Color(0xFFFF6BA9),
      accentDark: Color(0xFF9D174D),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipBadge,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
    _SvipTierSpec(
      level: 6,
      code: 'SVIP6',
      animalName: 'Golden Bear',
      crestAsset: 'assets/images/ui/svip6_crest.jpg',
      unlockedPrivileges: 17,
      requiredDiamonds: 5000000,
      accent: Color(0xFFFFB443),
      accentDark: Color(0xFF9A3412),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipBadge,
        _DressUpKind.exclusiveGift,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
    _SvipTierSpec(
      level: 7,
      code: 'SVIP7',
      animalName: 'Royal Elephant',
      crestAsset: 'assets/images/ui/svip7_crest.jpg',
      unlockedPrivileges: 20,
      requiredDiamonds: 10000000,
      accent: Color(0xFF34D399),
      accentDark: Color(0xFF065F46),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipBadge,
        _DressUpKind.exclusiveVehicle,
        _DressUpKind.exclusiveGift,
        _DressUpKind.micSoundWave,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
    _SvipTierSpec(
      level: 8,
      code: 'SVIP8',
      animalName: 'Imperial Lion',
      crestAsset: 'assets/images/ui/svip8_crest.jpg',
      unlockedPrivileges: 23,
      requiredDiamonds: 20000000,
      accent: Color(0xFFF87171),
      accentDark: Color(0xFF991B1B),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipBadge,
        _DressUpKind.exclusiveVehicle,
        _DressUpKind.exclusiveGift,
        _DressUpKind.micSoundWave,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
    _SvipTierSpec(
      level: 9,
      code: 'SVIP9',
      animalName: 'Solar Phoenix',
      crestAsset: 'assets/images/ui/svip9_crest.jpg',
      unlockedPrivileges: 26,
      requiredDiamonds: 35000000,
      accent: Color(0xFFFB923C),
      accentDark: Color(0xFF9A3412),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipBadge,
        _DressUpKind.exclusiveVehicle,
        _DressUpKind.exclusiveGift,
        _DressUpKind.micSoundWave,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
    _SvipTierSpec(
      level: 10,
      code: 'SVIP10',
      animalName: 'Celestial Dragon',
      crestAsset: 'assets/images/ui/svip10_crest.jpg',
      unlockedPrivileges: 23,
      requiredDiamonds: 60000000,
      accent: Color(0xFFFFD863),
      accentDark: Color(0xFF78520F),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipBadge,
        _DressUpKind.exclusiveVehicle,
        _DressUpKind.exclusiveGift,
        _DressUpKind.micSoundWave,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
    _SvipTierSpec(
      level: 11,
      code: 'SVIP11',
      animalName: 'Frost Griffin',
      crestAsset: 'assets/images/ui/svip3_crest.jpg',
      unlockedPrivileges: 24,
      requiredDiamonds: 90000000,
      accent: Color(0xFF38BDF8),
      accentDark: Color(0xFF0C4A6E),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipBadge,
        _DressUpKind.exclusiveVehicle,
        _DressUpKind.exclusiveGift,
        _DressUpKind.micSoundWave,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
    _SvipTierSpec(
      level: 12,
      code: 'SVIP12',
      animalName: 'Shadow Panther',
      crestAsset: 'assets/images/ui/svip5_crest.jpg',
      unlockedPrivileges: 25,
      requiredDiamonds: 130000000,
      accent: Color(0xFFA855F7),
      accentDark: Color(0xFF3B0764),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipBadge,
        _DressUpKind.exclusiveVehicle,
        _DressUpKind.exclusiveGift,
        _DressUpKind.micSoundWave,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
    _SvipTierSpec(
      level: 13,
      code: 'SVIP13',
      animalName: 'Thunder Tiger',
      crestAsset: 'assets/images/ui/svip8_crest.jpg',
      unlockedPrivileges: 26,
      requiredDiamonds: 180000000,
      accent: Color(0xFFFACC15),
      accentDark: Color(0xFF713F12),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipBadge,
        _DressUpKind.exclusiveVehicle,
        _DressUpKind.exclusiveGift,
        _DressUpKind.micSoundWave,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
    _SvipTierSpec(
      level: 14,
      code: 'SVIP14',
      animalName: 'Astral Pegasus',
      crestAsset: 'assets/images/ui/svip2_crest.jpg',
      unlockedPrivileges: 27,
      requiredDiamonds: 250000000,
      accent: Color(0xFF818CF8),
      accentDark: Color(0xFF312E81),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipBadge,
        _DressUpKind.exclusiveVehicle,
        _DressUpKind.exclusiveGift,
        _DressUpKind.micSoundWave,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
    _SvipTierSpec(
      level: 15,
      code: 'SVIP15',
      animalName: 'Crimson Titan',
      crestAsset: 'assets/images/ui/svip6_crest.jpg',
      unlockedPrivileges: 28,
      requiredDiamonds: 350000000,
      accent: Color(0xFFFB7185),
      accentDark: Color(0xFF881337),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipBadge,
        _DressUpKind.exclusiveVehicle,
        _DressUpKind.exclusiveGift,
        _DressUpKind.micSoundWave,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
    _SvipTierSpec(
      level: 16,
      code: 'SVIP16',
      animalName: 'Emerald Sovereign',
      crestAsset: 'assets/images/ui/svip7_crest.jpg',
      unlockedPrivileges: 29,
      requiredDiamonds: 500000000,
      accent: Color(0xFF2DD4BF),
      accentDark: Color(0xFF134E4A),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipBadge,
        _DressUpKind.exclusiveVehicle,
        _DressUpKind.exclusiveGift,
        _DressUpKind.micSoundWave,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
    _SvipTierSpec(
      level: 17,
      code: 'SVIP17',
      animalName: 'Immortal Phoenix',
      crestAsset: 'assets/images/ui/svip9_crest.jpg',
      unlockedPrivileges: 30,
      requiredDiamonds: 750000000,
      accent: Color(0xFFFF9F1C),
      accentDark: Color(0xFF7C2D12),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipBadge,
        _DressUpKind.exclusiveVehicle,
        _DressUpKind.exclusiveGift,
        _DressUpKind.micSoundWave,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
    _SvipTierSpec(
      level: 18,
      code: 'SVIP18',
      animalName: 'Supreme Emperor Dragon',
      crestAsset: 'assets/images/ui/svip10_crest.jpg',
      unlockedPrivileges: 30,
      requiredDiamonds: 1000000000,
      accent: Color(0xFFFFE57F),
      accentDark: Color(0xFF5C3D0A),
      dressUpKinds: [
        _DressUpKind.svipTag,
        _DressUpKind.svipBubble,
        _DressUpKind.svipFrame,
        _DressUpKind.svipBadge,
        _DressUpKind.exclusiveVehicle,
        _DressUpKind.exclusiveGift,
        _DressUpKind.micSoundWave,
        _DressUpKind.svipEmoji,
        _DressUpKind.roomPersonalCard,
        _DressUpKind.luxuryMicTheme,
      ],
    ),
  ];

  // Exact 30 Exclusive Privileges from the reference screenshots
  static const List<_PrivilegeSpec> _allPrivileges = [
    _PrivilegeSpec(
      title: 'Rank the Top',
      icon: Icons.arrow_upward_rounded,
      badgeText: 'NAME',
      description: 'Appear pinned at the top of room audience & member lists.',
    ),
    _PrivilegeSpec(
      title: 'Colorful Nickname',
      icon: Icons.palette_rounded,
      description: 'Display a luminous colored nickname in rooms and chats.',
    ),
    _PrivilegeSpec(
      title: 'View More visitors',
      icon: Icons.manage_search_rounded,
      description:
          'See an extended history of everyone who visited your profile.',
    ),
    _PrivilegeSpec(
      title: 'Special Room Entry',
      icon: Icons.badge_rounded,
      badgeText: 'SVIP',
      description:
          'Announce your arrival with a golden SVIP room entry banner.',
    ),
    _PrivilegeSpec(
      title: 'Unlimited message',
      icon: Icons.chat_bubble_rounded,
      badgeText: 'Hi',
      description:
          'Send unlimited private messages without daily restrictions.',
    ),
    _PrivilegeSpec(
      title: 'Unlock More Room Mic',
      icon: Icons.mic_rounded,
      description: 'Unlock extra voice mic seats in your own voice chat rooms.',
    ),
    _PrivilegeSpec(
      title: 'Send pictures in private chat',
      icon: Icons.photo_library_rounded,
      description: 'Share HD photos directly inside private 1-on-1 messages.',
    ),
    _PrivilegeSpec(
      title: 'Modify Profile Gender',
      icon: Icons.wc_rounded,
      description: 'Update your profile gender display freely at any time.',
    ),
    _PrivilegeSpec(
      title: 'Hide Last Online',
      icon: Icons.history_toggle_off_rounded,
      description: 'Conceal your last seen timestamp from other users.',
    ),
    _PrivilegeSpec(
      title: 'Profile Vehicle',
      icon: Icons.directions_car_filled_rounded,
      description: 'Showcase a luxury entrance vehicle on your profile card.',
    ),
    _PrivilegeSpec(
      title: 'Anti-Tracking',
      icon: Icons.gpp_good_rounded,
      description: 'Prevent others from tracking which voice room you are in.',
    ),
    _PrivilegeSpec(
      title: 'Send Pictures in Chat Room',
      icon: Icons.add_photo_alternate_rounded,
      description: 'Post images directly inside public voice room chats.',
    ),
    _PrivilegeSpec(
      title: 'Customized Profile Background',
      icon: Icons.wallpaper_rounded,
      description: 'Upload custom images, animations, or video backgrounds.',
    ),
    _PrivilegeSpec(
      title: 'Gif Avatar',
      icon: Icons.gif_rounded,
      badgeText: 'GIF',
      description: 'Set an animated GIF as your profile avatar.',
    ),
    _PrivilegeSpec(
      title: 'Level experience speed up',
      icon: Icons.rocket_launch_rounded,
      description: 'Earn bonus EXP faster on Wealth and Charm levels.',
    ),
    _PrivilegeSpec(
      title: 'SVIP Customized Gift',
      icon: Icons.card_giftcard_rounded,
      description: 'Unlock exclusive animated SVIP gifts to send in rooms.',
    ),
    _PrivilegeSpec(
      title: '15-day Special ID freeze',
      icon: Icons.shield_rounded,
      badgeText: 'ID',
      description: 'Protect your special vanity ID for an extra 15 days.',
    ),
    _PrivilegeSpec(
      title: 'Hide Online Status',
      icon: Icons.visibility_off_rounded,
      description: 'Browse Fun Star invisibly without showing online status.',
    ),
    _PrivilegeSpec(
      title: 'Anti-Kick',
      icon: Icons.no_meeting_room_rounded,
      description: 'Protection from being kicked out of normal voice rooms.',
    ),
    _PrivilegeSpec(
      title: 'Upgrade App-wide Notification',
      icon: Icons.campaign_rounded,
      description:
          'Broadcast a global golden celebration banner on SVIP upgrade.',
    ),
    _PrivilegeSpec(
      title: 'Unique 3-digit SID',
      icon: Icons.verified_rounded,
      badgeText: 'SID',
      description: 'Claim an ultra-rare 3-digit Special ID number.',
    ),
    _PrivilegeSpec(
      title: 'Unban Account',
      icon: Icons.lock_open_rounded,
      description: 'Priority concierge support for account unban review.',
    ),
    _PrivilegeSpec(
      title: 'Anti-ban from Chatting',
      icon: Icons.speaker_notes_off_rounded,
      description: 'Protection against room chat mute restrictions.',
    ),
    _PrivilegeSpec(
      title: 'Badge of SVIP Achievement',
      icon: Icons.military_tech_rounded,
      description: 'Permanent hall-of-fame SVIP achievement medal on profile.',
    ),
    _PrivilegeSpec(
      title: 'Anonymous Ranking',
      icon: Icons.masks_rounded,
      description:
          'Appear as a mysterious legend on Wealth & Charm leaderboards.',
    ),
    _PrivilegeSpec(
      title: 'Customized Start-up Page',
      icon: Icons.phonelink_setup_rounded,
      description:
          'Personalize your royal splash screen when opening Fun Star.',
    ),
    _PrivilegeSpec(
      title: 'Ban Account',
      icon: Icons.person_off_rounded,
      description: 'Room owner supreme moderation priority tools.',
    ),
    _PrivilegeSpec(
      title: 'Unique 2-digit SID',
      icon: Icons.workspace_premium_rounded,
      badgeText: 'SID',
      description: 'Claim a legendary 2-digit Special ID number.',
    ),
    _PrivilegeSpec(
      title: 'Room Secret Lord',
      icon: Icons.security_rounded,
      description: 'Enter any room silently as the hidden Secret Lord.',
    ),
    _PrivilegeSpec(
      title: 'Unique 1-digit SID',
      icon: Icons.diamond_rounded,
      badgeText: 'SID',
      description: 'The ultimate 1-digit Supreme Emperor Special ID.',
    ),
  ];

  @override
  void dispose() {
    _tabScrollController.dispose();
    super.dispose();
  }

  void _selectTier(int index) {
    setState(() => _selectedIndex = index);
    if (_tabScrollController.hasClients) {
      final target = (index * 84.0) - 90.0;
      _tabScrollController.animateTo(
        target.clamp(0.0, _tabScrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _showRulesSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1A130F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: _goldDeep.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'SVIP Rules & Benefits',
              style: TextStyle(
                color: _goldBright,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '• Recharge diamonds or collect SVIP EXP to unlock tiers from SVIP1 to SVIP10.\n'
              '• Each tier unlocks exclusive dress-up items (Tag, Bubble, Frame, Badge, Vehicle, Gift) and up to 30 royal privileges.\n'
              '• Higher SVIP tiers automatically include all lower-tier privileges.',
              style: TextStyle(
                color: _textCream.withValues(alpha: 0.9),
                fontSize: 13.5,
                height: 1.55,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1A130F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: _goldDeep.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'SVIP Privilege Settings',
              style: TextStyle(
                color: _goldBright,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            _buildToggleTile('Special Room Entry Effect', true),
            _buildToggleTile('Hide Last Online Status', false),
            _buildToggleTile('Anti-Tracking Protection', false),
            _buildToggleTile('Anonymous Ranking Mode', false),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleTile(String title, bool initial) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: _textCream,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Icon(
            initial ? Icons.toggle_on_rounded : Icons.toggle_off_rounded,
            color: initial ? _goldBright : _textLocked,
            size: 34,
          ),
        ],
      ),
    );
  }

  void _showPrivilegeDetail(
    _PrivilegeSpec privilege,
    bool unlocked,
    _SvipTierSpec tier,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1A130F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: _goldDeep.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 18),
            _HexagonPrivilegeIcon(
              spec: privilege,
              unlocked: unlocked,
              size: 64,
            ),
            const SizedBox(height: 12),
            Text(
              privilege.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _goldBright,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              unlocked
                  ? 'Included in ${tier.code}'
                  : 'Upgrade to a higher SVIP tier to unlock',
              style: TextStyle(
                color: unlocked ? const Color(0xFF4ADE80) : _textLocked,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              privilege.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _textCream.withValues(alpha: 0.9),
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _dressUpTitle(_DressUpKind kind) {
    switch (kind) {
      case _DressUpKind.svipTag:
        return 'SVIP Tag';
      case _DressUpKind.svipBubble:
        return 'SVIP Bubble';
      case _DressUpKind.svipFrame:
        return 'SVIP Frame';
      case _DressUpKind.svipBadge:
        return 'SVIP Badge';
      case _DressUpKind.exclusiveVehicle:
        return 'SVIP Exclusive Vehicle';
      case _DressUpKind.exclusiveGift:
        return 'SVIP Exclusive Gift';
      case _DressUpKind.micSoundWave:
        return 'Mic Sound Wave';
      case _DressUpKind.svipEmoji:
        return 'SVIP Emoji';
      case _DressUpKind.roomPersonalCard:
        return 'Room Personal Card';
      case _DressUpKind.luxuryMicTheme:
        return 'Luxury Mic Theme';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tier = _tiers[_selectedIndex];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _bgObsidian,
        body: Stack(
          children: [
            // Warm Golden Stage Spotlight from top-center
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 360,
              child: CustomPaint(
                painter: _SpotlightBackdropPainter(accentColor: tier.accent),
              ),
            ),

            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // 1. Top App Bar (<  SVIP  ?  ⚙)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            'SVIP',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _showRulesSheet,
                          icon: const Icon(
                            Icons.help_outline_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        IconButton(
                          onPressed: _showSettingsSheet,
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 2. Horizontal Tier Tabs (SVIP1 .. SVIP10)
                  SizedBox(
                    height: 38,
                    child: ListView.builder(
                      controller: _tabScrollController,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: _tiers.length,
                      itemBuilder: (context, index) {
                        final item = _tiers[index];
                        final active = index == _selectedIndex;
                        return GestureDetector(
                          onTap: () => _selectTier(index),
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  item.code,
                                  style: TextStyle(
                                    color: active ? _goldBright : _textLocked,
                                    fontSize: active ? 15 : 14,
                                    fontWeight: active
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: active ? 24 : 0,
                                  height: 2.2,
                                  decoration: BoxDecoration(
                                    color: _goldBright,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // 3. Scrollable Hero Crest + Ornate Panel + Dress-Up Grid + 30 Privileges
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 100),
                      child: Column(
                        children: [
                          // Hero Royal Animal Crest Emblem
                          const SizedBox(height: 6),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            child: _HeroAnimalCrest(
                              key: ValueKey(tier.code),
                              tier: tier,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Ornate Top-Arched Content Panel with Center Diamond Gem
                          Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.topCenter,
                            children: [
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(top: 7),
                                decoration: BoxDecoration(
                                  color: _panelBg,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(22),
                                  ),
                                  border: Border(
                                    top: BorderSide(
                                      color: tier.accent.withValues(
                                        alpha: 0.78,
                                      ),
                                      width: 1.6,
                                    ),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: tier.accent.withValues(
                                        alpha: 0.16,
                                      ),
                                      blurRadius: 24,
                                      offset: const Offset(0, -4),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  18,
                                  12,
                                  24,
                                ),
                                child: Column(
                                  children: [
                                    // 3-Column Dress-Up Items Grid
                                    GridView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: tier.dressUpKinds.length,
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 3,
                                            mainAxisSpacing: 10,
                                            crossAxisSpacing: 8,
                                            childAspectRatio: 0.80,
                                          ),
                                      itemBuilder: (context, index) {
                                        final kind = tier.dressUpKinds[index];
                                        return _DressUpTile(
                                          tier: tier,
                                          kind: kind,
                                          title: _dressUpTitle(kind),
                                          tileBg: _tileBg,
                                          labelColor: _textCream,
                                        );
                                      },
                                    ),

                                    const SizedBox(height: 22),

                                    // Section Header: ──── X Exclusive Privileges ────
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            height: 0.8,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.transparent,
                                                  _goldDeep.withValues(
                                                    alpha: 0.55,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          child: Text(
                                            '${tier.unlockedPrivileges} Exclusive Privileges',
                                            style: const TextStyle(
                                              color: _goldBright,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Container(
                                            height: 0.8,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  _goldDeep.withValues(
                                                    alpha: 0.55,
                                                  ),
                                                  Colors.transparent,
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 18),

                                    // 3-Column Hexagonal Privileges Grid (all 30)
                                    GridView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: _allPrivileges.length,
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 3,
                                            mainAxisSpacing: 16,
                                            crossAxisSpacing: 8,
                                            childAspectRatio: 0.92,
                                          ),
                                      itemBuilder: (context, index) {
                                        final spec = _allPrivileges[index];
                                        final unlocked =
                                            index < tier.unlockedPrivileges;
                                        return GestureDetector(
                                          onTap: () => _showPrivilegeDetail(
                                            spec,
                                            unlocked,
                                            tier,
                                          ),
                                          behavior: HitTestBehavior.opaque,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              _HexagonPrivilegeIcon(
                                                spec: spec,
                                                unlocked: unlocked,
                                                size: 54,
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                spec.title,
                                                textAlign: TextAlign.center,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: unlocked
                                                      ? _textCream
                                                      : _textLocked,
                                                  fontSize: 11.5,
                                                  height: 1.25,
                                                  fontWeight: unlocked
                                                      ? FontWeight.w600
                                                      : FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),

                              // Center Diamond Gem sitting on top of the arched border
                              Transform.rotate(
                                angle: math.pi / 4,
                                child: Container(
                                  width: 13,
                                  height: 13,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [Colors.white, tier.accent],
                                    ),
                                    borderRadius: BorderRadius.circular(2.5),
                                    border: Border.all(
                                      color: _goldBright,
                                      width: 1.1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: tier.accent.withValues(
                                          alpha: 0.75,
                                        ),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 4. Bottom Floating Obsidian-Gold Recharge Bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  16,
                  10,
                  16,
                  MediaQuery.of(context).padding.bottom + 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xF5120D0A),
                  border: Border(
                    top: BorderSide(
                      color: _goldDeep.withValues(alpha: 0.28),
                      width: 0.8,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${tier.code} • ${tier.animalName}',
                            style: const TextStyle(
                              color: _goldBright,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Need 💎 ${_formatNumber(tier.requiredDiamonds)} to unlock',
                            style: TextStyle(
                              color: _textCream.withValues(alpha: 0.75),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push(AppRoutes.wallet),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFE08A), Color(0xFFD69A2D)],
                          ),
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: _goldDeep.withValues(alpha: 0.45),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: const Text(
                          'Recharge',
                          style: TextStyle(
                            color: Color(0xFF1F1406),
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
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
    );
  }

  String _formatNumber(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final revIdx = s.length - i;
      if (i > 0 && revIdx % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

class _HeroAnimalCrest extends StatelessWidget {
  const _HeroAnimalCrest({super.key, required this.tier});

  final _SvipTierSpec tier;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 196,
      height: 178,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft tier aura glow behind the crest
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: tier.accent.withValues(alpha: 0.28),
                  blurRadius: 38,
                  spreadRadius: 6,
                ),
              ],
            ),
          ),

          // Royal Animal Crest Artwork with soft edge vignette
          ShaderMask(
            shaderCallback: (rect) => const RadialGradient(
              radius: 0.52,
              stops: [0.68, 1.0],
              colors: [Colors.white, Colors.transparent],
            ).createShader(rect),
            blendMode: BlendMode.dstIn,
            child: Image.asset(
              tier.crestAsset,
              width: 186,
              height: 176,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.shield_rounded,
                size: 110,
                color: Color(0xFFF6D58E),
              ),
            ),
          ),

          // Crisp Metallic Ribbon Nameplate reading SVIP1..SVIP10
          Positioned(
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 3.5,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [tier.accentDark, tier.accent, tier.accentDark],
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFFE599), width: 1.3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.65),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                tier.code,
                style: const TextStyle(
                  color: Color(0xFFFFF7DB),
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  shadows: [
                    Shadow(
                      color: Colors.black87,
                      blurRadius: 4,
                      offset: Offset(0, 1),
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

class _DressUpTile extends StatelessWidget {
  const _DressUpTile({
    required this.tier,
    required this.kind,
    required this.title,
    required this.tileBg,
    required this.labelColor,
  });

  final _SvipTierSpec tier;
  final _DressUpKind kind;
  final String title;
  final Color tileBg;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tileBg.withValues(alpha: 0.96), const Color(0xFF17110E)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF362A22), width: 0.9),
      ),
      padding: const EdgeInsets.fromLTRB(6, 12, 6, 8),
      child: Column(
        children: [
          Expanded(child: Center(child: _buildPreview())),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: labelColor,
              fontSize: 11.5,
              height: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    switch (kind) {
      case _DressUpKind.svipTag:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [tier.accentDark, tier.accent]),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFFFE599), width: 1.1),
            boxShadow: [
              BoxShadow(
                color: tier.accent.withValues(alpha: 0.35),
                blurRadius: 8,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipOval(
                child: Image.asset(
                  tier.crestAsset,
                  width: 18,
                  height: 18,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                tier.code,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        );

      case _DressUpKind.svipBubble:
        return Container(
          width: 78,
          height: 30,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                tier.accentDark.withValues(alpha: 0.92),
                tier.accent.withValues(alpha: 0.55),
              ],
            ),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFF6D58E), width: 1.3),
            boxShadow: [
              BoxShadow(
                color: tier.accent.withValues(alpha: 0.28),
                blurRadius: 8,
              ),
            ],
          ),
          child: Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 5, bottom: 3),
              child: Icon(
                Icons.auto_awesome,
                color: const Color(0xFFFFE599),
                size: 11,
              ),
            ),
          ),
        );

      case _DressUpKind.svipFrame:
        return SizedBox(
          width: 64,
          height: 64,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFF6D58E),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: tier.accent.withValues(alpha: 0.45),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Container(
                  margin: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: tier.accent, width: 1.6),
                  ),
                ),
              ),
              const Positioned(
                top: 0,
                child: Icon(
                  Icons.workspace_premium_rounded,
                  color: Color(0xFFFFD863),
                  size: 16,
                ),
              ),
              Positioned(
                bottom: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: tier.accentDark,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: const Color(0xFFFFE599),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    tier.code,
                    style: const TextStyle(
                      color: Color(0xFFFFF5D1),
                      fontSize: 8.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

      case _DressUpKind.svipBadge:
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            tier.crestAsset,
            width: 64,
            height: 64,
            fit: BoxFit.cover,
          ),
        );

      case _DressUpKind.exclusiveVehicle:
        return Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: RadialGradient(
              colors: [
                const Color(0xFFF6D58E).withValues(alpha: 0.45),
                const Color(0xFF2B1D10),
              ],
            ),
            border: Border.all(
              color: const Color(0xFFF6D58E).withValues(alpha: 0.6),
            ),
          ),
          child: const Icon(
            Icons.directions_car_filled_rounded,
            color: Color(0xFFFFDF73),
            size: 36,
          ),
        );

      case _DressUpKind.exclusiveGift:
        return Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [Color(0xFF60A5FA), Color(0xFF3B0764)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFC084FC).withValues(alpha: 0.4),
                blurRadius: 12,
              ),
            ],
          ),
          child: const Icon(
            Icons.castle_rounded,
            color: Color(0xFFFDE68A),
            size: 32,
          ),
        );

      case _DressUpKind.micSoundWave:
        return Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFFFB703), width: 3),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF9F1C).withValues(alpha: 0.6),
                blurRadius: 12,
                spreadRadius: 1,
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.graphic_eq_rounded,
              color: Color(0xFFFFE599),
              size: 28,
            ),
          ),
        );

      case _DressUpKind.svipEmoji:
        return Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFE066), Color(0xFFF59E0B)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                blurRadius: 10,
              ),
            ],
          ),
          child: const Center(
            child: Text('🐯', style: TextStyle(fontSize: 32)),
          ),
        );

      case _DressUpKind.roomPersonalCard:
        return Container(
          width: 68,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: tier.accent, width: 1.4),
          ),
          child: Column(
            children: [
              Container(
                height: 16,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [tier.accentDark, tier.accent],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6.5),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 34,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const Spacer(),
              Container(
                height: 10,
                margin: const EdgeInsets.fromLTRB(6, 0, 6, 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ],
          ),
        );

      case _DressUpKind.luxuryMicTheme:
        return Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [Color(0xFFDC2626), Color(0xFF7F1D1D)],
            ),
            border: Border.all(color: const Color(0xFFFFD863), width: 2.2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFEF4444).withValues(alpha: 0.4),
                blurRadius: 10,
              ),
            ],
          ),
          child: const Icon(
            Icons.chair_rounded,
            color: Color(0xFFFFE066),
            size: 28,
          ),
        );
    }
  }
}

class _HexagonPrivilegeIcon extends StatelessWidget {
  const _HexagonPrivilegeIcon({
    required this.spec,
    required this.unlocked,
    this.size = 54,
  });

  final _PrivilegeSpec spec;
  final bool unlocked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final borderColor = unlocked
        ? const Color(0xFFC59B4E)
        : const Color(0xFF3A332E);
    final fillColor = unlocked
        ? const Color(0xFF1F1812)
        : const Color(0xFF181412);
    final iconColor = unlocked
        ? const Color(0xFFF6D574)
        : const Color(0xFF6B625B);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _HexagonBadgePainter(
          fillColor: fillColor,
          borderColor: borderColor,
          glow: unlocked,
        ),
        child: Center(
          child: spec.badgeText != null && spec.badgeText == 'GIF'
              ? Text(
                  'GIF',
                  style: TextStyle(
                    color: iconColor,
                    fontSize: size * 0.25,
                    fontWeight: FontWeight.w900,
                  ),
                )
              : spec.badgeText == 'SID'
              ? Text(
                  'SID',
                  style: TextStyle(
                    color: iconColor,
                    fontSize: size * 0.24,
                    fontWeight: FontWeight.w900,
                  ),
                )
              : Icon(spec.icon, color: iconColor, size: size * 0.46),
        ),
      ),
    );
  }
}

class _HexagonBadgePainter extends CustomPainter {
  const _HexagonBadgePainter({
    required this.fillColor,
    required this.borderColor,
    required this.glow,
  });

  final Color fillColor;
  final Color borderColor;
  final bool glow;

  Path _buildHexPath(Size size, double inset) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = (math.min(size.width, size.height) / 2) - inset;
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (math.pi / 3) * i - (math.pi / 2);
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final outerPath = _buildHexPath(size, 1.5);
    final innerPath = _buildHexPath(size, 4.5);

    if (glow) {
      canvas.drawPath(
        outerPath,
        Paint()
          ..color = const Color(0xFFD4A449).withValues(alpha: 0.22)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
    }

    canvas.drawPath(outerPath, Paint()..color = fillColor);

    canvas.drawPath(
      outerPath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    canvas.drawPath(
      innerPath,
      Paint()
        ..color = borderColor.withValues(alpha: glow ? 0.32 : 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
  }

  @override
  bool shouldRepaint(covariant _HexagonBadgePainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.glow != glow;
}

class _SpotlightBackdropPainter extends CustomPainter {
  const _SpotlightBackdropPainter({required this.accentColor});

  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final beamPath = Path()
      ..moveTo(size.width * 0.36, 0)
      ..lineTo(size.width * 0.64, 0)
      ..lineTo(size.width * 0.94, size.height)
      ..lineTo(size.width * 0.06, size.height)
      ..close();

    final beamPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0.0, 0.45, 1.0],
        colors: [
          const Color(0xFFF6D58E).withValues(alpha: 0.28),
          accentColor.withValues(alpha: 0.12),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(beamPath, beamPaint);

    // Subtle golden sparkle specks in the upper spotlight area
    final dotPaint = Paint()
      ..color = const Color(0xFFFFE599).withValues(alpha: 0.45);
    const points = [
      Offset(0.18, 0.42),
      Offset(0.24, 0.58),
      Offset(0.82, 0.45),
      Offset(0.76, 0.62),
      Offset(0.86, 0.68),
      Offset(0.14, 0.66),
      Offset(0.30, 0.32),
      Offset(0.72, 0.34),
    ];
    for (final p in points) {
      canvas.drawCircle(
        Offset(size.width * p.dx, size.height * p.dy),
        1.4,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpotlightBackdropPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor;
}
