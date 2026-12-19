import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// 5-tab responsive navigation shell matching the royal crimson Bengali footer:
/// বাড়ি (Home), খেলা (Games), মুহূর্ত (Moments), বার্তা (Messages), আমাকে (Profile).
class MainShell extends StatelessWidget {
  const MainShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    (
      label: 'বাড়ি',
      icon: Icons.emoji_events_outlined,
      activeIcon: Icons.emoji_events_rounded,
      badge: 0,
      hasDot: false,
    ),
    (
      label: 'খেলা',
      icon: Icons.sports_esports_outlined,
      activeIcon: Icons.sports_esports_rounded,
      badge: 0,
      hasDot: false,
    ),
    (
      label: 'মুহূর্ত',
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
      badge: 0,
      hasDot: false,
    ),
    (
      label: 'বার্তা',
      icon: Icons.mark_email_unread_outlined,
      activeIcon: Icons.mark_email_unread_rounded,
      badge: 2,
      hasDot: false,
    ),
    (
      label: 'আমাকে',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      badge: 0,
      hasDot: true,
    ),
  ];

  void _onSelect(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              backgroundColor: const Color(0xFF7B0C18),
              indicatorColor: const Color(0xFFFFC107).withValues(alpha: 0.25),
              selectedIconTheme: const IconThemeData(color: Color(0xFFFFD54F)),
              unselectedIconTheme: IconThemeData(
                color: Colors.white.withValues(alpha: 0.8),
              ),
              selectedLabelTextStyle: const TextStyle(
                color: Color(0xFFFFD54F),
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelTextStyle: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
              ),
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onSelect,
              labelType: NavigationRailLabelType.all,
              destinations: _destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.activeIcon),
                      label: Text(d.label),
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

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFA31626),
              Color(0xFF720916),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 12,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 66,
            child: Row(
              children: List.generate(_destinations.length, (index) {
                final item = _destinations[index];
                final active = navigationShell.currentIndex == index;
                return Expanded(
                  child: InkWell(
                    onTap: () => _onSelect(index),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: active
                                  ? BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFFFD54F),
                                          Color(0xFFFF9800),
                                        ],
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFFFC107)
                                              .withValues(alpha: 0.45),
                                          blurRadius: 10,
                                        ),
                                      ],
                                    )
                                  : null,
                              child: Icon(
                                active ? item.activeIcon : item.icon,
                                size: active ? 22 : 23,
                                color: active
                                    ? const Color(0xFF5D0A14)
                                    : const Color(0xFFFFE082),
                              ),
                            ),
                            if (item.badge > 0)
                              Positioned(
                                right: -4,
                                top: -2,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF3B30),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    '${item.badge}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              )
                            else if (item.hasDot)
                              Positioned(
                                right: -1,
                                top: 0,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFF3B30),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                active ? FontWeight.w800 : FontWeight.w500,
                            color: active
                                ? const Color(0xFFFFD54F)
                                : Colors.white.withValues(alpha: 0.92),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
