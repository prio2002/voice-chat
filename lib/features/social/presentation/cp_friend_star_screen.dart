import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/data/test_users_registry.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/presentation/profile_customization_provider.dart';
import '../data/social_rankings_store.dart';

/// Alias for the redesigned Couple Stars screen while preserving existing imports.
typedef CoupleStarsScreen = CpFriendStarScreen;

/// Fun Star Royal Palace "Couple Stars" Ranking Screen matching the exact reference UI:
/// - Full-bleed romantic purple velvet palace ballroom backdrop
/// - Top bar: Back `<`, glowing lavender "Couple Stars" title, circular `?` Rules button
/// - "This week" / "Last week" ornate gold-jeweled segmented toggle with top heart gem
/// - TOP 1 Pink-Gold Winged Royal Crown dual-avatar hero crest
/// - TOP 2 Icy Sapphire-Silver & TOP 3 Rose-Gold Bronze side-by-side winged dual-avatar crests
/// - Rank 4+ ornate rose-gold bordered container with winged pink crystal heart + neon
///   lightning arcs connecting each couple
class CpFriendStarScreen extends ConsumerStatefulWidget {
  const CpFriendStarScreen({super.key});

  @override
  ConsumerState<CpFriendStarScreen> createState() => _CpFriendStarScreenState();
}

