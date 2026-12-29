import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Categories inside the Fun Star Badges Hall (অর্জন, ইভেন্ট, গিফট, একটিভ).
enum BadgeCategory {
  achievement,
  event,
  gift,
  active,
}

/// Represents an honor, event, gift, or active badge that users can collect and equip.
class HonorBadge {
  const HonorBadge({
    required this.id,
    required this.title,
    required this.yearLabel,
    required this.icon,
    required this.colors,
    required this.category,
    required this.requirementText,
    this.targetCount,
    this.stars = 0,
    this.tierCount = 3,
    this.crestLabel,
    this.isUnlockedByDefault = false,
  });

  final String id;
  final String title;
  final String yearLabel;
  final IconData icon;
  final List<Color> colors;
  final BadgeCategory category;
  final String requirementText;
  final int? targetCount;
  final int stars;
  final int tierCount;
  final String? crestLabel;
  final bool isUnlockedByDefault;
}

/// Represents an entrance vehicle / ride displayed when joining voice rooms and on profile.
class EntranceVehicle {
  const EntranceVehicle({
    required this.id,
    required this.name,
    required this.category,
    required this.priceDiamonds,
    required this.icon,
    required this.colors,
  });

  final String id;
  final String name;
  final String category;
  final int priceDiamonds;
  final IconData icon;
  final List<Color> colors;
}

