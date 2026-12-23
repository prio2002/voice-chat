import 'package:material_ui/material_ui.dart';

/// Data model for Room Animated Wallpapers (Free + Diamond Premium).
class RoomWallpaperOption {
  const RoomWallpaperOption({
    required this.id,
    required this.name,
    required this.asset,
    required this.diamondPrice,
    required this.scrim,
    this.isAnimated = true,
  });

  final String id;
  final String name;
  final String asset;
  final int diamondPrice;
  final List<Color> scrim;
  final bool isAnimated;

  bool get isFree => diamondPrice == 0;
}

/// Data model for Animated Profile Badges & Animated Entry Vehicles.
class RoomCosmeticItem {
  const RoomCosmeticItem({
    required this.id,
    required this.name,
    required this.emoji,
    required this.diamondPrice,
    required this.glowColor,
    required this.category,
  });

  final String id;
  final String name;
  final String emoji;
  final int diamondPrice;
  final Color glowColor;
  final String category; // 'badge' | 'vehicle'

  bool get isFree => diamondPrice == 0;
}

const List<RoomWallpaperOption> kRoomWallpapers = [
  RoomWallpaperOption(
    id: 'wp_aurora',
    name: 'Aurora Stage',
    asset: 'assets/images/rooms/music.jpg',
    diamondPrice: 0,
    scrim: [Color(0x99120A2A), Color(0xCC160B2E), Color(0xE60B0618)],
  ),
  RoomWallpaperOption(
    id: 'wp_party',
    name: 'Party Glow',
    asset: 'assets/images/rooms/party.jpg',
    diamondPrice: 0,
    scrim: [Color(0x99240E33), Color(0xCC1B0A29), Color(0xE60D0618)],
  ),
  RoomWallpaperOption(
    id: 'wp_butterfly',
    name: 'Butterfly Lounge',
    asset: 'assets/images/rooms/butterfly.jpg',
    diamondPrice: 0,
    scrim: [Color(0x990D1836), Color(0xCC121433), Color(0xE6090A1C)],
  ),
  RoomWallpaperOption(
    id: 'wp_adda_vip',
    name: 'Royal Palace',
    asset: 'assets/images/rooms/adda.jpg',
    diamondPrice: 200,
    scrim: [Color(0x992E1038), Color(0xCC1C0B2E), Color(0xE60A0514)],
  ),
  RoomWallpaperOption(
    id: 'wp_gaming_vip',
    name: 'Galaxy Nebula',
    asset: 'assets/images/rooms/gaming.jpg',
    diamondPrice: 500,
    scrim: [Color(0x99081B3A), Color(0xCC0D1233), Color(0xE6060818)],
  ),
  RoomWallpaperOption(
    id: 'wp_morning_vip',
    name: 'Golden Sunset',
    asset: 'assets/images/rooms/morning.jpg',
    diamondPrice: 1000,
    scrim: [Color(0x99381F0B), Color(0xCC241208), Color(0xE6100804)],
  ),
];

const List<RoomCosmeticItem> kAnimatedBadges = [
  RoomCosmeticItem(
    id: 'badge_star',
    name: 'Starter Star',
    emoji: '⭐',
    diamondPrice: 0,
    glowColor: Color(0xFF38BDF8),
    category: 'badge',
  ),
  RoomCosmeticItem(
    id: 'badge_heart',
    name: 'Voice Lover',
    emoji: '💜',
    diamondPrice: 0,
    glowColor: Color(0xFFA855F7),
    category: 'badge',
  ),
  RoomCosmeticItem(
    id: 'badge_crown',
    name: 'Royal Crown',
    emoji: '👑',
    diamondPrice: 150,
    glowColor: Color(0xFFF59E0B),
    category: 'badge',
  ),
  RoomCosmeticItem(
    id: 'badge_phoenix',
    name: 'SVIP Phoenix',
    emoji: '🔥',
    diamondPrice: 400,
    glowColor: Color(0xFFEF4444),
    category: 'badge',
  ),
  RoomCosmeticItem(
    id: 'badge_king',
    name: 'King of Mic',
    emoji: '💎',
    diamondPrice: 800,
    glowColor: Color(0xFF06B6D4),
    category: 'badge',
  ),
];

const List<RoomCosmeticItem> kAnimatedVehicles = [
  RoomCosmeticItem(
    id: 'veh_scooter',
    name: 'City Scooter',
    emoji: '🛵',
    diamondPrice: 0,
    glowColor: Color(0xFF22C55E),
    category: 'vehicle',
  ),
  RoomCosmeticItem(
    id: 'veh_car',
    name: 'Neon Sports Car',
    emoji: '🏎️',
    diamondPrice: 500,
    glowColor: Color(0xFF06B6D4),
    category: 'vehicle',
  ),
  RoomCosmeticItem(
    id: 'veh_dragon',
    name: 'Golden Dragon',
    emoji: '🐉',
    diamondPrice: 1200,
    glowColor: Color(0xFFF59E0B),
    category: 'vehicle',
  ),
  RoomCosmeticItem(
    id: 'veh_yacht',
    name: 'Royal Yacht',
    emoji: '🛥️',
    diamondPrice: 2500,
    glowColor: Color(0xFF8B5CF6),
    category: 'vehicle',
  ),
];