class _CpFriendStarScreenState extends ConsumerState<CpFriendStarScreen>
    with SingleTickerProviderStateMixin {
  int _selectedPeriod = 0; // 0: This week, 1: Last week
  late final AnimationController _glowCtrl;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  String _formatScore(int score) {
    if (score >= 1000000) {
      return '${(score / 1000000).toStringAsFixed(2)}M';
    }
    if (score >= 10000) {
      return '${(score / 1000).toStringAsFixed(2)}K';
    }
    return score.toString();
  }

  String _initialsOf(String name) {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return '★';
    final parts = cleaned.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return cleaned.substring(0, math.min(2, cleaned.length)).toUpperCase();
  }

  void _showRulesDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF240836),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFE5989B), width: 1.4),
        ),
        title: const Row(
          children: [
            Icon(Icons.favorite_rounded, color: Color(0xFFF472B6), size: 22),
            SizedBox(width: 8),
            Text(
              'Couple Stars Rules',
              style: TextStyle(
                color: Color(0xFFFDE68A),
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        content: const Text(
          '1. Pair up with a partner in Fun Star to enter the Weekly Couple Stars Ranking.\n\n'
          '2. Every CP gift exchanged between partners increases your Couple Stars Heart Points.\n\n'
          '3. TOP 1, TOP 2, and TOP 3 couples win exclusive Winged Couple Crowns, Couple Frames, and Bonus Diamonds every week.\n\n'
          '4. Rankings reset every Monday at 00:00 and move to Last week history.',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 13,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _openInviteSheet();
            },
            child: const Text(
              'Invite Couple',
              style: TextStyle(
                color: Color(0xFFF472B6),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'OK',
              style: TextStyle(
                color: Color(0xFFFDE68A),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openInviteSheet() {
    final currentUser = ref.read(authControllerProvider).user;
    final candidates = TestUsersRegistry.accounts
        .where((a) => a.user.id != currentUser?.id)
        .toList();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF230835),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        side: BorderSide(color: Color(0xFFE5989B), width: 1.2),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const Text(
                  'Invite Couple Stars Partner',
                  style: TextStyle(
                    color: Color(0xFFFDE68A),
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                ...candidates.map(
                  (acc) => ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFEC4899),
                      child: Text(
                        acc.user.initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    title: Text(
                      acc.user.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    subtitle: Text(
                      'ID: ${acc.numericId}',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                    trailing: FilledButton(
                      onPressed: () async {
                        final myName = currentUser?.displayName ?? 'You';
                        await ref
                            .read(socialRankingsProvider.notifier)
                            .addCpPair(
                              userA: myName,
                              userB: acc.user.displayName,
                            );
                        ref
                            .read(profileCustomizationProvider.notifier)
                            .setCpPartner(acc.user.displayName);
                        if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '💖 ${acc.user.displayName}-এর সাথে Couple Stars যুক্ত হয়েছে!',
                            ),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFEC4899),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Invite'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final allPairs = ref.watch(socialRankingsProvider).cpPairs;
    // Last week shows historical couples (currently only real pairs exist; keep
    // separate view cleanly without fabricating fake demo couples).
    final List<CpPairItem> pairs =
        _selectedPeriod == 0 ? allPairs : allPairs.reversed.toList();

    final CpPairItem? top1 = pairs.isNotEmpty ? pairs[0] : null;
    final CpPairItem? top2 = pairs.length > 1 ? pairs[1] : null;
    final CpPairItem? top3 = pairs.length > 2 ? pairs[2] : null;
    final List<CpPairItem> rest =
        pairs.length > 3 ? pairs.sublist(3) : const <CpPairItem>[];

    return Scaffold(
      backgroundColor: const Color(0xFF14041F),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Full-bleed Romantic Purple Palace Backdrop
          Image.asset(
            'assets/images/ui/couple_stars_bg.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (_, _, _) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF2E0A44),
                    Color(0xFF1D062C),
                    Color(0xFF12031D),
                  ],
                ),
              ),
            ),
          ),

          // 2. Soft Twilight Vignette for crisp readability
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF1A0429).withValues(alpha: 0.72),
                  const Color(0xFF240736).withValues(alpha: 0.28),
                  const Color(0xFF160423).withValues(alpha: 0.76),
                  const Color(0xFF11021B).withValues(alpha: 0.94),
                ],
                stops: const [0.0, 0.28, 0.65, 1.0],
              ),
            ),
          ),

          // 3. Foreground Content
          SafeArea(
            child: Column(
              children: [
                // Top Bar: Back `<` | Couple Stars | `?`
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFFD8B4FE),
                          size: 20,
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Couple Stars',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFE9B8FF),
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                            shadows: [
                              Shadow(
                                color: Color(0xFFD946EF),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _showRulesDialog,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.55),
                              width: 1.4,
                            ),
                            color: Colors.black.withValues(alpha: 0.2),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            '?',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Period Toggle: This week | Last week
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 4),
                  child: _CouplePeriodToggle(
                    selectedIndex: _selectedPeriod,
                    onChanged: (i) => setState(() => _selectedPeriod = i),
                  ),
                ),

                // Scrollable Podium + Ornate Rank 4+ Frame
                Expanded(
                  child: AnimatedBuilder(
                    animation: _glowCtrl,
                    builder: (context, _) {
                      final pulse = _glowCtrl.value;
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                        child: Column(
                          children: [
                            // TOP 1 Hero Winged Couple Crest
                            GestureDetector(
                              onTap: top1 == null ? _openInviteSheet : null,
                              child: _Top1WingedCoupleCrest(
                                pair: top1,
                                pulse: pulse,
                                formatScore: _formatScore,
                                initialsOf: _initialsOf,
                              ),
                            ),

                            const SizedBox(height: 6),

                            // TOP 2 & TOP 3 Side-by-Side Winged Couple Crests
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap:
                                        top2 == null ? _openInviteSheet : null,
                                    child: _SideWingedCoupleCrest(
                                      rank: 2,
                                      pair: top2,
                                      pulse: pulse,
                                      formatScore: _formatScore,
                                      initialsOf: _initialsOf,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: GestureDetector(
                                    onTap:
                                        top3 == null ? _openInviteSheet : null,
                                    child: _SideWingedCoupleCrest(
                                      rank: 3,
                                      pair: top3,
                                      pulse: pulse,
                                      formatScore: _formatScore,
                                      initialsOf: _initialsOf,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Rank 4+ Ornate Rose-Gold Framed List Container
                            _OrnateCoupleListFrame(
                              pairs: rest,
                              totalPairsCount: pairs.length,
                              formatScore: _formatScore,
                              initialsOf: _initialsOf,
                              onInviteTap: _openInviteSheet,
                            ),

                            const SizedBox(height: 16),

                            // Subtle Royal Invite Couple CTA
                            GestureDetector(
                              onTap: _openInviteSheet,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFD946EF),
                                      Color(0xFF9333EA),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: const Color(0xFFFDE68A),
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFEC4899)
                                          .withValues(alpha: 0.42),
                                      blurRadius: 14,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.favorite_rounded,
                                      color: Color(0xFFFDE68A),
                                      size: 16,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Invite Couple Stars Partner',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Ornate `This week` / `Last week` segmented pill with gold filigree border
/// and tiny pink crystal heart gem on top of the active tab.
class _CouplePeriodToggle extends StatelessWidget {
  const _CouplePeriodToggle({
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 244,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFF421C58).withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFD8B4FE).withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        children: [
          _buildSegment(0, 'This week'),
          _buildSegment(1, 'Last week'),
        ],
      ),
    );
  }

  Widget _buildSegment(int index, String label) {
    final active = selectedIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(index),
        behavior: HitTestBehavior.opaque,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 38,
              alignment: Alignment.center,
              decoration: active
                  ? BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFA21CAF),
                          Color(0xFF6B21A8),
                          Color(0xFF4A044E),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFFCD34D),
                        width: 1.7,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE879F9).withValues(alpha: 0.5),
                          blurRadius: 12,
                        ),
                      ],
                    )
                  : null,
              child: Text(
                label,
                style: TextStyle(
                  color: active
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.82),
                  fontSize: 13.5,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
            if (active)
              Positioned(
                top: -5,
                child: Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [Color(0xFFFBCFE8), Color(0xFFEC4899)],
                    ),
                    border: Border.all(
                      color: const Color(0xFFFDE047),
                      width: 1.2,
                    ),
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    size: 8,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// TOP 1 Grand Pink-Gold Winged Royal Crown Dual-Avatar Crest.
class _Top1WingedCoupleCrest extends StatelessWidget {
  const _Top1WingedCoupleCrest({
    required this.pair,
    required this.pulse,
    required this.formatScore,
    required this.initialsOf,
  });

  final CpPairItem? pair;
  final double pulse;
  final String Function(int) formatScore;
  final String Function(String) initialsOf;

  @override
  Widget build(BuildContext context) {
    final nameLine =
        pair != null ? '${pair!.userA} & ${pair!.userB}' : 'Tap to Invite Top 1 Couple';
    final scoreText = pair != null ? formatScore(pair!.score) : '0';

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 192,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Luminous Pink-White Feathered Wings
              Positioned.fill(
                child: CustomPaint(
                  painter: _CoupleWingsPainter(
                    primaryWingColor: const Color(0xFFF472B6),
                    secondaryWingColor: const Color(0xFFC026D3),
                    highlightColor: const Color(0xFFFDF2F8),
                    goldTrimColor: const Color(0xFFFCD34D),
                    glowIntensity: 0.55 + pulse * 0.35,
                    isHero: true,
                  ),
                ),
              ),

              // Top Royal Jeweled Crown with Pink Crystal Heart
              Positioned(
                top: 2,
                child: _RoyalCoupleCrown(
                  size: 62,
                  crownGold: const Color(0xFFFCD34D),
                  crownDark: const Color(0xFFB45309),
                  gemCenter: const Color(0xFFEC4899),
                  gemHighlight: const Color(0xFFFBCFE8),
                ),
              ),

              // Ornate Dual-Avatar Frame
              Positioned(
                top: 66,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFDE68A),
                        Color(0xFFEC4899),
                        Color(0xFFF59E0B),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(56),
                    border: Border.all(
                      color: const Color(0xFFFFFBEB),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFEC4899)
                            .withValues(alpha: 0.55 + pulse * 0.25),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4A044E),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _CoupleAvatarCircle(
                          radius: 30,
                          initials: pair != null ? initialsOf(pair!.userA) : 'A',
                          ringColors: const [
                            Color(0xFFFDE047),
                            Color(0xFFF472B6),
                          ],
                          bgColor: const Color(0xFF701A75),
                        ),
                        const SizedBox(width: 6),
                        _CoupleAvatarCircle(
                          radius: 30,
                          initials: pair != null ? initialsOf(pair!.userB) : 'B',
                          ringColors: const [
                            Color(0xFFF472B6),
                            Color(0xFFFDE047),
                          ],
                          bgColor: const Color(0xFF831843),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // "Top1" Sparkling Metallic Gold Script Badge
              Positioned(
                top: 47,
                child: _MetallicRankScript(
                  text: 'Top1',
                  fontSize: 23,
                  gradientColors: const [
                    Color(0xFFFFFBEB),
                    Color(0xFFFDE047),
                    Color(0xFFF59E0B),
                  ],
                  strokeColor: const Color(0xFF7C2D12),
                ),
              ),

              // Small bottom-center heart jewel on the dual frame
              Positioned(
                bottom: 34,
                child: _CrystalHeartGem(
                  size: 16,
                  primary: const Color(0xFFF472B6),
                  secondary: const Color(0xFFBE185D),
                ),
              ),
            ],
          ),
        ),

        // Couple Names Bar with Horizontal Pink Glow
        Container(
          width: 240,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                const Color(0xFF9D174D).withValues(alpha: 0.72),
                const Color(0xFFBE185D).withValues(alpha: 0.72),
                Colors.transparent,
              ],
            ),
          ),
          child: Text(
            nameLine,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ),

        const SizedBox(height: 4),

        // Pink Crystal Heart + Score
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _CrystalHeartGem(
              size: 17,
              primary: Color(0xFFF472B6),
              secondary: Color(0xFFC026D3),
            ),
            const SizedBox(width: 5),
            Text(
              scoreText,
              style: const TextStyle(
                color: Color(0xFFFDE68A),
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// TOP 2 (Icy Sapphire-Silver) & TOP 3 (Rose-Gold Bronze) Side Winged Crests.
class _SideWingedCoupleCrest extends StatelessWidget {
  const _SideWingedCoupleCrest({
    required this.rank,
    required this.pair,
    required this.pulse,
    required this.formatScore,
    required this.initialsOf,
  });

  final int rank; // 2 or 3
  final CpPairItem? pair;
  final double pulse;
  final String Function(int) formatScore;
  final String Function(String) initialsOf;

  @override
  Widget build(BuildContext context) {
    final bool isTop2 = rank == 2;
    final primaryWing =
        isTop2 ? const Color(0xFF38BDF8) : const Color(0xFFF59E0B);
    final secondaryWing =
        isTop2 ? const Color(0xFF1D4ED8) : const Color(0xFF9A3412);
    final highlightWing =
        isTop2 ? const Color(0xFFE0F2FE) : const Color(0xFFFFEDD5);
    final crownLight =
        isTop2 ? const Color(0xFFE0F2FE) : const Color(0xFFFED7AA);
    final crownDark =
        isTop2 ? const Color(0xFF2563EB) : const Color(0xFFB45309);
    final gemCenter =
        isTop2 ? const Color(0xFF38BDF8) : const Color(0xFFFB923C);
    final nameGlow =
        isTop2 ? const Color(0xFF1E3A8A) : const Color(0xFF7C2D12);

    final nameLine =
        pair != null ? '${pair!.userA} & ${pair!.userB}' : 'Open Top$rank Slot';
    final scoreText = pair != null ? formatScore(pair!.score) : '0';

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 124,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _CoupleWingsPainter(
                    primaryWingColor: primaryWing,
                    secondaryWingColor: secondaryWing,
                    highlightColor: highlightWing,
                    goldTrimColor: crownLight,
                    glowIntensity: 0.45 + pulse * 0.25,
                    isHero: false,
                  ),
                ),
              ),

              // Crown
              Positioned(
                top: 2,
                child: _RoyalCoupleCrown(
                  size: 42,
                  crownGold: crownLight,
                  crownDark: crownDark,
                  gemCenter: gemCenter,
                  gemHighlight: highlightWing,
                ),
              ),

              // Dual Avatars Frame
              Positioned(
                top: 44,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [crownLight, primaryWing, crownDark],
                    ),
                    borderRadius: BorderRadius.circular(42),
                    border: Border.all(
                      color: highlightWing,
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primaryWing.withValues(alpha: 0.45),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1038),
                      borderRadius: BorderRadius.circular(36),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _CoupleAvatarCircle(
                          radius: 21,
                          initials: pair != null ? initialsOf(pair!.userA) : 'A',
                          ringColors: [crownLight, primaryWing],
                          bgColor: secondaryWing.withValues(alpha: 0.7),
                        ),
                        const SizedBox(width: 4),
                        _CoupleAvatarCircle(
                          radius: 21,
                          initials: pair != null ? initialsOf(pair!.userB) : 'B',
                          ringColors: [primaryWing, crownLight],
                          bgColor: secondaryWing.withValues(alpha: 0.7),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // "Top2" or "Top3" Script Badge
              Positioned(
                top: 30,
                child: _MetallicRankScript(
                  text: 'Top$rank',
                  fontSize: 16.5,
                  gradientColors: [highlightWing, crownLight, primaryWing],
                  strokeColor: secondaryWing,
                ),
              ),
            ],
          ),
        ),

        // Couple Names Bar
        Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3.5),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                nameGlow.withValues(alpha: 0.65),
                nameGlow.withValues(alpha: 0.65),
                Colors.transparent,
              ],
            ),
          ),
          child: Text(
            nameLine,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        const SizedBox(height: 4),

        // Pink Crystal Heart + Score
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _CrystalHeartGem(
              size: 15,
              primary: Color(0xFFF472B6),
              secondary: Color(0xFFC026D3),
            ),
            const SizedBox(width: 4),
            Text(
              scoreText,
              style: const TextStyle(
                color: Color(0xFFFDE68A),
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Ornate Rose-Gold Framed Container for Rank 4+ Couples with central
/// Pink Crystal Heart crest on the top border and neon lightning arcs.
class _OrnateCoupleListFrame extends StatelessWidget {
  const _OrnateCoupleListFrame({
    required this.pairs,
    required this.totalPairsCount,
    required this.formatScore,
    required this.initialsOf,
    required this.onInviteTap,
  });

  final List<CpPairItem> pairs;
  final int totalPairsCount;
  final String Function(int) formatScore;
  final String Function(String) initialsOf;
  final VoidCallback onInviteTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        // Outer Rose-Gold Metallic Frame
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.all(2.4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFF1E6),
                Color(0xFFE5989B),
                Color(0xFFF5CBA7),
                Color(0xFFB76E79),
                Color(0xFFFFF1E6),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFEC4899).withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 22, 12, 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF42104F),
                  Color(0xFF2B0838),
                  Color(0xFF21062C),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFF5CBA7).withValues(alpha: 0.4),
                width: 1,
              ),
            ),
            child: pairs.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      children: [
                        const _WingedHeartConnector(scoreText: '0'),
                        const SizedBox(height: 12),
                        Text(
                          totalPairsCount == 0
                              ? 'এখনো কোনো Couple Stars পেয়ার তৈরি হয়নি।\nপার্টনার ইনভাইট করে র‍্যাঙ্কিংয়ে জায়গা করে নিন!'
                              : 'আরও Couple Stars পেয়ার যুক্ত হলে Rank 4+ এখানে দেখাবে।',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 12.5,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: List.generate(pairs.length, (i) {
                      final rank = i + 4;
                      final item = pairs[i];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i == pairs.length - 1 ? 0 : 14,
                        ),
                        child: _CoupleLightningRow(
                          rank: rank,
                          pair: item,
                          scoreText: formatScore(item.score),
                          initialsOf: initialsOf,
                        ),
                      );
                    }),
                  ),
          ),
        ),

        // Top Center Rose-Gold Crest + Pink Crystal Heart Gem
        Positioned(
          top: -2,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFB76E79),
                  Color(0xFFFFF1E6),
                  Color(0xFFB76E79),
                ],
              ),
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFEC4899).withValues(alpha: 0.55),
                  blurRadius: 10,
                ),
              ],
            ),
            child: const _CrystalHeartGem(
              size: 22,
              primary: Color(0xFFF472B6),
              secondary: Color(0xFFC026D3),
            ),
          ),
        ),
      ],
    );
  }
}