abstract final class BadgesAndVehiclesCatalog {
  static const List<HonorBadge> badges = [
    // 1. অর্জন (Achievement)
    HonorBadge(
      id: 'badge-svip8',
      title: 'SVIP8 অনারেবল ব্যাজ',
      yearLabel: 'SVIP8',
      crestLabel: 'SVIP8',
      icon: Icons.shield_rounded,
      colors: [Color(0xFF3B82F6), Color(0xFFF59E0B)],
      category: BadgeCategory.achievement,
      requirementText: 'SVIP8 অনার',
      stars: 4,
      tierCount: 1,
    ),
    HonorBadge(
      id: 'badge-svip9',
      title: 'SVIP9 অনারেবল ব্যাজ',
      yearLabel: 'SVIP9',
      crestLabel: 'SVIP9',
      icon: Icons.workspace_premium_rounded,
      colors: [Color(0xFF8B5CF6), Color(0xFFF59E0B)],
      category: BadgeCategory.achievement,
      requirementText: 'SVIP9 অনার',
      stars: 4,
      tierCount: 1,
    ),
    HonorBadge(
      id: 'badge-svip10',
      title: 'SVIP10 অনারেবল ব্যাজ',
      yearLabel: 'SVIP10',
      crestLabel: 'SVIP10',
      icon: Icons.military_tech_rounded,
      colors: [Color(0xFFDC2626), Color(0xFFF59E0B)],
      category: BadgeCategory.achievement,
      requirementText: 'SVIP10 অনার',
      stars: 4,
      tierCount: 1,
    ),
    HonorBadge(
      id: 'badge-received-gifts',
      title: 'Received Gifts',
      yearLabel: '10M',
      crestLabel: '10M Received',
      icon: Icons.favorite_rounded,
      colors: [Color(0xFFEC4899), Color(0xFFF43F5E)],
      category: BadgeCategory.achievement,
      requirementText: '10000000 ডায়মন্ড গিফট রিসিভ করুন।',
      targetCount: 10000000,
      stars: 4,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-rich-man',
      title: 'রিচ ম্যান',
      yearLabel: 'RICH',
      icon: Icons.emoji_events_rounded,
      colors: [Color(0xFF10B981), Color(0xFFF59E0B)],
      category: BadgeCategory.achievement,
      requirementText: '10000000 ডায়মন্ড এর গিফট সেন্ড করুন।',
      targetCount: 10000000,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-anniversary-1st',
      title: '১ম এনিভার্সারি সমর্থক',
      yearLabel: '1st',
      crestLabel: '1st',
      icon: Icons.cake_rounded,
      colors: [Color(0xFF84CC16), Color(0xFFF59E0B)],
      category: BadgeCategory.achievement,
      requirementText: '100 ১ম বার্ষিকীতে প্রাপ্ত সহায়তা উপহার',
      targetCount: 100,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-party-spotlight',
      title: 'পার্টি স্পটলাইট',
      yearLabel: 'PARTY',
      icon: Icons.celebration_rounded,
      colors: [Color(0xFF22C55E), Color(0xFFF59E0B)],
      category: BadgeCategory.achievement,
      requirementText: '50 পার্টি সফলভাবে অনুষ্ঠিত হয়েছে',
      targetCount: 50,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-treasure-king',
      title: 'ট্রেজার বক্সের রাজা',
      yearLabel: 'KING',
      icon: Icons.inventory_2_rounded,
      colors: [Color(0xFFEF4444), Color(0xFFF59E0B)],
      category: BadgeCategory.achievement,
      requirementText:
          'আপনি যদি ট্রেজার বক্সে ২০ বার টপ ১ হন, তাহলে আপনি ৩০ দিনের একটি ব্যাজ পুরস্কার পাবেন।',
      targetCount: 20,
      tierCount: 1,
    ),
    HonorBadge(
      id: 'badge-billionaire',
      title: 'Billionaire',
      yearLabel: 'BILLION',
      crestLabel: 'Billionaire',
      icon: Icons.diamond_rounded,
      colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
      category: BadgeCategory.achievement,
      requirementText: 'বিলিয়নেয়ার ডায়মন্ড মাইলস্টোন অর্জন করুন।',
      targetCount: 100000000,
      stars: 4,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-charm-celebrity',
      title: 'Charm Celebrity',
      yearLabel: 'CHARM',
      crestLabel: 'Charm',
      icon: Icons.auto_awesome_rounded,
      colors: [Color(0xFFF472B6), Color(0xFF9333EA)],
      category: BadgeCategory.achievement,
      requirementText: 'সর্বোচ্চ চার্ম সেলিব্রিটি স্ট্যাটাস অর্জন করুন।',
      targetCount: 5000000,
      stars: 4,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-fighter-star-1',
      title: 'Fighter Star-1',
      yearLabel: 'STAR',
      icon: Icons.rocket_launch_rounded,
      colors: [Color(0xFF06B6D4), Color(0xFF2563EB)],
      category: BadgeCategory.achievement,
      requirementText: 'ফাইটার স্টার র‍্যাঙ্কিং-এ টপ ১ অর্জন করুন।',
      targetCount: 10,
      stars: 3,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-multi-millionaire',
      title: 'Multi Millionaire',
      yearLabel: 'MULTI',
      crestLabel: 'Multi-M',
      icon: Icons.stars_rounded,
      colors: [Color(0xFFA855F7), Color(0xFFEC4899)],
      category: BadgeCategory.achievement,
      requirementText: 'মাল্টি মিলিয়নেয়ার মাইলস্টোন অর্জন করুন।',
      targetCount: 20000000,
      stars: 2,
      tierCount: 3,
    ),

    // 2. ইভেন্ট (Event)
    HonorBadge(
      id: 'badge-pk-star',
      title: 'পিকে স্টার',
      yearLabel: 'PK',
      icon: Icons.sports_mma_rounded,
      colors: [Color(0xFFEF4444), Color(0xFFF97316)],
      category: BadgeCategory.event,
      requirementText: 'পিকে ইভেন্টে টানা বিজয়ী হয়ে পিকে স্টার অর্জন করুন।',
      targetCount: 20,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-pk-richman',
      title: 'পিকে রিচম্যান',
      yearLabel: 'PK RICH',
      icon: Icons.diamond_outlined,
      colors: [Color(0xFF06B6D4), Color(0xFF6366F1)],
      category: BadgeCategory.event,
      requirementText: 'পিকে ইভেন্টে সর্বোচ্চ ডায়মন্ড সাপোর্ট প্রদান করুন।',
      targetCount: 100000,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-super-shayer',
      title: 'সুপার শায়ের',
      yearLabel: 'VOICE',
      icon: Icons.mic_rounded,
      colors: [Color(0xFFEC4899), Color(0xFF8B5CF6)],
      category: BadgeCategory.event,
      requirementText: 'ভয়েস পারফরম্যান্স ও শায়েরি ইভেন্টে টপ র‍্যাঙ্ক অর্জন করুন।',
      targetCount: 15,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-pk-super-star',
      title: 'পিকে সুপার স্টার',
      yearLabel: 'PK STAR',
      crestLabel: 'PK',
      icon: Icons.bolt_rounded,
      colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
      category: BadgeCategory.event,
      requirementText: 'পিকে সুপার স্টার চ্যাম্পিয়নশিপ জয় করুন।',
      targetCount: 50,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-weekly-cp-2',
      title: 'Weekly CP Medal No.2',
      yearLabel: 'CP #2',
      icon: Icons.favorite_border_rounded,
      colors: [Color(0xFF6366F1), Color(0xFFF59E0B)],
      category: BadgeCategory.event,
      requirementText: 'Winning Top2 from Weekly CP for 5 times',
      targetCount: 5,
      stars: 2,
      tierCount: 1,
    ),
    HonorBadge(
      id: 'badge-crazy-greedy-2',
      title: 'Crazy Greedy No.2',
      yearLabel: 'GREEDY',
      crestLabel: 'Greedy',
      icon: Icons.casino_rounded,
      colors: [Color(0xFFF97316), Color(0xFFDC2626)],
      category: BadgeCategory.event,
      requirementText: 'ক্রেজি গ্রিডি ইভেন্টে টপ ২ অর্জন করুন।',
      targetCount: 5,
      stars: 3,
      tierCount: 1,
    ),
    HonorBadge(
      id: 'badge-crazy-greedy-3',
      title: 'Crazy Greedy No.3',
      yearLabel: 'GREEDY',
      crestLabel: 'Greedy',
      icon: Icons.local_fire_department_rounded,
      colors: [Color(0xFFEAB308), Color(0xFFEA580C)],
      category: BadgeCategory.event,
      requirementText: 'ক্রেজি গ্রিডি ইভেন্টে টপ ৩ অর্জন করুন।',
      targetCount: 5,
      stars: 3,
      tierCount: 1,
    ),

    // 3. গিফট (Gift)
    HonorBadge(
      id: 'badge-gift-cake',
      title: 'জন্মদিনের কেক',
      yearLabel: 'I',
      crestLabel: 'I',
      icon: Icons.cake_outlined,
      colors: [Color(0xFFF472B6), Color(0xFFF59E0B)],
      category: BadgeCategory.gift,
      requirementText: 'জন্মদিনের কেক গিফট ১০০টি সেন্ড বা রিসিভ করুন।',
      targetCount: 100,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-gift-bag',
      title: 'ভালোবাসার ব্যাগ',
      yearLabel: 'I',
      crestLabel: 'I',
      icon: Icons.shopping_bag_rounded,
      colors: [Color(0xFFEC4899), Color(0xFF8B5CF6)],
      category: BadgeCategory.gift,
      requirementText: 'ভালোবাসার ব্যাগ গিফট ১০০টি সেন্ড বা রিসিভ করুন।',
      targetCount: 100,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-gift-balloon',
      title: 'ভালোবাসার বেলুন',
      yearLabel: 'I',
      crestLabel: 'I',
      icon: Icons.favorite_rounded,
      colors: [Color(0xFFFF4D8D), Color(0xFFFB7185)],
      category: BadgeCategory.gift,
      requirementText: 'ভালোবাসার বেলুন গিফট ১০০টি সেন্ড বা রিসিভ করুন।',
      targetCount: 100,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-gift-rose',
      title: 'গোলাপ',
      yearLabel: 'I',
      crestLabel: 'I',
      icon: Icons.local_florist_rounded,
      colors: [Color(0xFFE11D48), Color(0xFFF43F5E)],
      category: BadgeCategory.gift,
      requirementText: 'গোলাপ গিফট ১০০টি সেন্ড বা রিসিভ করুন।',
      targetCount: 100,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-gift-kiss',
      title: 'কিস',
      yearLabel: 'I',
      crestLabel: 'I',
      icon: Icons.volunteer_activism_rounded,
      colors: [Color(0xFFDB2777), Color(0xFFF472B6)],
      category: BadgeCategory.gift,
      requirementText: 'কিস গিফট ১০০টি সেন্ড বা রিসিভ করুন।',
      targetCount: 100,
      tierCount: 3,
    ),
    HonorBadge(
      id: 'badge-gift-finger-heart',
      title: 'ফিঙ্গার হার্ট',
      yearLabel: 'III',
      crestLabel: 'III',
      icon: Icons.favorite_outlined,
      colors: [Color(0xFFEF4444), Color(0xFFF59E0B)],
      category: BadgeCategory.gift,
      requirementText: 'ফিঙ্গার হার্ট গিফট ৩০০টি সেন্ড বা রিসিভ করুন।',
      targetCount: 300,
      tierCount: 3,
    ),

    // 4. একটিভ (Active)
    HonorBadge(
      id: 'badge-active-funmela',
      title: 'আই লাভ Fun Star',
      yearLabel: 'ACTIVE',
      icon: Icons.event_available_rounded,
      colors: [Color(0xFF7C4DFF), Color(0xFF00D4FF)],
      category: BadgeCategory.active,
      requirementText: 'প্রতিদিন Fun Star-তে অ্যাক্টিভ থাকুন এবং চেক-ইন করুন।',
      targetCount: 7,
      tierCount: 1,
      isUnlockedByDefault: true,
    ),
  ];

