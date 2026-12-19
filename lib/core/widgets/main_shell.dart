import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_languages.dart';
import '../theme/app_colors.dart';

/// Custom Neon-Rim Glowing Glass Pill 5-Tab Footer matching the user's design:
/// Glowing Magenta→Blue→Cyan outer border, deep midnight interior, subtle vertical dividers,
/// glowing Magenta→Cyan active pill capsule with white bottom indicator bar.
class MainShell extends ConsumerWidget {
  const MainShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    (
      key: 'home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      badge: 0,
      hasDot: false,
    ),
    (
      key: 'games',
      icon: Icons.headphones_outlined,
      activeIcon: Icons.headphones_rounded,
      badge: 0,
      hasDot: false,
    ),
    (
      key: 'moments',
      icon: Icons.auto_awesome_outlined,
      activeIcon: Icons.auto_awesome_rounded,
      badge: 0,
      hasDot: false,
    ),
    (
      key: 'messages',
      icon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_rounded,
      badge: 2,
      hasDot: false,
    ),
    (
      key: 'me',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      badge: 0,
      hasDot: false,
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
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              backgroundColor: const Color(0xFF0E092B),
              indicatorColor: AppColors.primary.withValues(alpha: 0.32),
              selectedIconTheme: const IconThemeData(color: Color(0xFF00F0FF)),
              unselectedIconTheme: IconThemeData(
                color: Colors.white.withValues(alpha: 0.7),
              ),
              selectedLabelTextStyle: const TextStyle(
                color: Color(0xFF00F0FF),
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

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          // Outer Neon Gradient Rim
          child: Container(
            height: 70,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFFFF2DF7),
                  Color(0xFF7C4DFF),
                  Color(0xFF00F0FF),
                  Color(0xFFFF2DF7),
                ],
              ),
              borderRadius: BorderRadius.circular(36),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7C4DFF).withValues(alpha: 0.45),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: const Color(0xFF00F0FF).withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            // Inner Deep Midnight Cosmic Capsule
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF130C3A),
                    Color(0xFF090621),
                  ],
                ),
                borderRadius: BorderRadius.circular(34),
              ),
              child: Row(
                children: List.generate(_destinations.length, (index) {
                  final item = _destinations[index];
                  final active = navigationShell.currentIndex == index;
                  final showLeftDivider =
                      index > 0 && !active && navigationShell.currentIndex != index - 1;

                  return Expanded(
                    child: Row(
                      children: [
                        if (showLeftDivider)
                          Container(
                            width: 1,
                            height: 24,
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        Expanded(
                          child: InkWell(
                            onTap: () => _onSelect(index),
                            borderRadius: BorderRadius.circular(26),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    curve: Curves.easeOutCubic,
                                    width: double.infinity,
                                    margin: const EdgeInsets.fromLTRB(2, 4, 2, 2),
                                    decoration: active
                                        ? BoxDecoration(
                                            gradient: const LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Color(0xFFE026FF),
                                                Color(0xFF3B82F6),
                                                Color(0xFF00D4FF),
                                              ],
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(24),
                                            border: Border.all(
                                              color: Colors.white
                                                  .withValues(alpha: 0.45),
                                              width: 1,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFF00D4FF)
                                                    .withValues(alpha: 0.4),
                                                blurRadius: 12,
                                              ),
                                            ],
                                          )
                                        : null,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            Icon(
                                              active
                                                  ? item.activeIcon
                                                  : item.icon,
                                              size: active ? 23 : 22,
                                              color: active
                                                  ? Colors.white
                                                  : const Color(0xFFD0CCEE),
                                            ),
                                            if (item.badge > 0)
                                              Positioned(
                                                right: -8,
                                                top: -4,
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 5,
                                                    vertical: 1,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFFFF2442),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      999,
                                                    ),
                                                    border: Border.all(
                                                      color: const Color(
                                                        0xFF090621,
                                                      ),
                                                      width: 1.2,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    '${item.badge}',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 9.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          strings.t(item.key),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: active
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            color: active
                                                ? Colors.white
                                                : const Color(0xFFD0CCEE),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                // Glowing white pill indicator under active tab
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  width: active ? 18 : 0,
                                  height: 3,
                                  margin: const EdgeInsets.only(bottom: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(99),
                                    boxShadow: active
                                        ? const [
                                            BoxShadow(
                                              color: Color(0xFF00F0FF),
                                              blurRadius: 6,
                                            ),
                                          ]
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
