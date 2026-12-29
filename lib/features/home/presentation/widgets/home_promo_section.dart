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
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const RankingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bannersAsync = ref.watch(homePromoBannersProvider);
    final banners = bannersAsync.value ?? defaultFunStarBanners;

    return Column(
      children: [
        // 1. Full-Art 6-Banner Auto-Scrolling Promotional Carousel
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
                    onTap: () => _handleBannerTap(index),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: item.gradientColors,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.16),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Full-bleed illustrated banner artwork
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

                            // Subtle left-side scrim so 3D gold headline text pops cleanly
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    item.gradientColors.first
                                        .withValues(alpha: 0.88),
                                    item.gradientColors.first
                                        .withValues(alpha: 0.45),
                                    Colors.transparent,
                                  ],
                                  stops: const [0.0, 0.52, 0.85],
                                ),
                              ),
                            ),

                            // Bold 3D Gold Headline & Schedule Strip (left-aligned like reference)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 120, 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _Gold3dBannerHeadline(text: item.title),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.32),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: const Color(0xFFFDE68A)
                                            .withValues(alpha: 0.38),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      item.scheduleText ?? item.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFFFFF3C4),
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

              // Crisp White Carousel Dot Indicators
              Positioned(
                bottom: 8,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(banners.length, (i) {
                    final active = i == _currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: active ? 16 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: active
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.55),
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

        // 2. Three Photo-Rich Interactive Cards: Ranking | Family Honor | Couple Stars
        Row(
          children: [
            Expanded(
              child: _PhotoShowcaseCard(
                title: 'Ranking',
                colors: const [Color(0xFF28E5B8), Color(0xFF14C2D8)],
                visual: const _RankingAvatarsVisual(),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RankingScreen(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _PhotoShowcaseCard(
                title: 'Family Honor',
                colors: const [Color(0xFFFFDA66), Color(0xFFFFB533)],
                visual: const _FamilyAvatarsVisual(),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const FamilyHonorScreen(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _PhotoShowcaseCard(
                title: 'Couple Stars',
                colors: const [Color(0xFFF65FE7), Color(0xFFEC4899)],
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
            colors: [
              Color(0xFFFFFBEB),
              Color(0xFFFDE047),
              Color(0xFFF59E0B),
            ],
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
        height: 108,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Subtle light-beam sheen matching the reference cards
              Positioned(
                top: -12,
                left: 14,
                right: 14,
                height: 46,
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

              // Title + Photo Visual
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7, left: 4, right: 4),
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                        shadows: [
                          Shadow(color: Colors.black26, blurRadius: 4),
                        ],
                      ),
                    ),
                  ),
                  Expanded(child: visual),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card 1: Ranking — Real profile photos with TOP2 (blue), TOP1 (gold), TOP3 (pink) ribbons + peeking lower row.
class _RankingAvatarsVisual extends StatelessWidget {
  const _RankingAvatarsVisual();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      alignment: Alignment.topCenter,
      children: [
        // Main TOP 2 - TOP 1 - TOP 3 Row
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 3, right: 3),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: const [
              _MiniRibbonAvatar(
                assetPath: 'assets/images/moments/moment_tanvir.jpg',
                ribbonText: 'TOP2',
                ribbonColor: Color(0xFF38BDF8),
                ringColor: Color(0xFFBAE6FD),
                radius: 13,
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
                ribbonColor: Color(0xFFC084FC),
                ringColor: Color(0xFFF5D0FE),
                radius: 13,
              ),
            ],
          ),
        ),

        // Subtle second podium row peeking along the bottom edge (just like reference)
        Positioned(
          bottom: -14,
          left: 6,
          right: 6,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: const [
              _SimpleMiniPhoto(
                assetPath: 'assets/images/moments/moment_mehedi.jpg',
                ringColor: Color(0xFF7DD3FC),
                radius: 12,
              ),
              _SimpleMiniPhoto(
                assetPath: 'assets/images/moments/moment_sadia.jpg',
                ringColor: Color(0xFFFDE047),
                radius: 14,
              ),
              _SimpleMiniPhoto(
                assetPath: 'assets/images/moments/moment_tanvir.jpg',
                ringColor: Color(0xFFE9D5FF),
                radius: 12,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Card 2: Family Honor — Left emblem badge with TOP1 ribbon + right member profile circles + peeking row.
class _FamilyAvatarsVisual extends StatelessWidget {
  const _FamilyAvatarsVisual();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 5, 6, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Family crest box with TOP1 blue ribbon
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    width: 34,
                    height: 30,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFF38BDF8),
                        width: 1.5,
                      ),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/rooms/adda.jpg'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0EA5E9), Color(0xFF2563EB)],
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'TOP1',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 7.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 6),
              // Member profile circles
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: const [
                    _SimpleMiniPhoto(
                      assetPath: 'assets/images/moments/moment_nadia.jpg',
                      ringColor: Colors.white,
                      radius: 11.5,
                    ),
                    _SimpleMiniPhoto(
                      assetPath: 'assets/images/moments/moment_mehedi.jpg',
                      ringColor: Colors.white,
                      radius: 11.5,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Second family row peeking along the bottom edge
        Positioned(
          bottom: -10,
          left: 6,
          right: 6,
          child: Row(
            children: [
              Container(
                width: 32,
                height: 24,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFF97316), width: 1.2),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/rooms/party.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              const Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _SimpleMiniPhoto(
                      assetPath: 'assets/images/moments/moment_sadia.jpg',
                      ringColor: Colors.white,
                      radius: 10,
                    ),
                    _SimpleMiniPhoto(
                      assetPath: 'assets/images/moments/moment_rafi.jpg',
                      ringColor: Colors.white,
                      radius: 10,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Card 3: Couple Stars — Two golden-ringed couple profile photos joined by a glowing heart crest.
class _CoupleAvatarsVisual extends StatelessWidget {
  const _CoupleAvatarsVisual();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      alignment: Alignment.topCenter,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: SizedBox(
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _SimpleMiniPhoto(
                      assetPath: 'assets/images/moments/moment_rafi.jpg',
                      ringColor: Color(0xFFFDE047),
                      radius: 18,
                      ringWidth: 2.3,
                    ),
                    SizedBox(width: 6),
                    _SimpleMiniPhoto(
                      assetPath: 'assets/images/moments/moment_nadia.jpg',
                      ringColor: Color(0xFFFDE047),
                      radius: 18,
                      ringWidth: 2.3,
                    ),
                  ],
                ),
                // Center glowing heart crest bridging the couple
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFDE047), Color(0xFFEC4899)],
                    ),
                    border: Border.all(color: Colors.white, width: 1.4),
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
                    size: 12,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Second couple peeking along the bottom edge
        const Positioned(
          bottom: -14,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SimpleMiniPhoto(
                assetPath: 'assets/images/moments/moment_tanvir.jpg',
                ringColor: Color(0xFFFDE047),
                radius: 13,
              ),
              SizedBox(width: 8),
              _SimpleMiniPhoto(
                assetPath: 'assets/images/moments/moment_sadia.jpg',
                ringColor: Color(0xFFFDE047),
                radius: 13,
              ),
            ],
          ),
        ),
      ],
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
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ringColor,
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFF3B1A7A),
        backgroundImage: AssetImage(assetPath),
      ),
    );
  }
}