  static List<HonorBadge> byCategory(BadgeCategory category) {
    return badges.where((b) => b.category == category).toList();
  }

  static const List<EntranceVehicle> vehicles = [
    EntranceVehicle(
      id: 'ride-car',
      name: 'Cyber Sports Car',
      category: 'Super Car',
      priceDiamonds: 15000,
      icon: Icons.directions_car_filled_rounded,
      colors: [Color(0xFF00D4FF), Color(0xFF2563EB)],
    ),
    EntranceVehicle(
      id: 'ride-jet',
      name: 'Golden Private Jet',
      category: 'Sky Ride',
      priceDiamonds: 50000,
      icon: Icons.flight_takeoff_rounded,
      colors: [Color(0xFFFFB300), Color(0xFFFF5722)],
    ),
    EntranceVehicle(
      id: 'ride-bike',
      name: 'Neon Superbike',
      category: 'Street',
      priceDiamonds: 8000,
      icon: Icons.two_wheeler_rounded,
      colors: [Color(0xFFFF4D8D), Color(0xFF7C4DFF)],
    ),
    EntranceVehicle(
      id: 'ride-yacht',
      name: 'Royal Aurora Yacht',
      category: 'Ocean',
      priceDiamonds: 35000,
      icon: Icons.directions_boat_filled_rounded,
      colors: [Color(0xFF10B981), Color(0xFF0284C7)],
    ),
    EntranceVehicle(
      id: 'ride-rocket',
      name: 'Galaxy Rocket',
      category: 'Mythic',
      priceDiamonds: 100000,
      icon: Icons.rocket_launch_rounded,
      colors: [Color(0xFF9333EA), Color(0xFFEC4899)],
    ),
    EntranceVehicle(
      id: 'ride-train',
      name: 'Royal Express',
      category: 'Classic',
      priceDiamonds: 12000,
      icon: Icons.directions_transit_filled_rounded,
      colors: [Color(0xFFF59E0B), Color(0xFF7C3AED)],
    ),
  ];
}