/// Rank 4+ single row: Rank # | Left Avatar + Name | Neon Lightning + Winged Heart + Score | Right Avatar + Name
class _CoupleLightningRow extends StatelessWidget {
  const _CoupleLightningRow({
    required this.rank,
    required this.pair,
    required this.scoreText,
    required this.initialsOf,
  });

  final int rank;
  final CpPairItem pair;
  final String scoreText;
  final String Function(String) initialsOf;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 24,
          child: Text(
            '$rank',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFE879F9),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 4),
        // Left Partner
        SizedBox(
          width: 78,
          child: Column(
            children: [
              _CoupleAvatarCircle(
                radius: 22,
                initials: initialsOf(pair.userA),
                ringColors: const [Color(0xFFF5CBA7), Color(0xFFEC4899)],
                bgColor: const Color(0xFF581C87),
              ),
              const SizedBox(height: 4),
              Text(
                pair.userA,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        // Center Neon Lightning Arc + Winged Heart + Score
        Expanded(
          child: _WingedHeartConnector(scoreText: scoreText),
        ),
        // Right Partner
        SizedBox(
          width: 78,
          child: Column(
            children: [
              _CoupleAvatarCircle(
                radius: 22,
                initials: initialsOf(pair.userB),
                ringColors: const [Color(0xFFEC4899), Color(0xFFF5CBA7)],
                bgColor: const Color(0xFF701A75),
              ),
              const SizedBox(height: 4),
              Text(
                pair.userB,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Center Winged Pink Crystal Heart with left-cyan & right-magenta neon lightning arcs.
class _WingedHeartConnector extends StatelessWidget {
  const _WingedHeartConnector({required this.scoreText});

  final String scoreText;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 36,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Left cyan & right pink electric lightning bolts
              Positioned.fill(
                child: CustomPaint(
                  painter: _NeonLightningArcPainter(),
                ),
              ),
              // Winged Pink Crystal Heart
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.flip(
                    flipX: true,
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFFFBCFE8),
                      size: 16,
                    ),
                  ),
                  const _CrystalHeartGem(
                    size: 26,
                    primary: Color(0xFFF472B6),
                    secondary: Color(0xFFC026D3),
                  ),
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: Color(0xFFFBCFE8),
                    size: 16,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.34),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _CrystalHeartGem(
                size: 12,
                primary: Color(0xFFF472B6),
                secondary: Color(0xFFC026D3),
              ),
              const SizedBox(width: 4),
              Text(
                scoreText,
                style: const TextStyle(
                  color: Color(0xFFFDE68A),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CoupleAvatarCircle extends StatelessWidget {
  const _CoupleAvatarCircle({
    required this.radius,
    required this.initials,
    required this.ringColors,
    required this.bgColor,
  });

  final double radius;
  final String initials;
  final List<Color> ringColors;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: ringColors,
        ),
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: bgColor,
        child: Text(
          initials,
          style: TextStyle(
            color: Colors.white,
            fontSize: radius * 0.62,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _CrystalHeartGem extends StatelessWidget {
  const _CrystalHeartGem({
    required this.size,
    required this.primary,
    required this.secondary,
  });

  final double size;
  final Color primary;
  final Color secondary;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white, primary, secondary],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(bounds),
      child: Icon(
        Icons.favorite_rounded,
        size: size,
        color: Colors.white,
      ),
    );
  }
}

class _MetallicRankScript extends StatelessWidget {
  const _MetallicRankScript({
    required this.text,
    required this.fontSize,
    required this.gradientColors,
    required this.strokeColor,
  });

  final String text;
  final double fontSize;
  final List<Color> gradientColors;
  final Color strokeColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: 0.4,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.5
              ..color = strokeColor,
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradientColors,
          ).createShader(bounds),
          child: Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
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

class _RoyalCoupleCrown extends StatelessWidget {
  const _RoyalCoupleCrown({
    required this.size,
    required this.crownGold,
    required this.crownDark,
    required this.gemCenter,
    required this.gemHighlight,
  });

  final double size;
  final Color crownGold;
  final Color crownDark;
  final Color gemCenter;
  final Color gemHighlight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.35,
      height: size,
      child: CustomPaint(
        painter: _RoyalCrownPainter(
          crownGold: crownGold,
          crownDark: crownDark,
          gemCenter: gemCenter,
          gemHighlight: gemHighlight,
        ),
      ),
    );
  }
}

class _RoyalCrownPainter extends CustomPainter {
  const _RoyalCrownPainter({
    required this.crownGold,
    required this.crownDark,
    required this.gemCenter,
    required this.gemHighlight,
  });

  final Color crownGold;
  final Color crownDark;
  final Color gemCenter;
  final Color gemHighlight;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final crownPath = Path()
      ..moveTo(w * 0.14, h * 0.86)
      ..lineTo(w * 0.06, h * 0.34)
      ..quadraticBezierTo(w * 0.24, h * 0.56, w * 0.32, h * 0.22)
      ..quadraticBezierTo(w * 0.42, h * 0.46, w * 0.50, h * 0.08)
      ..quadraticBezierTo(w * 0.58, h * 0.46, w * 0.68, h * 0.22)
      ..quadraticBezierTo(w * 0.76, h * 0.56, w * 0.94, h * 0.34)
      ..lineTo(w * 0.86, h * 0.86)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [gemHighlight, crownGold, crownDark],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = gemHighlight;

    canvas.drawPath(crownPath, fillPaint);
    canvas.drawPath(crownPath, borderPaint);

    // Center crystal jewel diamond
    final gemPath = Path()
      ..moveTo(w * 0.50, h * 0.34)
      ..lineTo(w * 0.62, h * 0.54)
      ..lineTo(w * 0.50, h * 0.76)
      ..lineTo(w * 0.38, h * 0.54)
      ..close();

    final gemPaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.white, gemCenter, crownDark],
      ).createShader(
        Rect.fromCircle(center: Offset(w * 0.50, h * 0.52), radius: w * 0.16),
      );
    canvas.drawPath(gemPath, gemPaint);
  }

  @override
  bool shouldRepaint(covariant _RoyalCrownPainter oldDelegate) => false;
}

/// Custom Painter that draws lush, luminous feathered angel wings on both sides.
class _CoupleWingsPainter extends CustomPainter {
  const _CoupleWingsPainter({
    required this.primaryWingColor,
    required this.secondaryWingColor,
    required this.highlightColor,
    required this.goldTrimColor,
    required this.glowIntensity,
    required this.isHero,
  });

  final Color primaryWingColor;
  final Color secondaryWingColor;
  final Color highlightColor;
  final Color goldTrimColor;
  final double glowIntensity;
  final bool isHero;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * (isHero ? 0.54 : 0.56);

    // Soft glowing aura behind the wings
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          primaryWingColor.withValues(alpha: 0.42 * glowIntensity),
          secondaryWingColor.withValues(alpha: 0.16 * glowIntensity),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: size.width * 0.96,
          height: size.height * 0.96,
        ),
      );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy),
        width: size.width * 0.94,
        height: size.height * 0.85,
      ),
      auraPaint,
    );

    // Draw symmetrical left and right feathered wings
    _drawWingSide(canvas, size, isRight: false);
    _drawWingSide(canvas, size, isRight: true);
  }

  void _drawWingSide(Canvas canvas, Size size, {required bool isRight}) {
    final cx = size.width / 2;
    final dir = isRight ? 1.0 : -1.0;
    final wingSpan = size.width * (isHero ? 0.46 : 0.47);
    final baseOffset = isHero ? 42.0 : 24.0;
    final baseY = size.height * (isHero ? 0.54 : 0.56);

    const int featherCount = 6;
    for (int i = 0; i < featherCount; i++) {
      final t = i / (featherCount - 1);
      final length = wingSpan * (1.0 - t * 0.34);
      final angle = (-0.52 + t * 0.88) * dir;
      final startX = cx + dir * (baseOffset * (0.85 + t * 0.18));
      final startY = baseY - (isHero ? 26.0 : 16.0) + t * (isHero ? 48.0 : 30.0);

      final tipX = startX + dir * math.cos(angle) * length;
      final tipY = startY + math.sin(angle.abs()) * (t < 0.35 ? -length * 0.58 : length * 0.28);

      final ctrlX = (startX + tipX) / 2 + dir * (isHero ? 10 : 6);
      final ctrlY = (startY + tipY) / 2 - (isHero ? 14 : 9);

      final path = Path()
        ..moveTo(startX, startY - (isHero ? 9 : 6))
        ..quadraticBezierTo(ctrlX, ctrlY, tipX, tipY)
        ..quadraticBezierTo(
          ctrlX - dir * 6,
          ctrlY + (isHero ? 22 : 14),
          startX,
          startY + (isHero ? 9 : 6),
        )
        ..close();

      final featherPaint = Paint()
        ..shader = LinearGradient(
          begin: isRight ? Alignment.centerLeft : Alignment.centerRight,
          end: isRight ? Alignment.centerRight : Alignment.centerLeft,
          colors: [
            goldTrimColor.withValues(alpha: 0.9),
            primaryWingColor,
            highlightColor,
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(path.getBounds());

      final outlinePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isHero ? 1.2 : 0.9
        ..color = highlightColor.withValues(alpha: 0.82);

      canvas.drawPath(path, featherPaint);
      canvas.drawPath(path, outlinePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CoupleWingsPainter oldDelegate) =>
      oldDelegate.glowIntensity != glowIntensity;
}

/// Electric neon cyan (left) & magenta (right) lightning arcs for Rank 4+ rows.
class _NeonLightningArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final mid = size.width / 2;

    // Left cyan arc
    final leftPath = Path()
      ..moveTo(2, cy + 2)
      ..lineTo(mid * 0.35, cy - 6)
      ..lineTo(mid * 0.55, cy + 5)
      ..lineTo(mid - 20, cy - 2);

    // Right pink-magenta arc
    final rightPath = Path()
      ..moveTo(mid + 20, cy - 2)
      ..lineTo(mid + (mid * 0.42), cy + 5)
      ..lineTo(mid + (mid * 0.68), cy - 6)
      ..lineTo(size.width - 2, cy + 2);

    final leftGlow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.55)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final rightGlow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..color = const Color(0xFFEC4899).withValues(alpha: 0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final core = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = Colors.white;

    canvas.drawPath(leftPath, leftGlow);
    canvas.drawPath(leftPath, core);
    canvas.drawPath(rightPath, rightGlow);
    canvas.drawPath(rightPath, core);
  }

  @override
  bool shouldRepaint(covariant _NeonLightningArcPainter oldDelegate) => false;
}
