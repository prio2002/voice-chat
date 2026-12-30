import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../social/data/social_rankings_store.dart';
import '../../../social/presentation/cp_friend_star_screen.dart';
import '../../../social/presentation/family_honor_screen.dart';
import '../../../social/presentation/ranking_screen.dart';

/// Illustrated 6-banner auto-scrolling carousel + 3 vibrant photo-rich
/// showcase cards (`Ranking`, `Family Honor`, `Couple Stars`) matching the
/// exact reference design.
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

  void _handleBannerTap(int index) {
    if (index == 2) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const CpFriendStarScreen()),
      );
    } else if (index == 3) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const FamilyHonorScreen()),
      );
    } else {
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const RankingScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bannersAsync = ref.watch(homePromoBannersProvider);
    final banners = bannersAsync.value ?? defaultFunStarBanners;

    return Column(
      children: [
        // 1. Dark Emerald Aurora Top Band with Gold-Bordered 6-Banner Carousel
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF031520), Color(0xFF04242C), Color(0xFF04222B)],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
          child: SizedBox(
            height: 132,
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
                      onTap: () => _handleBannerTap(index),
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: item.gradientColors,
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFFFFE57F),
                            width: 1.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF5B82E)
                                  .withValues(alpha: 0.45),
                              blurRadius: 14,
                              spreadRadius: 0.5,
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16.2),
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
                                )
                              else if (item.assetImage != null &&
                                  item.assetImage!.isNotEmpty)
                                Image.asset(
                                  item.assetImage!,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.centerRight,
                                  errorBuilder: (_, _, _) =>
                                      const SizedBox.shrink(),
                                ),

                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      const Color(0xFF041C24)
                                          .withValues(alpha: 0.88),
                                      const Color(0xFF041C24)
                                          .withValues(alpha: 0.45),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.54, 0.86],
                                  ),
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  10,
                                  118,
                                  20,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _Gold3dBannerHeadline(text: item.title),
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF041720)
                                            .withValues(alpha: 0.72),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                        border: Border.all(
                                          color: const Color(0xFFFFE57F)
                                              .withValues(alpha: 0.65),
                                          width: 0.9,
                                        ),
                                      ),
                                      child: Text(
                                        item.scheduleText ?? item.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Color(0xFFFFF8DC),
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.3,
                                        ),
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

                // Golden Active Dot Indicators
                Positioned(
                  bottom: 10,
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
                              ? const Color(0xFFFFDE4A)
                              : Colors.white.withValues(alpha: 0.50),
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFFF5B82E)
                                        .withValues(alpha: 0.6),
                                    blurRadius: 6,
                                  ),
                                ]
                              : null,
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),

        // 2. Three Double-Bordered Glossy Cards on Crisp Light Surface
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: _PhotoShowcaseCard(
                  title: 'Ranking',
                  icon: Icons.emoji_events_rounded,
                  iconColor: const Color(0xFFFFD84D),
                  borderColor: const Color(0xFF60A5FA),
                  colors: const [Color(0xFF1D7BFF), Color(0xFF0A43DE)],
                  visual: const _RankingAvatarsVisual(),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const RankingScreen(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PhotoShowcaseCard(
                  title: 'Family Honor',
                  icon: Icons.groups_rounded,
                  iconColor: const Color(0xFFFFD84D),
                  borderColor: const Color(0xFFC084FC),
                  colors: const [Color(0xFF8B2CF5), Color(0xFF4C1D95)],
                  visual: const _FamilyAvatarsVisual(),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const FamilyHonorScreen(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PhotoShowcaseCard(
                  title: 'Couple Stars',
                  icon: Icons.favorite_rounded,
                  iconColor: const Color(0xFFFFB3D9),
                  borderColor: const Color(0xFFF472B6),
                  colors: const [Color(0xFFFF2E88), Color(0xFFD61364)],
                  visual: const _CoupleAvatarsVisual(),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CpFriendStarScreen(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Gold3dBannerHeadline extends StatelessWidget {
  const _Gold3dBannerHeadline({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Dark brown 3D drop shadow / outline
        Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 19,
            height: 1.08,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: 0.4,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.2
              ..color = const Color(0xFF451A03),
          ),
        ),
        // Gleaming metallic gold gradient text
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFBEB), Color(0xFFFDE047), Color(0xFFF59E0B)],
          ).createShader(bounds),
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 19,
              height: 1.08,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: 0.4,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _PhotoShowcaseCard extends StatelessWidget {
  const _PhotoShowcaseCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.borderColor,
    required this.colors,
    required this.visual,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final Color borderColor;
  final List<Color> colors;
  final Widget visual;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 106,
        padding: const EdgeInsets.all(2.2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: borderColor.withValues(alpha: 0.78),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors,
            ),
            borderRadius: BorderRadius.circular(15),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Stack(
              children: [
                Positioned(
                  top: -12,
                  left: 12,
                  right: 12,
                  height: 44,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.24),
                          Colors.transparent,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),

                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 8, left: 4, right: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, color: iconColor, size: 15),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.1,
                                shadows: [
                                  Shadow(color: Colors.black26, blurRadius: 4),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: visual),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Card 1: Ranking — Real profile photos with TOP2 (blue), TOP1 (gold), TOP3 (purple) ribbons.
class _RankingAvatarsVisual extends StatelessWidget {
  const _RankingAvatarsVisual();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: const [
            _MiniRibbonAvatar(
              assetPath: 'assets/images/moments/moment_tanvir.jpg',
              ribbonText: 'TOP2',
              ribbonColor: Color(0xFF0EA5E9),
              ringColor: Color(0xFFBAE6FD),
              radius: 13.5,
            ),
            _MiniRibbonAvatar(
              assetPath: 'assets/images/moments/moment_rafi.jpg',
              ribbonText: 'TOP1',
              ribbonColor: Color(0xFFF59E0B),
              ringColor: Color(0xFFFDE047),
              radius: 16,
            ),
            _MiniRibbonAvatar(
              assetPath: 'assets/images/moments/moment_nadia.jpg',
              ribbonText: 'TOP3',
              ribbonColor: Color(0xFFA855F7),
              ringColor: Color(0xFFF5D0FE),
              radius: 13.5,
            ),
          ],
        ),
      ),
    );
  }
}

/// Card 2: Family Honor — 3 family avatars with centered golden TOP1 pill matching reference.
class _FamilyAvatarsVisual extends StatelessWidget {
  const _FamilyAvatarsVisual();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 3, right: 3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                _SimpleMiniPhoto(
                  assetPath: 'assets/images/moments/moment_nadia.jpg',
                  ringColor: Colors.white,
                  radius: 14,
                ),
                _SimpleMiniPhoto(
                  assetPath: 'assets/images/moments/moment_sadia.jpg',
                  ringColor: Color(0xFFFDE047),
                  radius: 15.5,
                ),
                _SimpleMiniPhoto(
                  assetPath: 'assets/images/moments/moment_mehedi.jpg',
                  ringColor: Colors.white,
                  radius: 14,
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFE559), Color(0xFFF5B718)],
                ),
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: const Text(
                'TOP1',
                style: TextStyle(
                  color: Color(0xFF1F1406),
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card 3: Couple Stars — Two golden-ringed couple profile photos joined by a glowing heart crest.
class _CoupleAvatarsVisual extends StatelessWidget {
  const _CoupleAvatarsVisual();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SimpleMiniPhoto(
                  assetPath: 'assets/images/moments/moment_rafi.jpg',
                  ringColor: Color(0xFFFDE047),
                  radius: 19,
                  ringWidth: 2.3,
                ),
                SizedBox(width: 6),
                _SimpleMiniPhoto(
                  assetPath: 'assets/images/moments/moment_nadia.jpg',
                  ringColor: Color(0xFFFDE047),
                  radius: 19,
                  ringWidth: 2.3,
                ),
              ],
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFFDE047), Color(0xFFEC4899)],
                ),
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFEC4899).withValues(alpha: 0.55),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: Colors.white,
                size: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniRibbonAvatar extends StatelessWidget {
  const _MiniRibbonAvatar({
    required this.assetPath,
    required this.ribbonText,
    required this.ribbonColor,
    required this.ringColor,
    required this.radius,
  });

  final String assetPath;
  final String ribbonText;
  final Color ribbonColor;
  final Color ringColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        _SimpleMiniPhoto(
          assetPath: assetPath,
          ringColor: ringColor,
          radius: radius,
          ringWidth: 1.8,
        ),
        Positioned(
          bottom: -4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: ribbonColor,
              borderRadius: BorderRadius.circular(4),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 3),
              ],
            ),
            child: Text(
              ribbonText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 7.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SimpleMiniPhoto extends StatelessWidget {
  const _SimpleMiniPhoto({
    required this.assetPath,
    required this.ringColor,
    required this.radius,
    this.ringWidth = 1.6,
  });

  final String assetPath;
  final Color ringColor;
  final double radius;
  final double ringWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(ringWidth),
      decoration: BoxDecoration(shape: BoxShape.circle, color: ringColor),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFF3B1A7A),
        backgroundImage: AssetImage(assetPath),
      ),
    );
  }
}