/// Represents a decorative Avatar Frame users can equip on their Profile.
class AvatarFrame {
  const AvatarFrame({
    required this.id,
    required this.name,
    required this.colors,
    required this.priceDiamonds,
  });

  final String id;
  final String name;
  final List<Color> colors;
  final int priceDiamonds;
}

abstract final class AvatarFramesCatalog {
  static const List<AvatarFrame> all = [
    AvatarFrame(
      id: 'frame-aurora',
      name: 'Aurora Halo',
      colors: [Color(0xFF00D4FF), Color(0xFF7C4DFF), Color(0xFFFF4D8D)],
      priceDiamonds: 0,
    ),
    AvatarFrame(
      id: 'frame-gold',
      name: 'Royal Gold Crown',
      colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)],
      priceDiamonds: 5000,
    ),
    AvatarFrame(
      id: 'frame-emerald',
      name: 'Emerald Nova',
      colors: [Color(0xFF10B981), Color(0xFF06B6D4)],
      priceDiamonds: 3500,
    ),
    AvatarFrame(
      id: 'frame-rose',
      name: 'Rose Blossom',
      colors: [Color(0xFFEC4899), Color(0xFFF43F5E)],
      priceDiamonds: 4000,
    ),
    AvatarFrame(
      id: 'frame-cyber-dragon',
      name: 'Cyber Dragon Halo',
      colors: [Color(0xFF06B6D4), Color(0xFF3B82F6), Color(0xFF9333EA)],
      priceDiamonds: 8500,
    ),
    AvatarFrame(
      id: 'frame-phoenix',
      name: 'Phoenix Fire Ring',
      colors: [Color(0xFFFF6B00), Color(0xFFFF0055), Color(0xFFFFD54F)],
      priceDiamonds: 12000,
    ),
    AvatarFrame(
      id: 'frame-angel-wings',
      name: 'Diamond Angel Wings',
      colors: [Color(0xFFE0F2FE), Color(0xFF38BDF8), Color(0xFFA855F7)],
      priceDiamonds: 15000,
    ),
    AvatarFrame(
      id: 'frame-svip-obsidian',
      name: 'SVIP Obsidian Crown',
      colors: [Color(0xFFFDE047), Color(0xFF7C3AED), Color(0xFFEC4899)],
      priceDiamonds: 25000,
    ),
  ];
}

