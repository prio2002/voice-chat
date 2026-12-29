import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/room/domain/voice_room_models.dart';
import '../../features/room/presentation/voice_room_providers.dart';
import '../config/demo_showcase_config.dart';
import '../l10n/app_languages.dart';
import '../theme/app_colors.dart';

/// Fun Star Floating Midnight Pill Footer with Smooth Sliding Violet-to-Cyan
/// Active Indicator, minimalist line icons, unread pink badge on Inbox,
/// and cyan notification dot on Me — supporting all 17 languages and RTL.
class MainShell extends ConsumerWidget {
  const MainShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    (
      key: 'home',
      icon: Icons.graphic_eq_rounded,
      activeIcon: Icons.graphic_eq_rounded,
    ),
    (
      key: 'games',
      icon: Icons.sports_esports_outlined,
      activeIcon: Icons.sports_esports_rounded,
    ),
    (
      key: 'moments',
      icon: Icons.auto_awesome_outlined,
      activeIcon: Icons.auto_awesome_rounded,
    ),
    (
      key: 'messages',
      icon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_outline_rounded,
    ),
    (
      key: 'me',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_outline_rounded,
    ),
  ];

  void _onSelect(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final keptRoom = ref.watch(minimizedRoomProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              backgroundColor: const Color(0xFF130E24),
              indicatorColor: const Color(0xFF7B5CFF).withValues(alpha: 0.35),
              selectedIconTheme: const IconThemeData(color: Color(0xFF00D2FF)),
              unselectedIconTheme: const IconThemeData(
                color: Color(0xFFA8A3C4),
              ),
              selectedLabelTextStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelTextStyle: const TextStyle(
                color: Color(0xFFA8A3C4),
              ),
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onSelect,
              labelType: NavigationRailLabelType.all,
              destinations: _destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.activeIcon),
                      label: Text(strings.t(d.key)),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(width: 1, color: AppColors.border),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final currentIndex = navigationShell.currentIndex.clamp(
      0,
      _destinations.length - 1,
    );
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final inboxBadgeCount = kEnableShowcaseDemoData ? 2 : 0;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          navigationShell,
          if (keptRoom != null)
            Positioned(
              right: 14,
              bottom: 94 + bottomInset,
              child: _MinimizedRoomFloatingPill(
                room: keptRoom,
                onReopen: () {
                  ref.read(minimizedRoomProvider.notifier).clear();
                  context.push('/room/${keptRoom.id}', extra: keptRoom);
                },
                onClose: () => ref.read(minimizedRoomProvider.notifier).clear(),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, bottomInset + 10),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(35),
            border: Border.all(
              color: const Color(0xFF7C3AED).withValues(alpha: 0.55),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: const Color(0xFF6D28D9).withValues(alpha: 0.22),
                blurRadius: 16,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(34),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                color: const Color(0xFF130E24).withValues(alpha: 0.94),
                padding: const EdgeInsets.all(5),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final count = _destinations.length;
                    final slotWidth = constraints.maxWidth / count;
                    final visualIndex =
                        isRtl ? (count - 1 - currentIndex) : currentIndex;

                    return Stack(
                      children: [
                        // Smooth Sliding Glowing Violet-to-Cyan Active Pill
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          left: visualIndex * slotWidth,
                          top: 0,
                          bottom: 0,
                          width: slotWidth,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF7B5CFF),
                                  Color(0xFF3B82F6),
                                  Color(0xFF00D2FF),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(29),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00D2FF)
                                      .withValues(alpha: 0.42),
                                  blurRadius: 14,
                                  offset: const Offset(0, 2),
                                ),
                                BoxShadow(
                                  color: const Color(0xFF7B5CFF)
                                      .withValues(alpha: 0.36),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                          ),
                        ),

                        // 5 Interactive Footer Tabs
                        Row(
                          children: List.generate(count, (index) {
                            final dest = _destinations[index];
                            final selected = currentIndex == index;
                            final badgeCount =
                                index == 3 ? inboxBadgeCount : 0;
                            final showCyanDot = index == 4;

                            return Expanded(
                              child: _FloatingPillTabItem(
                                icon: selected ? dest.activeIcon : dest.icon,
                                label: strings.t(dest.key),
                                selected: selected,
                                badgeCount: badgeCount,
                                showCyanDot: showCyanDot,
                                onTap: () => _onSelect(index),
                              ),
                            );
                          }),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingPillTabItem extends StatelessWidget {
  const _FloatingPillTabItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.badgeCount,
    required this.showCyanDot,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final int badgeCount;
  final bool showCyanDot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fgColor = selected ? Colors.white : const Color(0xFFA8A3C4);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.08 : 1.0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    icon,
                    size: 24,
                    color: fgColor,
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      top: -5,
                      right: -9,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF3B7F),
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF3B7F)
                                  .withValues(alpha: 0.55),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          badgeCount > 99 ? '99+' : '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                  if (showCyanDot)
                    Positioned(
                      top: -2,
                      right: -4,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: const Color(0xFF00D2FF),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00D2FF)
                                  .withValues(alpha: 0.65),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                color: fgColor,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: 0.15,
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MinimizedRoomFloatingPill extends StatelessWidget {
  const _MinimizedRoomFloatingPill({
    required this.room,
    required this.onReopen,
    required this.onClose,
  });

  final VoiceRoomItem room;
  final VoidCallback onReopen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onReopen,
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 6, 6, 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1E1047), Color(0xFF3B1A7A)],
          ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFF14D9A2), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF14D9A2).withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF1CE2A8), Color(0xFF0FB88A)],
                ),
              ),
              child: const Icon(Icons.mic_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    room.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'LIVE • Tap to return',
                    style: TextStyle(
                      color: Color(0xFF1CE2A8),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: onClose,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: Colors.white70,
                  size: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
