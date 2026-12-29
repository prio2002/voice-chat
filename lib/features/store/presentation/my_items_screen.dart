import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/presentation/profile_customization_provider.dart';
import 'animated_store_previews.dart';
import 'badge_detail_screen.dart';

/// Fun Star "My Items" (আমার আইটেম / Backpack) screen where users view,
/// preview, and equip all their owned Profile Frames, Vehicles, Badges & Themes.
class MyItemsScreen extends ConsumerStatefulWidget {
  const MyItemsScreen({super.key});

  @override
  ConsumerState<MyItemsScreen> createState() => _MyItemsScreenState();
}

class _MyItemsScreenState extends ConsumerState<MyItemsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final custom = ref.watch(profileCustomizationProvider);
    final authUser = ref.watch(authControllerProvider).user;
    final displayName = custom.customDisplayName?.trim().isNotEmpty == true
        ? custom.customDisplayName!
        : (authUser?.displayName ?? 'Fun Star User');
    final initials = displayName.trim().isNotEmpty
        ? displayName.trim()[0].toUpperCase()
        : 'F';

    final ownedFrames = AvatarFramesCatalog.all
        .where(
          (f) => f.priceDiamonds == 0 || custom.ownedFrameIds.contains(f.id),
        )
        .toList();

    final ownedVehicles = BadgesAndVehiclesCatalog.vehicles
        .where((v) => custom.ownedVehicleIds.contains(v.id))
        .toList();

    final ownedBadges = BadgesAndVehiclesCatalog.badges
        .where(
          (b) => b.isUnlockedByDefault || b.id == custom.equippedBadgeId,
        )
        .toList();

    final totalOwnedCount =
        ownedFrames.length + ownedVehicles.length + ownedBadges.length + 2;

    return Scaffold(
      backgroundColor: const Color(0xFF131026),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1538),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: const Text(
          'My Items (আমার আইটেম)',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.store),
            icon: const Icon(
              Icons.storefront_rounded,
              color: Color(0xFFFDE047),
              size: 18,
            ),
            label: const Text(
              'স্টোর',
              style: TextStyle(
                color: Color(0xFFFDE047),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: false,
          labelColor: const Color(0xFFFDE047),
          unselectedLabelColor: Colors.white60,
          indicatorColor: const Color(0xFFF59E0B),
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
          tabs: [
            Tab(text: 'ফ্রেম (${ownedFrames.length})'),
            Tab(text: 'রাইড (${ownedVehicles.length})'),
            Tab(text: 'ব্যাজ (${ownedBadges.length})'),
            const Tab(text: 'থিম (2)'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Active Equipped Summary Strip
          Container(
            margin: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF281E5A), Color(0xFF4C1D95)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFFFDE047).withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                AnimatedAvatarFrameRing(
                  frame: custom.equippedFrame,
                  size: 62,
                  avatarBytes: custom.avatarBytes,
                  initials: initials,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'মোট সংগ্রহ: $totalOwnedCount টি আইটেম',
                        style: const TextStyle(
                          color: Color(0xFFFDE047),
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'ফ্রেম: ${custom.equippedFrame.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'যানবাহন: ${custom.equippedVehicle.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // 1. Owned Animated Profile Frames
                ownedFrames.isEmpty
                    ? _EmptyItemsPrompt(
                        message: 'কোনো প্রোফাইল ফ্রেম নেই। স্টোর থেকে কিনুন!',
                        onOpenStore: () => context.push(AppRoutes.store),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: ownedFrames.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.74,
                        ),
                        itemBuilder: (context, index) {
                          final frame = ownedFrames[index];
                          final equipped = custom.equippedFrameId == frame.id;
                          return Container(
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
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: equipped
                                          ? const Color(0xFF10B981)
                                          : Colors.white.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      equipped ? 'সক্রিয়' : 'সংগৃহীত',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                AnimatedAvatarFrameRing(
                                  frame: frame,
                                  size: 86,
                                  avatarBytes: custom.avatarBytes,
                                  initials: initials,
                                ),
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
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () =>
                                            showAnimatedFramePreviewSheet(
                                          context: context,
                                          frame: frame,
                                          isOwned: true,
                                          isEquipped: equipped,
                                          avatarBytes: custom.avatarBytes,
                                          displayName: displayName,
                                          onBuyOrEquip: () => ref
                                              .read(
                                                profileCustomizationProvider
                                                    .notifier,
                                              )
                                              .equipFrame(frame.id),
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
                                          style: TextStyle(fontSize: 11),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: FilledButton(
                                        onPressed: equipped
                                            ? null
                                            : () {
                                                ref
                                                    .read(
                                                      profileCustomizationProvider
                                                          .notifier,
                                                    )
                                                    .equipFrame(frame.id);
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      '${frame.name} প্রোফাইলে সেট করা হয়েছে!',
                                                    ),
                                                  ),
                                                );
                                              },
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFF59E0B),
                                          foregroundColor:
                                              const Color(0xFF2B1303),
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
                                          equipped ? 'সক্রিয়' : 'সেট',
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
                          );
                        },
                      ),

                // 2. Owned Animated Vehicles
                ownedVehicles.isEmpty
                    ? _EmptyItemsPrompt(
                        message: 'কোনো যানবাহন নেই। স্টোর থেকে কিনুন!',
                        onOpenStore: () => context.push(AppRoutes.store),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: ownedVehicles.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.74,
                        ),
                        itemBuilder: (context, index) {
                          final vehicle = ownedVehicles[index];
                          final equipped =
                              custom.equippedVehicleId == vehicle.id;
                          return Container(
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
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: equipped
                                          ? const Color(0xFF10B981)
                                          : Colors.white.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      equipped ? 'সক্রিয়' : 'সংগৃহীত',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                AnimatedVehicleEmblem(
                                  vehicle: vehicle,
                                  size: 78,
                                ),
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
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () =>
                                            showAnimatedVehiclePreviewDialog(
                                          context: context,
                                          vehicle: vehicle,
                                          isOwned: true,
                                          isEquipped: equipped,
                                          displayName: displayName,
                                          onBuyOrEquip: () => ref
                                              .read(
                                                profileCustomizationProvider
                                                    .notifier,
                                              )
                                              .equipVehicle(vehicle.id),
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
                                          style: TextStyle(fontSize: 11),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: FilledButton(
                                        onPressed: equipped
                                            ? null
                                            : () {
                                                ref
                                                    .read(
                                                      profileCustomizationProvider
                                                          .notifier,
                                                    )
                                                    .equipVehicle(vehicle.id);
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      '${vehicle.name} সক্রিয় করা হয়েছে!',
                                                    ),
                                                  ),
                                                );
                                              },
                                        style: FilledButton.styleFrom(
                                          backgroundColor: AppColors.primary,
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
                                          equipped ? 'সক্রিয়' : 'সেট',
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
                          );
                        },
                      ),

                // 3. Owned Badges
                GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: ownedBadges.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemBuilder: (context, index) {
                    final badge = ownedBadges[index];
                    final equipped = custom.equippedBadgeId == badge.id;
                    return GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => BadgeDetailScreen(badge: badge),
                        ),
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
                            Metallic3dBadgeCrest(
                              badge: badge,
                              size: 76,
                              isColored: true,
                            ),
                            Text(
                              badge.title,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: equipped
                                    ? null
                                    : () => ref
                                        .read(
                                          profileCustomizationProvider.notifier,
                                        )
                                        .equipBadge(badge.id),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFF59E0B),
                                  foregroundColor: const Color(0xFF2B1303),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  minimumSize: Size.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                                child: Text(
                                  equipped ? 'সক্রিয়' : 'সেট করুন',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                // 4. Owned Free Room Themes & Wallpapers
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _OwnedThemeTile(
                      title: 'Royal Midnight Stage',
                      subtitle: 'ফ্রি ভয়েস রুম ওয়ালপেপার • স্থায়ী (Permanent)',
                      colors: const [Color(0xFF2E1065), Color(0xFF1E1B4B)],
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'আপনার ভয়েস রুমের সেটিংস থেকে যেকোনো সময় এই থিমটি অ্যাপ্লাই করতে পারবেন।',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _OwnedThemeTile(
                      title: 'Aurora Starlight Lounge',
                      subtitle: 'ফ্রি ভয়েস রুম ওয়ালপেপার • স্থায়ী (Permanent)',
                      colors: const [Color(0xFF0F172A), Color(0xFF0284C7)],
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'আপনার ভয়েস রুমের সেটিংস থেকে যেকোনো সময় এই থিমটি অ্যাপ্লাই করতে পারবেন।',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => context.push(AppRoutes.store),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFF59E0B),
                        foregroundColor: const Color(0xFF2B1303),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.storefront_rounded),
                      label: const Text(
                        'স্টোর থেকে আরও আইটেম কিনুন',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyItemsPrompt extends StatelessWidget {
  const _EmptyItemsPrompt({
    required this.message,
    required this.onOpenStore,
  });

  final String message;
  final VoidCallback onOpenStore;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              color: Colors.white38,
              size: 56,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onOpenStore,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFF59E0B),
                foregroundColor: const Color(0xFF2B1303),
              ),
              child: const Text(
                'স্টোরে যান',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OwnedThemeTile extends StatelessWidget {
  const _OwnedThemeTile({
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          children: [
            const Icon(Icons.wallpaper_rounded, color: Colors.white, size: 34),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.check_circle_rounded, color: Color(0xFF34D399)),
          ],
        ),
      ),
    );
  }
}