/// Holds the active user's custom avatar/cover photo bytes, edited name/bio,
/// photo album, family, CP partner, close friends, equipped frame, badge & vehicle.
class ProfileCustomizationState {
  const ProfileCustomizationState({
    this.avatarBytes,
    this.coverBytes,
    this.coverVideoPath,
    this.animatedCoverTheme,
    this.svipLevel = 0,
    this.customDisplayName,
    this.customBio,
    this.equippedBadgeId = 'badge-active-funmela',
    this.equippedVehicleId = 'ride-car',
    this.equippedFrameId = 'frame-aurora',
    this.ownedFrameIds = const ['frame-aurora'],
    this.ownedVehicleIds = const ['ride-car'],
    this.familyName,
    this.cpPartnerName,
    this.closeFriends = const [],
    this.albumPhotos = const [],
    this.gender,
    this.countryCode,
    this.birthDate,
    this.interests = const [],
  });

  final Uint8List? avatarBytes;
  final Uint8List? coverBytes;
  final String? coverVideoPath;
  final String? animatedCoverTheme;
  final int svipLevel;
  final String? customDisplayName;
  final String? customBio;
  final String equippedBadgeId;
  final String equippedVehicleId;
  final String equippedFrameId;
  final List<String> ownedFrameIds;
  final List<String> ownedVehicleIds;
  final String? familyName;
  final String? cpPartnerName;
  final List<String> closeFriends;
  final List<Uint8List> albumPhotos;
  final String? gender;
  final String? countryCode;
  final DateTime? birthDate;
  final List<String> interests;

  HonorBadge get equippedBadge => BadgesAndVehiclesCatalog.badges.firstWhere(
        (b) => b.id == equippedBadgeId,
        orElse: () => BadgesAndVehiclesCatalog.badges.first,
      );

  EntranceVehicle get equippedVehicle =>
      BadgesAndVehiclesCatalog.vehicles.firstWhere(
        (v) => v.id == equippedVehicleId,
        orElse: () => BadgesAndVehiclesCatalog.vehicles.first,
      );

  AvatarFrame get equippedFrame => AvatarFramesCatalog.all.firstWhere(
        (f) => f.id == equippedFrameId,
        orElse: () => AvatarFramesCatalog.all.first,
      );

