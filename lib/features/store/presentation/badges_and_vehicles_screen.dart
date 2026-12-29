import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/presentation/profile_customization_provider.dart';
import 'animated_store_previews.dart';
import 'badge_detail_screen.dart';

/// Fun Star Store: Luxury Badges Hall, Animated Profile Frames & Animated Entrance Vehicles.
class BadgesAndVehiclesScreen extends ConsumerStatefulWidget {
  const BadgesAndVehiclesScreen({super.key});

  @override
  ConsumerState<BadgesAndVehiclesScreen> createState() =>
      _BadgesAndVehiclesScreenState();
}

class _BadgesAndVehiclesScreenState
    extends ConsumerState<BadgesAndVehiclesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  BadgeCategory _selectedBadgeCategory = BadgeCategory.achievement;

  static const List<(BadgeCategory, String)> _badgeCategories = [
    (BadgeCategory.achievement, 'অর্জন'),
    (BadgeCategory.event, 'ইভেন্ট'),
    (BadgeCategory.gift, 'গিফট'),
    (BadgeCategory.active, 'একটিভ'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openBadgeDetail(HonorBadge badge) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BadgeDetailScreen(badge: badge),
      ),
    );
  }

  void _openMyBadgesSheet(ProfileCustomizationState custom) {
    final equipped = custom.equippedBadge;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF171936),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'আমার ব্যাজ (My Medals)',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 16),

                // 10-slot Medal Showcase Wall (5x2 grid)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF1F2450), Color(0xFF121636)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFE5B55C).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    children: [
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 10,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                        ),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return GestureDetector(
                              onTap: () {
                                Navigator.of(sheetContext).pop();
                                _openBadgeDetail(equipped);
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE5B55C),
                                    width: 1.2,
                                  ),
                                ),
                                child: Center(
                                  child: Metallic3dBadgeCrest(
                                    badge: equipped,
                                    size: 46,
                                    isColored: true,
                                  ),
                                ),
                              ),
                            );
                          }
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                            child: const Icon(
                              Icons.add_rounded,
                              color: Color(0xFFE5B55C),
                              size: 20,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'বর্তমান সক্রিয় ব্যাজ: ${equipped.title}',
                        style: const TextStyle(
                          color: Color(0xFFF3D078),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFE5B55C),
                      foregroundColor: const Color(0xFF2B1C06),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: const Text(
                      'ঠিক আছে',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final custom = ref.watch(profileCustomizationProvider);
    final strings = ref.watch(appStringsProvider);
    final authUser = ref.watch(authControllerProvider).user;
    final displayName = custom.customDisplayName?.trim().isNotEmpty == true
        ? custom.customDisplayName!
        : (authUser?.displayName ?? 'Fun Star User');
    final visibleBadges =
        BadgesAndVehiclesCatalog.byCategory(_selectedBadgeCategory);

    return Scaffold(
      backgroundColor: const Color(0xFF1B1918),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1614),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: const Text(
          'Fun Star স্টোর',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/my-items'),
            icon: const Icon(
              Icons.inventory_2_rounded,
              color: Color(0xFFFDE047),
              size: 18,
            ),
            label: const Text(
              'My Items',
              style: TextStyle(
                color: Color(0xFFFDE047),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFFF3D078),
          unselectedLabelColor: Colors.white60,
          indicatorColor: const Color(0xFFE5B55C),
          indicatorWeight: 3,
          tabs: [
            const Tab(
              icon: Icon(Icons.military_tech_rounded),
              text: 'ব্যাজ',
            ),
            const Tab(
              icon: Icon(Icons.auto_awesome_rounded),
              text: 'ফ্রেম',
            ),
            Tab(
              icon: const Icon(Icons.directions_car_filled_rounded),
              text: strings.t('vehicles_rides'),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Luxury Dark-Gold Badges Hall (অর্জন, ইভেন্ট, গিফট, একটিভ)
              Stack(
                children: [
                  // Subtle golden top glow gradient
                  Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.85),
                        radius: 1.05,
                        colors: [
                          const Color(0xFFD99B38).withValues(alpha: 0.28),
                          const Color(0xFF231D19),
                          const Color(0xFF1B1918),
                        ],
                      ),
                    ),
                  ),

                  Column(
                    children: [
                      // 4 Category Pill Tabs: অর্জন | ইভেন্ট | গিফট | একটিভ
                      Container(
                        color: const Color(0xFF171514),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: _badgeCategories.map((entry) {
                            final (cat, label) = entry;
                            final selected = _selectedBadgeCategory == cat;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => setState(
                                  () => _selectedBadgeCategory = cat,
                                ),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? const Color(0xFFE5B55C)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    label,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: selected
                                          ? const Color(0xFF2B1C06)
                                          : Colors.white.withValues(alpha: 0.85),
                                      fontSize: 14,
                                      fontWeight: selected
                                          ? FontWeight.w900
                                          : FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      // 2-Column 3D Metallic Badges Grid
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 20, 16, 96),
                          itemCount: visibleBadges.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 22,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.84,
                          ),
                          itemBuilder: (context, index) {
                            final badge = visibleBadges[index];
                            final isEquipped =
                                custom.equippedBadgeId == badge.id;
                            final showColor =
                                isEquipped || badge.isUnlockedByDefault;

                            return GestureDetector(
                              onTap: () => _openBadgeDetail(badge),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Metallic3dBadgeCrest(
                                        badge: badge,
                                        size: 118,
                                        isColored: showColor,
                                        isAnimated: isEquipped,
                                      ),
                                      if (isEquipped)
                                        Positioned(
                                          right: 2,
                                          top: 2,
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(
                                              color: Color(0xFFE5B55C),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.check_rounded,
                                              size: 14,
                                              color: Color(0xFF2B1C06),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (badge.stars > 0) ...[
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: List.generate(
                                        badge.stars,
                                        (_) => const Icon(
                                          Icons.star_rounded,
                                          color: Color(0xFFFBBF24),
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  Text(
                                    badge.title,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isEquipped
                                          ? const Color(0xFFF3D078)
                                          : Colors.white,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      height: 1.25,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  // Bottom Sticky Golden Pill Button: আমার ব্যাজ
                  Positioned(
                    left: 22,
                    right: 22,
                    bottom: 18,
                    child: SafeArea(
                      top: false,
                      child: SizedBox(
                        height: 50,
                        child: FilledButton(
                          onPressed: () => _openMyBadgesSheet(custom),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFE5B55C),
                            foregroundColor: const Color(0xFF2B1C06),
                            elevation: 8,
                            shadowColor:
                                const Color(0xFFE5B55C).withValues(alpha: 0.45),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          child: const Text(
                            'আমার ব্যাজ',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Tab 2: Animated Profile Frames Store (Preview + Buy/Equip)
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF171333), Color(0xFF110E24)],
                  ),
                ),
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: AvatarFramesCatalog.all.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (context, index) {
                    final frame = AvatarFramesCatalog.all[index];
                    final equipped = custom.equippedFrameId == frame.id;
                    final owned = frame.priceDiamonds == 0 ||
                        custom.ownedFrameIds.contains(frame.id);
                    final initials = displayName.trim().isNotEmpty
                        ? displayName.trim()[0].toUpperCase()
                        : 'F';

                    void buyOrEquipFrame() {
                      ref
                          .read(profileCustomizationProvider.notifier)
                          .purchaseAndEquipFrame(frame.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            owned
                                ? '${frame.name} — প্রোফাইলে সেট করা হয়েছে!'
                                : '${frame.name} সফলভাবে কেনা ও সেট করা হয়েছে!',
                          ),
                        ),
                      );
                    }

                    return GestureDetector(
                      onTap: () => showAnimatedFramePreviewSheet(
                        context: context,
                        frame: frame,
                        isOwned: owned,
                        isEquipped: equipped,
                        avatarBytes: custom.avatarBytes,
                        displayName: displayName,
                        onBuyOrEquip: buyOrEquipFrame,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F1A42),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: equipped
                                ? const Color(0xFFF59E0B)
                                : Colors.white.withValues(alpha: 0.12),
                            width: equipped ? 1.8 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    '3D',
                                    style: TextStyle(
                                      color: Color(0xFFFDE047),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: Colors.white.withValues(alpha: 0.7),
                                  size: 18,
                                ),
                              ],
                            ),
                            AnimatedAvatarFrameRing(
                              frame: frame,
                              size: 86,
                              avatarBytes: custom.avatarBytes,
                              initials: initials,
                            ),
                            Column(
                              children: [
                                Text(
                                  frame.name,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  frame.priceDiamonds == 0
                                      ? 'FREE'
                                      : '💎 ${frame.priceDiamonds}',
                                  style: const TextStyle(
                                    color: Color(0xFFFDE047),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () =>
                                        showAnimatedFramePreviewSheet(
                                      context: context,
                                      frame: frame,
                                      isOwned: owned,
                                      isEquipped: equipped,
                                      avatarBytes: custom.avatarBytes,
                                      displayName: displayName,
                                      onBuyOrEquip: buyOrEquipFrame,
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Colors.white24,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      minimumSize: Size.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                    ),
                                    child: const Text(
                                      'প্রিভিউ',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: FilledButton(
                                    onPressed:
                                        equipped ? null : buyOrEquipFrame,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: equipped
                                          ? Colors.white24
                                          : const Color(0xFFF59E0B),
                                      foregroundColor: const Color(0xFF2B1303),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      minimumSize: Size.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                    ),
                                    child: Text(
                                      equipped
                                          ? 'সক্রিয়'
                                          : owned
                                              ? 'সেট'
                                              : 'কিনুন',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Tab 3: Animated Entrance Vehicles / Rides (Full-Screen Preview + Buy/Equip)
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF171333), Color(0xFF110E24)],
                  ),
                ),
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: BadgesAndVehiclesCatalog.vehicles.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (context, index) {
                    final vehicle = BadgesAndVehiclesCatalog.vehicles[index];
                    final equipped = custom.equippedVehicleId == vehicle.id;
                    final owned = custom.ownedVehicleIds.contains(vehicle.id);

                    void buyOrEquipVehicle() {
                      ref
                          .read(profileCustomizationProvider.notifier)
                          .purchaseAndEquipVehicle(vehicle.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            owned
                                ? '${vehicle.name} — ${strings.t('equipped')}'
                                : '${vehicle.name} সফলভাবে কেনা ও সেট করা হয়েছে!',
                          ),
                        ),
                      );
                    }

                    return GestureDetector(
                      onTap: () => showAnimatedVehiclePreviewDialog(
                        context: context,
                        vehicle: vehicle,
                        isOwned: owned,
                        isEquipped: equipped,
                        displayName: displayName,
                        onBuyOrEquip: buyOrEquipVehicle,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F1A42),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: equipped
                                ? AppColors.primary
                                : Colors.white.withValues(alpha: 0.12),
                            width: equipped ? 1.8 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    vehicle.category,
                                    style: const TextStyle(
                                      color: Color(0xFF38BDF8),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: Colors.white.withValues(alpha: 0.75),
                                  size: 18,
                                ),
                              ],
                            ),
                            AnimatedVehicleEmblem(vehicle: vehicle, size: 78),
                            Column(
                              children: [
                                Text(
                                  vehicle.name,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '💎 ${vehicle.priceDiamonds}',
                                  style: const TextStyle(
                                    color: Color(0xFFFDE047),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () =>
                                        showAnimatedVehiclePreviewDialog(
                                      context: context,
                                      vehicle: vehicle,
                                      isOwned: owned,
                                      isEquipped: equipped,
                                      displayName: displayName,
                                      onBuyOrEquip: buyOrEquipVehicle,
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Colors.white24,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      minimumSize: Size.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                    ),
                                    child: const Text(
                                      'প্রিভিউ',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: FilledButton(
                                    onPressed:
                                        equipped ? null : buyOrEquipVehicle,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: equipped
                                          ? Colors.white24
                                          : AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      minimumSize: Size.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                    ),
                                    child: Text(
                                      equipped
                                          ? 'সক্রিয়'
                                          : owned
                                              ? 'সেট'
                                              : 'কিনুন',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
