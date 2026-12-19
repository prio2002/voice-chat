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

/// Holds the active user's custom avatar photo bytes, edited name/bio,
/// equipped Year Badge, and equipped Entrance Vehicle.
class ProfileCustomizationState {
  const ProfileCustomizationState({
    this.avatarBytes,
    this.customDisplayName,
    this.customBio,
    this.equippedBadgeId = 'badge-2026',
    this.equippedVehicleId = 'ride-car',
  });

  final Uint8List? avatarBytes;
  final String? customDisplayName;
  final String? customBio;
  final String equippedBadgeId;
  final String equippedVehicleId;

  HonorBadge get equippedBadge => BadgesAndVehiclesCatalog.badges.firstWhere(
        (b) => b.id == equippedBadgeId,
        orElse: () => BadgesAndVehiclesCatalog.badges.first,
      );

  EntranceVehicle get equippedVehicle =>
      BadgesAndVehiclesCatalog.vehicles.firstWhere(
        (v) => v.id == equippedVehicleId,
        orElse: () => BadgesAndVehiclesCatalog.vehicles.first,
      );

  ProfileCustomizationState copyWith({
    Uint8List? avatarBytes,
    String? customDisplayName,
    String? customBio,
    String? equippedBadgeId,
    String? equippedVehicleId,
  }) {
    return ProfileCustomizationState(
      avatarBytes: avatarBytes ?? this.avatarBytes,
      customDisplayName: customDisplayName ?? this.customDisplayName,
      customBio: customBio ?? this.customBio,
      equippedBadgeId: equippedBadgeId ?? this.equippedBadgeId,
      equippedVehicleId: equippedVehicleId ?? this.equippedVehicleId,
    );
  }
}

class ProfileCustomizationNotifier extends Notifier<ProfileCustomizationState> {
  @override
  ProfileCustomizationState build() => const ProfileCustomizationState();

  void setAvatarBytes(Uint8List bytes) {
    state = state.copyWith(avatarBytes: bytes);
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

  void equipBadge(String badgeId) {
    state = state.copyWith(equippedBadgeId: badgeId);
  }

  void equipVehicle(String vehicleId) {
    state = state.copyWith(equippedVehicleId: vehicleId);
  }
}

final profileCustomizationProvider =
    NotifierProvider<ProfileCustomizationNotifier, ProfileCustomizationState>(
  ProfileCustomizationNotifier.new,
);