  ProfileCustomizationState copyWith({
    Uint8List? avatarBytes,
    Uint8List? coverBytes,
    bool clearCoverBytes = false,
    String? coverVideoPath,
    bool clearCoverVideo = false,
    String? animatedCoverTheme,
    bool clearAnimatedCover = false,
    int? svipLevel,
    String? customDisplayName,
    String? customBio,
    String? equippedBadgeId,
    String? equippedVehicleId,
    String? equippedFrameId,
    List<String>? ownedFrameIds,
    List<String>? ownedVehicleIds,
    String? familyName,
    String? cpPartnerName,
    List<String>? closeFriends,
    List<Uint8List>? albumPhotos,
    String? gender,
    String? countryCode,
    DateTime? birthDate,
    List<String>? interests,
  }) {
    return ProfileCustomizationState(
      avatarBytes: avatarBytes ?? this.avatarBytes,
      coverBytes: clearCoverBytes ? null : (coverBytes ?? this.coverBytes),
      coverVideoPath:
          clearCoverVideo ? null : (coverVideoPath ?? this.coverVideoPath),
      animatedCoverTheme: clearAnimatedCover
          ? null
          : (animatedCoverTheme ?? this.animatedCoverTheme),
      svipLevel: svipLevel ?? this.svipLevel,
      customDisplayName: customDisplayName ?? this.customDisplayName,
      customBio: customBio ?? this.customBio,
      equippedBadgeId: equippedBadgeId ?? this.equippedBadgeId,
      equippedVehicleId: equippedVehicleId ?? this.equippedVehicleId,
      equippedFrameId: equippedFrameId ?? this.equippedFrameId,
      ownedFrameIds: ownedFrameIds ?? this.ownedFrameIds,
      ownedVehicleIds: ownedVehicleIds ?? this.ownedVehicleIds,
      familyName: familyName ?? this.familyName,
      cpPartnerName: cpPartnerName ?? this.cpPartnerName,
      closeFriends: closeFriends ?? this.closeFriends,
      albumPhotos: albumPhotos ?? this.albumPhotos,
      gender: gender ?? this.gender,
      countryCode: countryCode ?? this.countryCode,
      birthDate: birthDate ?? this.birthDate,
      interests: interests ?? this.interests,
    );
  }
}

class ProfileCustomizationNotifier extends Notifier<ProfileCustomizationState> {
  static const String _storageKey = 'funmela_profile_customization_v1';

