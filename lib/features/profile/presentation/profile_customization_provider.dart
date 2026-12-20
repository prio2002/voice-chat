import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Represents an annual / honor badge that users can earn and equip on their profile.
class HonorBadge {
  const HonorBadge({
    required this.id,
    required this.title,
    required this.yearLabel,
    required this.icon,
    required this.colors,
  });

  final String id;
  final String title;
  final String yearLabel;
  final IconData icon;
  final List<Color> colors;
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
    HonorBadge(
      id: 'badge-2026',
      title: '2026 Voice Champion',
      yearLabel: '2026',
      icon: Icons.workspace_premium_rounded,
      colors: [Color(0xFF7C4DFF), Color(0xFF00D4FF)],
    ),
    HonorBadge(
      id: 'badge-2025',
      title: '2025 Party Legend',
      yearLabel: '2025',
      icon: Icons.military_tech_rounded,
      colors: [Color(0xFFFF9800), Color(0xFFFF4D8D)],
    ),
    HonorBadge(
      id: 'badge-2024',
      title: '2024 Founding Star',
      yearLabel: '2024',
      icon: Icons.auto_awesome_rounded,
      colors: [Color(0xFF10B981), Color(0xFF06B6D4)],
    ),
    HonorBadge(
      id: 'badge-host',
      title: 'Verified Room Host',
      yearLabel: 'HOST',
      icon: Icons.mic_rounded,
      colors: [Color(0xFFEC4899), Color(0xFF8B5CF6)],
    ),
    HonorBadge(
      id: 'badge-svip',
      title: 'Aurora SVIP Crown',
      yearLabel: 'SVIP',
      icon: Icons.diamond_rounded,
      colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    ),
  ];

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
  ];
}

/// Holds the active user's custom avatar/cover photo bytes, edited name/bio,
/// photo album, family, CP partner, close friends, equipped frame, badge & vehicle.
class ProfileCustomizationState {
  const ProfileCustomizationState({
    this.avatarBytes,
    this.coverBytes,
    this.customDisplayName,
    this.customBio,
    this.equippedBadgeId = 'badge-2026',
    this.equippedVehicleId = 'ride-car',
    this.equippedFrameId = 'frame-aurora',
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
  final String? customDisplayName;
  final String? customBio;
  final String equippedBadgeId;
  final String equippedVehicleId;
  final String equippedFrameId;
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
    String? customDisplayName,
    String? customBio,
    String? equippedBadgeId,
    String? equippedVehicleId,
    String? equippedFrameId,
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
      coverBytes: coverBytes ?? this.coverBytes,
      customDisplayName: customDisplayName ?? this.customDisplayName,
      customBio: customBio ?? this.customBio,
      equippedBadgeId: equippedBadgeId ?? this.equippedBadgeId,
      equippedVehicleId: equippedVehicleId ?? this.equippedVehicleId,
      equippedFrameId: equippedFrameId ?? this.equippedFrameId,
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
  @override
  ProfileCustomizationState build() => const ProfileCustomizationState();

  void setAvatarBytes(Uint8List bytes) {
    state = state.copyWith(avatarBytes: bytes);
  }

  void setCoverBytes(Uint8List bytes) {
    state = state.copyWith(coverBytes: bytes);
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
  }

  void setFamily(String name) {
    if (name.trim().isEmpty) return;
    state = state.copyWith(familyName: name.trim());
  }

  void setCpPartner(String name) {
    if (name.trim().isEmpty) return;
    state = state.copyWith(cpPartnerName: name.trim());
  }

  void addCloseFriend(String name) {
    if (name.trim().isEmpty || state.closeFriends.length >= 9) return;
    if (state.closeFriends.contains(name.trim())) return;
    state = state.copyWith(
      closeFriends: [...state.closeFriends, name.trim()],
    );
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
  }

  void equipVehicle(String vehicleId) {
    state = state.copyWith(equippedVehicleId: vehicleId);
  }

  void equipFrame(String frameId) {
    state = state.copyWith(equippedFrameId: frameId);
  }
}

final profileCustomizationProvider =
    NotifierProvider<ProfileCustomizationNotifier, ProfileCustomizationState>(
  ProfileCustomizationNotifier.new,
);