/// Seat Action Bottom Sheet matching the user's exact reference:
/// Lock / Unlock, Lock All / Unlock All, On mic / Leave mic, Invite,
/// plus Mute Mic and Kick User when occupied.
Future<void> showSeatActionSheet({
  required BuildContext context,
  required int seatNumber,
  required bool isLocked,
  required bool allLocked,
  required bool isOccupied,
  required bool isCurrentUserOnSeat,
  required bool isMuted,
  required VoidCallback onToggleLock,
  required VoidCallback onToggleLockAll,
  required VoidCallback onToggleMicSeat,
  required VoidCallback onInvite,
  VoidCallback? onToggleMuteSeat,
  VoidCallback? onKickUser,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _SeatActionIcon(
                    icon: isLocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                    label: isLocked ? 'Unlock' : 'Lock',
                    onTap: () {
                      Navigator.pop(ctx);
                      onToggleLock();
                    },
                  ),
                  _SeatActionIcon(
                    icon: allLocked ? Icons.lock_open_outlined : Icons.enhanced_encryption_rounded,
                    label: allLocked ? 'Unlock All' : 'Lock All',
                    onTap: () {
                      Navigator.pop(ctx);
                      onToggleLockAll();
                    },
                  ),
                  _SeatActionIcon(
                    icon: isCurrentUserOnSeat ? Icons.mic_off_rounded : Icons.mic_rounded,
                    label: isCurrentUserOnSeat ? 'Leave mic' : 'On mic',
                    onTap: () {
                      Navigator.pop(ctx);
                      onToggleMicSeat();
                    },
                  ),
                  _SeatActionIcon(
                    icon: Icons.person_add_alt_1_rounded,
                    label: 'Invite',
                    onTap: () {
                      Navigator.pop(ctx);
                      onInvite();
                    },
                  ),
                ],
              ),
              if (isOccupied) ...[
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (onToggleMuteSeat != null)
                      _SeatActionIcon(
                        icon: isMuted ? Icons.volume_up_rounded : Icons.mic_off_outlined,
                        label: isMuted ? 'Unmute Mic' : 'Mute Mic',
                        color: const Color(0xFFF59E0B),
                        onTap: () {
                          Navigator.pop(ctx);
                          onToggleMuteSeat();
                        },
                      ),
                    if (onKickUser != null)
                      _SeatActionIcon(
                        icon: Icons.person_remove_rounded,
                        label: 'Kick Out',
                        color: const Color(0xFFEF4444),
                        onTap: () {
                          Navigator.pop(ctx);
                          onKickUser();
                        },
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class _SeatActionIcon extends StatelessWidget {
  const _SeatActionIcon({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = const Color(0xFF475569),
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 28, color: color),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Room Studio & Shop Bottom Sheet:
/// - Room Profile Picture + Privacy (Public vs Followers Only + Room Lock)
/// - Animated Wallpapers (Free + Diamond Premium)
/// - Animated Badges (Free + Diamond Premium)
/// - Animated Vehicles (Free + Diamond Premium)
/// - Direct Google Play Diamond Store button when Diamonds are needed.
Future<void> showRoomCustomizationSheet({
  required BuildContext context,
  required int diamondBalance,
  required bool followersOnly,
  required bool roomLocked,
  required String selectedAvatarAsset,
  required int selectedWallpaperIndex,
  required Set<String> ownedIds,
  required String equippedBadgeId,
  required String equippedVehicleId,
  required ValueChanged<bool> onFollowersOnlyChanged,
  required ValueChanged<bool> onRoomLockedChanged,
  required ValueChanged<String> onAvatarSelected,
  required ValueChanged<int> onWallpaperSelected,
  required ValueChanged<RoomWallpaperOption> onBuyWallpaper,
  required ValueChanged<RoomCosmeticItem> onSelectOrBuyCosmetic,
  required VoidCallback onOpenGooglePlayDiamondStore,
}) {
  const avatarPresets = [
    'assets/images/rooms/music.jpg',
    'assets/images/rooms/party.jpg',
    'assets/images/rooms/butterfly.jpg',
    'assets/images/rooms/adda.jpg',
    'assets/images/rooms/gaming.jpg',
    'assets/images/rooms/morning.jpg',
  ];

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF140D29),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return DefaultTabController(
        length: 4,
        child: StatefulBuilder(
          builder: (ctx, setModalState) {
            return SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.72,
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Row(
                      children: [
                        const Text(
                          'Room Studio & Shop',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () {
                            Navigator.pop(ctx);
                            onOpenGooglePlayDiamondStore();
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF7138F5), Color(0xFF2563EB)],
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                const Text('💎', style: TextStyle(fontSize: 13)),
                                const SizedBox(width: 4),
                                Text(
                                  '$diamondBalance +',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const TabBar(
                    isScrollable: true,
                    indicatorColor: Color(0xFF7138F5),
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white54,
                    tabs: [
                      Tab(text: 'Room & Privacy'),
                      Tab(text: 'Wallpapers'),
                      Tab(text: 'Badges'),
                      Tab(text: 'Vehicles'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        // 1. Room Profile Pic & Privacy
                        ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            const Text(
                              'Room Profile Picture',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 68,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: avatarPresets.length,
                                separatorBuilder: (_, _) => const SizedBox(width: 10),
                                itemBuilder: (_, i) {
                                  final path = avatarPresets[i];
                                  final selected = path == selectedAvatarAsset;
                                  return GestureDetector(
                                    onTap: () {
                                      onAvatarSelected(path);
                                      setModalState(() {});
                                    },
                                    child: Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: selected
                                              ? const Color(0xFF00E5FF)
                                              : Colors.white24,
                                          width: selected ? 2.5 : 1,
                                        ),
                                        image: DecorationImage(
                                          image: AssetImage(path),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 18),
                            SwitchListTile(
                              value: followersOnly,
                              activeThumbColor: const Color(0xFF7138F5),
                              title: const Text(
                                'Followers Only Access',
                                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                followersOnly
                                    ? 'শুধুমাত্র আপনার অনুসরণকারীরা ঢুকতে পারবে'
                                    : 'Public: সবাই রুমে ঢুকতে পারবে',
                                style: const TextStyle(color: Colors.white60, fontSize: 12),
                              ),
                              onChanged: (v) {
                                onFollowersOnlyChanged(v);
                                setModalState(() {});
                              },
                            ),
                            SwitchListTile(
                              value: roomLocked,
                              activeThumbColor: const Color(0xFFF59E0B),
                              title: const Text(
                                'Lock Room Entrance',
                                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                              subtitle: const Text(
                                'রুম লক রাখলে নতুন কেউ অনুমতি ছাড়া ঢুকতে পারবে না',
                                style: TextStyle(color: Colors.white60, fontSize: 12),
                              ),
                              onChanged: (v) {
                                onRoomLockedChanged(v);
                                setModalState(() {});
                              },
                            ),
                          ],
                        ),

                        // 2. Animated Wallpapers (Free + Diamond)
                        GridView.builder(
                          padding: const EdgeInsets.all(14),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.15,
                          ),
                          itemCount: kRoomWallpapers.length,
                          itemBuilder: (_, i) {
                            final wp = kRoomWallpapers[i];
                            final unlocked = wp.isFree || ownedIds.contains(wp.id);
                            final active = i == selectedWallpaperIndex;
                            return GestureDetector(
                              onTap: () {
                                if (unlocked) {
                                  onWallpaperSelected(i);
                                  Navigator.pop(ctx);
                                } else {
                                  onBuyWallpaper(wp);
                                  Navigator.pop(ctx);
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: active ? const Color(0xFF00E5FF) : Colors.white24,
                                    width: active ? 2.5 : 1,
                                  ),
                                  image: DecorationImage(
                                    image: AssetImage(wp.asset),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [Colors.transparent, Colors.black87],
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Align(
                                        alignment: Alignment.topRight,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: unlocked
                                                ? const Color(0xFF10B981)
                                                : const Color(0xFF7138F5),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            unlocked ? 'FREE / OWNED' : '💎 ${wp.diamondPrice}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '✨ ${wp.name}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        // 3. Animated Badges
                        _CosmeticGrid(
                          items: kAnimatedBadges,
                          ownedIds: ownedIds,
                          equippedId: equippedBadgeId,
                          onTap: (item) {
                            onSelectOrBuyCosmetic(item);
                            Navigator.pop(ctx);
                          },
                        ),

                        // 4. Animated Vehicles
                        _CosmeticGrid(
                          items: kAnimatedVehicles,
                          ownedIds: ownedIds,
                          equippedId: equippedVehicleId,
                          onTap: (item) {
                            onSelectOrBuyCosmetic(item);
                            Navigator.pop(ctx);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

class _CosmeticGrid extends StatelessWidget {
  const _CosmeticGrid({
    required this.items,
    required this.ownedIds,
    required this.equippedId,
    required this.onTap,
  });

  final List<RoomCosmeticItem> items;
  final Set<String> ownedIds;
  final String equippedId;
  final ValueChanged<RoomCosmeticItem> onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(14),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.25,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final item = items[i];
        final unlocked = item.isFree || ownedIds.contains(item.id);
        final equipped = item.id == equippedId;
        return GestureDetector(
          onTap: () => onTap(item),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: equipped ? item.glowColor : Colors.white12,
                width: equipped ? 2 : 1,
              ),
              boxShadow: equipped
                  ? [
                      BoxShadow(
                        color: item.glowColor.withValues(alpha: 0.35),
                        blurRadius: 12,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(item.emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(height: 6),
                Text(
                  item.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  equipped
                      ? '✓ Equipped'
                      : unlocked
                          ? 'Tap to Equip (Free)'
                          : '💎 ${item.diamondPrice}',
                  style: TextStyle(
                    color: equipped ? const Color(0xFF34D399) : Colors.amberAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
