import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../social/data/social_rankings_store.dart';
import '../../../social/presentation/cp_friend_star_screen.dart';
import '../../../social/presentation/family_honor_screen.dart';
import '../../../social/presentation/ranking_screen.dart';

/// Admin-controlled promotional banner carousel + 3 interactive feature cards
/// (`Ranking`, `Family`, `CP / Friend`) displayed at the top of HomeScreen.
class HomePromoSection extends ConsumerStatefulWidget {
  const HomePromoSection({super.key});

  @override
  ConsumerState<HomePromoSection> createState() => _HomePromoSectionState();
}

class _HomePromoSectionState extends ConsumerState<HomePromoSection> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _autoSlideTimer;

  @override
  void initState() {
    super.initState();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final banners =
          ref.read(homePromoBannersProvider).value ?? defaultFunStarBanners;
      if (banners.length <= 1) return;
      final next = (_currentPage + 1) % banners.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bannersAsync = ref.watch(homePromoBannersProvider);
    final banners = bannersAsync.value ?? defaultFunStarBanners;

    return Column(
      children: [
        // 1. Admin-Controlled Promotional Banner Carousel
        SizedBox(
          height: 126,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: banners.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) {
                  final item = banners[index];
                  return GestureDetector(
                    onTap: () {
                      if (index == 1) {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const FamilyHonorScreen(),
                          ),
                        );
                      } else if (index == 2) {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const CpFriendStarScreen(),
                          ),
                        );
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const RankingScreen(),
                          ),
                        );
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: item.gradientColors,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFFFDE047).withValues(alpha: 0.45),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: item.gradientColors.first
                                .withValues(alpha: 0.28),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(17),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (item.imageUrl != null &&
                                item.imageUrl!.isNotEmpty)
                              Image.network(
                                item.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox.shrink(),
                              ),
                            // Decorative golden aura rings
                            Positioned(
                              right: -24,
                              top: -24,
                              child: Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.12),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFACC15),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            item.tag,
                                            style: const TextStyle(
                                              color: Color(0xFF2B1C06),
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.6,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 17.5,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          item.subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.white
                                                .withValues(alpha: 0.9),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    width: 58,
                                    height: 58,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFFFF59D),
                                          Color(0xFFF59E0B),
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFF59E0B)
                                              .withValues(alpha: 0.5),
                                          blurRadius: 14,
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      item.icon,
                                      color: const Color(0xFF3B1A08),
                                      size: 30,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              // Slide Dot Indicators
              Positioned(
                bottom: 8,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(banners.length, (i) {
                    final active = i == _currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: active ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: active
                            ? const Color(0xFFFDE047)
                            : Colors.white.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // 2. Three Original 3D Interactive Cards: Ranking | Family | CP / Friend
        Row(
          children: [
            Expanded(
              child: _FeatureShowcaseCard(
                title: 'Ranking',
                colors: const [Color(0xFF14D9A2), Color(0xFF06B6D4)],
                visual: const _RankingPodiumVisual(),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RankingScreen(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _FeatureShowcaseCard(
                title: 'Family Honor',
                colors: const [Color(0xFFFFC145), Color(0xFFF59E0B)],
                visual: const _FamilyCrestVisual(),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const FamilyHonorScreen(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _FeatureShowcaseCard(
                title: 'Couple Stars',
                colors: const [Color(0xFFFF52B8), Color(0xFFD946EF)],
                visual: const _CpRingsVisual(),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CpFriendStarScreen(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FeatureShowcaseCard extends StatelessWidget {
  const _FeatureShowcaseCard({
    required this.title,
    required this.colors,
    required this.visual,
    required this.onTap,
  });

  final String title;
  final List<Color> colors;
  final Widget visual;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 98,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.45),
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: 0.34),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 9, 6, 8),
          child: Column(
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  shadows: [
                    Shadow(color: Colors.black26, blurRadius: 4),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Expanded(child: Center(child: visual)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RankingPodiumVisual extends StatelessWidget {
  const _RankingPodiumVisual();

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: const [
          _MiniCrestPill(label: '2', color: Color(0xFF38BDF8), size: 24),
          SizedBox(width: 3),
          _MiniCrestPill(label: '1', color: Color(0xFFFDE047), size: 34),
          SizedBox(width: 3),
          _MiniCrestPill(label: '3', color: Color(0xFFC084FC), size: 24),
        ],
      ),
    );
  }
}

class _MiniCrestPill extends StatelessWidget {
  const _MiniCrestPill({
    required this.label,
    required this.color,
    required this.size,
  });

  final String label;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF151238),
        border: Border.all(color: color, width: 2.2),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 6),
        ],
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: size * 0.42,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _FamilyCrestVisual extends StatelessWidget {
  const _FamilyCrestVisual();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFF1D2452),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF38BDF8), width: 2),
          ),
          child: const Icon(
            Icons.shield_rounded,
            color: Color(0xFFFDE047),
            size: 22,
          ),
        ),
        const SizedBox(width: 6),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: List.generate(
                3,
                (_) => Container(
                  margin: const EdgeInsets.all(1.5),
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ),
            Row(
              children: List.generate(
                2,
                (_) => Container(
                  margin: const EdgeInsets.all(1.5),
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CpRingsVisual extends StatelessWidget {
  const _CpRingsVisual();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 4,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF3B1053),
                border: Border.all(color: const Color(0xFFFDE047), width: 2.2),
              ),
              child: const Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          Positioned(
            right: 4,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF3B1053),
                border: Border.all(color: const Color(0xFFFDE047), width: 2.2),
              ),
              child: const Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFFFFF59D), Color(0xFFF59E0B)],
              ),
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: Color(0xFFDB2777),
              size: 14,
            ),
          ),
        ],
      ),
    );
  }
}