  @override
  ProfileCustomizationState build() {
    Future.microtask(_load);
    return const ProfileCustomizationState();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return;
      final avatarB64 = map['avatarB64'] as String?;
      state = state.copyWith(
        avatarBytes: avatarB64 != null && avatarB64.isNotEmpty
            ? base64Decode(avatarB64)
            : null,
        customDisplayName: map['customDisplayName'] as String?,
        customBio: map['customBio'] as String?,
        equippedBadgeId:
            (map['equippedBadgeId'] as String?) ?? state.equippedBadgeId,
        equippedVehicleId:
            (map['equippedVehicleId'] as String?) ?? state.equippedVehicleId,
        equippedFrameId:
            (map['equippedFrameId'] as String?) ?? state.equippedFrameId,
        ownedFrameIds: ((map['ownedFrameIds'] as List?) ?? state.ownedFrameIds)
            .whereType<String>()
            .toList(),
        ownedVehicleIds:
            ((map['ownedVehicleIds'] as List?) ?? state.ownedVehicleIds)
                .whereType<String>()
                .toList(),
        familyName: map['familyName'] as String?,
        cpPartnerName: map['cpPartnerName'] as String?,
        gender: map['gender'] as String?,
        countryCode: map['countryCode'] as String?,
        birthDate: map['birthDate'] != null
            ? DateTime.tryParse(map['birthDate'] as String)
            : null,
        coverVideoPath: map['coverVideoPath'] as String?,
        animatedCoverTheme: map['animatedCoverTheme'] as String?,
        svipLevel: (map['svipLevel'] as int?) ?? state.svipLevel,
        closeFriends: ((map['closeFriends'] as List?) ?? const [])
            .whereType<String>()
            .toList(),
      );
    } catch (_) {
      // Ignore storage errors in headless/test environments.
    }
  }

  Future<void> _save(ProfileCustomizationState next) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = <String, dynamic>{
        'customDisplayName': next.customDisplayName,
        'customBio': next.customBio,
        'equippedBadgeId': next.equippedBadgeId,
        'equippedVehicleId': next.equippedVehicleId,
        'equippedFrameId': next.equippedFrameId,
        'ownedFrameIds': next.ownedFrameIds,
        'ownedVehicleIds': next.ownedVehicleIds,
        'familyName': next.familyName,
        'cpPartnerName': next.cpPartnerName,
        'gender': next.gender,
        'countryCode': next.countryCode,
        'birthDate': next.birthDate?.toIso8601String(),
        'coverVideoPath': next.coverVideoPath,
        'animatedCoverTheme': next.animatedCoverTheme,
        'svipLevel': next.svipLevel,
        'closeFriends': next.closeFriends,
        if (next.avatarBytes != null && next.avatarBytes!.length < 350000)
          'avatarB64': base64Encode(next.avatarBytes!),
      };
      await prefs.setString(_storageKey, jsonEncode(payload));
    } catch (_) {}
  }

  void setAvatarBytes(Uint8List bytes) {
    state = state.copyWith(avatarBytes: bytes);
    _save(state);
  }

  void setCoverBytes(Uint8List bytes) {
    state = state.copyWith(
      coverBytes: bytes,
      clearCoverVideo: true,
      clearAnimatedCover: true,
    );
    _save(state);
  }

  void setCoverVideoPath(String path) {
    state = state.copyWith(
      coverVideoPath: path,
      clearCoverBytes: true,
      clearAnimatedCover: true,
    );
    _save(state);
  }

  void setAnimatedCoverTheme(String theme) {
    state = state.copyWith(
      animatedCoverTheme: theme,
      clearCoverBytes: true,
      clearCoverVideo: true,
    );
    _save(state);
  }

  void addAlbumPhoto(Uint8List bytes) {
    state = state.copyWith(albumPhotos: [...state.albumPhotos, bytes]);
  }

  void updateDetails({String? displayName, String? bio}) {
    state = state.copyWith(
      customDisplayName:
          (displayName != null && displayName.trim().isNotEmpty)
              ? displayName.trim()
              : state.customDisplayName,
      customBio: bio?.trim() ?? state.customBio,
    );
    _save(state);
  }

  /// Saves all editable fields from ProfileModifyScreen persistently.
  void updateProfileModify({
    Uint8List? avatarBytes,
    String? displayName,
    String? bio,
    String? gender,
    DateTime? birthDate,
    String? countryCode,
  }) {
    state = state.copyWith(
      avatarBytes: avatarBytes ?? state.avatarBytes,
      customDisplayName:
          (displayName != null && displayName.trim().isNotEmpty)
              ? displayName.trim()
              : state.customDisplayName,
      customBio: bio?.trim() ?? state.customBio,
      gender: gender ?? state.gender,
      birthDate: birthDate ?? state.birthDate,
      countryCode: countryCode ?? state.countryCode,
    );
    _save(state);
  }

  void setFamily(String name) {
    if (name.trim().isEmpty) return;
    state = state.copyWith(familyName: name.trim());
    _save(state);
  }

  void setCpPartner(String name) {
    if (name.trim().isEmpty) return;
    state = state.copyWith(cpPartnerName: name.trim());
    _save(state);
  }

  void addCloseFriend(String name) {
    if (name.trim().isEmpty || state.closeFriends.length >= 9) return;
    if (state.closeFriends.contains(name.trim())) return;
    state = state.copyWith(
      closeFriends: [...state.closeFriends, name.trim()],
    );
    _save(state);
  }

  /// Saves the answers collected by the first-run profile setup wizard.
  void applySetup({
    String? gender,
    String? countryCode,
    DateTime? birthDate,
    List<String>? interests,
  }) {
    state = state.copyWith(
      gender: gender,
      countryCode: countryCode,
      birthDate: birthDate,
      interests: interests,
    );
  }

  void equipBadge(String badgeId) {
    state = state.copyWith(equippedBadgeId: badgeId);
    _save(state);
  }

  void equipVehicle(String vehicleId) {
    state = state.copyWith(equippedVehicleId: vehicleId);
    _save(state);
  }

  void purchaseAndEquipVehicle(String vehicleId) {
    final nextOwned = state.ownedVehicleIds.contains(vehicleId)
        ? state.ownedVehicleIds
        : [...state.ownedVehicleIds, vehicleId];
    state = state.copyWith(
      ownedVehicleIds: nextOwned,
      equippedVehicleId: vehicleId,
    );
    _save(state);
  }

  void equipFrame(String frameId) {
    state = state.copyWith(equippedFrameId: frameId);
    _save(state);
  }

  void purchaseAndEquipFrame(String frameId) {
    final nextOwned = state.ownedFrameIds.contains(frameId)
        ? state.ownedFrameIds
        : [...state.ownedFrameIds, frameId];
    state = state.copyWith(
      ownedFrameIds: nextOwned,
      equippedFrameId: frameId,
    );
    _save(state);
  }
}

final profileCustomizationProvider =
    NotifierProvider<ProfileCustomizationNotifier, ProfileCustomizationState>(
  ProfileCustomizationNotifier.new,
);
