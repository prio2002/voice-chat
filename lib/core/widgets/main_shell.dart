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
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    (key: 'home', icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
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
      icon: Icons.mail_outline_rounded,
      activeIcon: Icons.mail_rounded,
    ),
    (
      key: 'me',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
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
    final inboxBadgeCount = kEnableShowcaseDemoData ? 2 : 0;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          navigationShell,
          if (keptRoom != null)
            Positioned(
              right: 14,
              bottom: 102 + bottomInset,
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
      bottomNavigationBar: SizedBox(
        height: 88 + bottomInset,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // Flowing Golden + Royal Blue Luxury Wave Ribbon along the bottom edge
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 44 + bottomInset,
              child: IgnorePointer(
                child: CustomPaint(painter: _BottomGoldBlueWavePainter()),
              ),
            ),

            // Floating Crisp Pure White Pill Dock
            Positioned(
              left: 12,
              right: 12,
              bottom: bottomInset + 14,
              child: Container(
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.14),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: List.generate(_destinations.length, (index) {
                    final dest = _destinations[index];
                    final selected = currentIndex == index;
                    final badgeCount = index == 3 ? inboxBadgeCount : 0;

                    return Expanded(
                      child: _FloatingPillTabItem(
                        icon: selected ? dest.activeIcon : dest.icon,
                        label: strings.t(dest.key),
                        selected: selected,
                        badgeCount: badgeCount,
                        onTap: () => _onSelect(index),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomGoldBlueWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final goldWave = Path()
      ..moveTo(0, size.height * 0.22)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height * 0.72,
        size.width * 0.52,
        size.height * 0.36,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.02,
        size.width,
        size.height * 0.32,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      goldWave,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFFFD84D),
            Color(0xFFF59E0B),
            Color(0xFFFFE57F),
            Color(0xFFFACC15),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    final blueWave = Path()
      ..moveTo(size.width * 0.22, size.height)
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.14,
        size.width * 0.84,
        size.height * 0.62,
      )
      ..quadraticBezierTo(
        size.width * 0.94,
        size.height * 0.78,
        size.width,
        size.height * 0.55,
      )
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(
      blueWave,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0EA5E9), Color(0xFF1D4ED8), Color(0xFF0369A1)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FloatingPillTabItem extends StatelessWidget {
  const _FloatingPillTabItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.badgeCount,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = selected
        ? const Color(0xFFFFC421)
        : const Color(0xFF0F1D3A);
    final textColor = selected
        ? const Color(0xFFE5A100)
        : const Color(0xFF0F1D3A);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.12 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutBack,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    icon,
                    size: 27,
                    color: iconColor,
                    shadows: selected
                        ? [
                            Shadow(
                              color: const Color(0xFFFFC421)
                                  .withValues(alpha: 0.55),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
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
                          color: const Color(0xFFEF233C),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white, width: 1.2),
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
                ],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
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
              child: const Icon(
                Icons.mic_rounded,
                color: Colors.white,
                size: 18,
              ),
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
