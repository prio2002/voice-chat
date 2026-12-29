import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/room/domain/voice_room_models.dart';
import '../../features/room/presentation/voice_room_providers.dart';
import '../l10n/app_languages.dart';
import '../theme/app_colors.dart';

/// Original Fun Star Royal Amethyst & Gold Velvet 3D Medallion Footer.
///
/// Full-width luxury silk-wave bottom bar with a shimmering golden top rim,
/// custom 3D-styled gemstone medallion icons, elevated active golden crest,
/// and live unread badge support across all 17 languages.
class MainShell extends ConsumerWidget {
  const MainShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    (
      key: 'home',
      icon: Icons.home_rounded,
      activeIcon: Icons.workspace_premium_rounded,
      gradient: [Color(0xFFFFE082), Color(0xFFF59E0B), Color(0xFFB45309)],
      badge: 0,
    ),
    (
      key: 'games',
      icon: Icons.sports_esports_rounded,
      activeIcon: Icons.sports_esports_rounded,
      gradient: [Color(0xFF67E8F9), Color(0xFF06B6D4), Color(0xFF1D4ED8)],
      badge: 0,
    ),
    (
      key: 'moments',
      icon: Icons.explore_rounded,
      activeIcon: Icons.explore_rounded,
      gradient: [Color(0xFFFDE68A), Color(0xFFF97316), Color(0xFFBE185D)],
      badge: 0,
    ),
    (
      key: 'messages',
      icon: Icons.mark_email_unread_rounded,
      activeIcon: Icons.mark_email_read_rounded,
      gradient: [Color(0xFFF9A8D4), Color(0xFFEC4899), Color(0xFF7E22CE)],
      badge: 0,
    ),
    (
      key: 'me',
      icon: Icons.person_rounded,
      activeIcon: Icons.person_rounded,
      gradient: [Color(0xFFC4B5FD), Color(0xFF7C3AED), Color(0xFF312E81)],
      badge: 0,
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
              backgroundColor: const Color(0xFF14092E),
              indicatorColor: AppColors.primary.withValues(alpha: 0.32),
              selectedIconTheme: const IconThemeData(color: Color(0xFFFFD54F)),
              unselectedIconTheme: IconThemeData(
                color: Colors.white.withValues(alpha: 0.7),
              ),
              selectedLabelTextStyle: const TextStyle(
                color: Color(0xFFFFD54F),
                fontWeight: FontWeight.w800,
              ),
              unselectedLabelTextStyle: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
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
      bottomNavigationBar: SizedBox(
        height: 82 + bottomInset,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            // Full-width Royal Amethyst Velvet Bar with Golden Top Rim & Silk Wave
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 68 + bottomInset,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF2E1065),
                      Color(0xFF1A0B3B),
                      Color(0xFF120729),
                    ],
                  ),
                  border: const Border(
                    top: BorderSide(
                      color: Color(0xFFF59E0B),
                      width: 1.5,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7C3AED).withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: CustomPaint(
                  painter: _RoyalSilkWavePainter(),
                ),
              ),
            ),

            // 5 Elevated 3D Medallion Navigation Items
            Positioned(
              left: 0,
              right: 0,
              bottom: bottomInset + 4,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(_destinations.length, (index) {
                  final dest = _destinations[index];
                  final selected = navigationShell.currentIndex == index;

                  return Expanded(
                    child: _RoyalMedallionTab(
                      icon: selected ? dest.activeIcon : dest.icon,
                      label: strings.t(dest.key),
                      gradientColors: dest.gradient,
                      selected: selected,
                      badgeCount: dest.badge,
                      onTap: () => _onSelect(index),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoyalMedallionTab extends StatelessWidget {
  const _RoyalMedallionTab({
    required this.icon,
    required this.label,
    required this.gradientColors,
    required this.selected,
    required this.badgeCount,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final List<Color> gradientColors;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            transform: Matrix4.translationValues(0, selected ? -10 : 0, 0),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 3D Metallic Medallion Emblem
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: selected ? 46 : 36,
                  height: selected ? 46 : 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: selected
                          ? const [
                              Color(0xFFFFF3C4),
                              Color(0xFFF59E0B),
                              Color(0xFF92400E),
                            ]
                          : gradientColors,
                    ),
                    border: Border.all(
                      color: selected
                          ? const Color(0xFFFFF8E1)
                          : Colors.white.withValues(alpha: 0.35),
                      width: selected ? 2.2 : 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (selected
                                ? const Color(0xFFF59E0B)
                                : gradientColors[1])
                            .withValues(alpha: selected ? 0.65 : 0.3),
                        blurRadius: selected ? 14 : 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: const Alignment(-0.3, -0.35),
                        colors: selected
                            ? const [
                                Color(0xFF5B21B6),
                                Color(0xFF2E1065),
                              ]
                            : [
                                gradientColors[0].withValues(alpha: 0.45),
                                gradientColors[2].withValues(alpha: 0.9),
                              ],
                      ),
                    ),
                    child: Icon(
                      icon,
                      size: selected ? 24 : 20,
                      color: selected
                          ? const Color(0xFFFFE082)
                          : Colors.white.withValues(alpha: 0.95),
                    ),
                  ),
                ),

                // Unread Badge
                if (badgeCount > 0)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5.5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF4D6D), Color(0xFFE11D48)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFE11D48).withValues(alpha: 0.5),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Text(
                        '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected
                  ? const Color(0xFFFFD54F)
                  : Colors.white.withValues(alpha: 0.82),
              fontSize: 11,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtle Royal Silk Wave painted along the bottom of the velvet footer.
class _RoyalSilkWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final wavePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFF59E0B).withValues(alpha: 0.06),
          const Color(0xFFA855F7).withValues(alpha: 0.22),
          const Color(0xFFF59E0B).withValues(alpha: 0.08),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.28,
        size.width * 0.55,
        size.height * 0.58,
      )
      ..quadraticBezierTo(
        size.width * 0.80,
        size.height * 0.85,
        size.width,
        size.height * 0.45,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, wavePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
