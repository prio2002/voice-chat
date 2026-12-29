import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/auth_providers.dart';
import '../../profile/presentation/profile_customization_provider.dart';
import '../data/social_rankings_store.dart';

/// Fun Star Cyber-Neon Esports "FAMILY HONOR" Ranking Screen matching the exact reference UI:
/// - Full-bleed neon arena backdrop with pink lightning & cyan speed streaks
/// - Bold golden 3D "FAMILY HONOR" title + circular Back & "?" Rules buttons
/// - Hexagonal TOP1 Family Crest + 5-member squad circle showcase + "THIS WEEK TOP1" neon nameplate
/// - 3 angled tabs: "This Week Ranking" | "Last Week Ranking" | "Reward"
/// - Live CountDown strip: Days | HH : MM : SS
/// - Electric Purple (TOP1), Sapphire Cyan (TOP2), Emerald Green (TOP3) family banner cards
/// - Sticky bright-gold "Create My Family" bottom CTA button.
class FamilyHonorScreen extends ConsumerStatefulWidget {
  const FamilyHonorScreen({super.key});

  @override
  ConsumerState<FamilyHonorScreen> createState() => _FamilyHonorScreenState();
}

enum _FamilyTab { thisWeek, lastWeek, reward }

class _FamilyHonorScreenState extends ConsumerState<FamilyHonorScreen> {
  _FamilyTab _tab = _FamilyTab.thisWeek;
  late Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  ({String d, String h, String m, String s}) _countdownParts() {
    final daysUntilSunday = (7 - _now.weekday) % 7;
    final endOfWeek = DateTime(
      _now.year,
      _now.month,
      _now.day + (daysUntilSunday == 0 ? 7 : daysUntilSunday),
      23,
      59,
      59,
    );
    final diff = endOfWeek.difference(_now);
    return (
      d: diff.inDays.clamp(0, 6).toString().padLeft(2, '0'),
      h: (diff.inHours % 24).clamp(0, 23).toString().padLeft(2, '0'),
      m: (diff.inMinutes % 60).clamp(0, 59).toString().padLeft(2, '0'),
      s: (diff.inSeconds % 60).clamp(0, 59).toString().padLeft(2, '0'),
    );
  }

  String _formatScore(int score) {
    if (score >= 1000000000) {
      return '${(score / 1000000000).toStringAsFixed(2)}B';
    }
    if (score >= 1000000) {
      return '${(score / 1000000).toStringAsFixed(2)}M';
    }
    if (score >= 1000) {
      return '${(score / 1000).toStringAsFixed(1)}K';
    }
    return '$score';
  }

  void _showRulesDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF10193B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFF38BDF8), width: 1.5),
        ),
        title: const Text(
          'Family Honor Rules',
          style: TextStyle(
            color: Color(0xFFFDE047),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: const Text(
          '1. Create or join a Family to compete in Weekly Family Honor Rankings.\n\n'
          '2. Every gift sent or received by Family members boosts the Family Honor score.\n\n'
          '3. TOP1, TOP2, and TOP3 Families each week win exclusive Hexagonal Family Crests, Squad Badges, and Bonus Coins!',
          style: TextStyle(color: Colors.white70, height: 1.5, fontSize: 13),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFACC15),
              foregroundColor: const Color(0xFF1E1B18),
            ),
            child: const Text(
              'Got it',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  void _openCreateFamilySheet() {
    final nameCtrl = TextEditingController();
    final mottoCtrl = TextEditingController();
    final user = ref.read(authControllerProvider).user;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF121C42),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 18,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Create My Family (নতুন ফ্যামিলি তৈরি করুন)',
                style: TextStyle(
                  color: Color(0xFFFDE047),
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Family Name',
                  labelStyle: const TextStyle(color: Colors.white70),
                  hintText: 'e.g. Royal Bengal Squad',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.08),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFF38BDF8)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: mottoCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Family Motto (Optional)',
                  labelStyle: const TextStyle(color: Colors.white70),
                  hintText: 'Together we shine on Fun Star!',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.08),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final famName = nameCtrl.text.trim();
                  if (famName.isEmpty) return;
                  await ref.read(socialRankingsProvider.notifier).createFamily(
                        name: famName,
                        ownerName: user?.displayName ?? 'Fun Star Host',
                        motto: mottoCtrl.text.trim(),
                      );
                  ref
                      .read(profileCustomizationProvider.notifier)
                      .setFamily(famName);
                  if (sheetCtx.mounted) {
                    Navigator.of(sheetCtx).pop();
                  }
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('"$famName" ফ্যামিলি সফলভাবে তৈরি হয়েছে!'),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFACC15),
                  foregroundColor: const Color(0xFF1E1B18),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Create My Family',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final rankings = ref.watch(socialRankingsProvider);
    final families = rankings.families;
    final top1 = families.isNotEmpty ? families.first : null;
    final cd = _countdownParts();

    return Scaffold(
      backgroundColor: const Color(0xFF0A102E),
      body: Stack(
        children: [
          // 1. Full-Bleed Cyber-Neon Esports Arena Backdrop
          Positioned.fill(
            child: Image.asset(
              'assets/images/ui/family_honor_bg.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1B124A), Color(0xFF0A102E)],
                  ),
                ),
              ),
            ),
          ),

          // Subtle bottom contrast gradient
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.45, 0.72, 1.0],
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.transparent,
                    const Color(0xFF0B1338).withValues(alpha: 0.75),
                    const Color(0xFF0A102E).withValues(alpha: 0.96),
                  ],
                ),
              ),
            ),
          ),

          // 2. Main Scrollable Layout + Sticky Golden CTA Bar
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                    children: [
                      // Top Bar: Back + "FAMILY HONOR" 3D Gold Title + "?" Rules
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _NeonCircleIconButton(
                            icon: Icons.reply_rounded,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  'FAMILY',
                                  style: TextStyle(
                                    color: const Color(0xFFFFF59D),
                                    fontSize: 32,
                                    fontWeight: FontWeight.w900,
                                    fontStyle: FontStyle.italic,
                                    height: 0.98,
                                    letterSpacing: 1.5,
                                    shadows: [
                                      Shadow(
                                        color: const Color(0xFFF59E0B)
                                            .withValues(alpha: 0.9),
                                        blurRadius: 14,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  'HONOR',
                                  style: TextStyle(
                                    color: const Color(0xFFFDE047),
                                    fontSize: 32,
                                    fontWeight: FontWeight.w900,
                                    fontStyle: FontStyle.italic,
                                    height: 1.0,
                                    letterSpacing: 2,
                                    shadows: [
                                      Shadow(
                                        color: const Color(0xFFEA580C)
                                            .withValues(alpha: 0.85),
                                        blurRadius: 14,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _NeonCircleIconButton(
                            label: '?',
                            onTap: _showRulesDialog,
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Hero Squad Showcase (Hexagonal Crest + 5 Squad Avatars + THIS WEEK TOP1 Nameplate)
                      _FamilyTop1SquadHero(top1: top1),

                      const SizedBox(height: 14),

                      // 3 Angled Esports Tabs: This Week Ranking | Last Week Ranking | Reward
                      Row(
                        children: [
                          _AngledTabButton(
                            label: 'This Week\nRanking',
                            selected: _tab == _FamilyTab.thisWeek,
                            onTap: () =>
                                setState(() => _tab = _FamilyTab.thisWeek),
                          ),
                          const SizedBox(width: 8),
                          _AngledTabButton(
                            label: 'Last Week\nRanking',
                            selected: _tab == _FamilyTab.lastWeek,
                            onTap: () =>
                                setState(() => _tab = _FamilyTab.lastWeek),
                          ),
                          const SizedBox(width: 8),
                          _AngledTabButton(
                            label: 'Reward',
                            selected: _tab == _FamilyTab.reward,
                            onTap: () =>
                                setState(() => _tab = _FamilyTab.reward),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Live CountDown Strip
                      if (_tab != _FamilyTab.reward)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF142152).withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFF38BDF8)
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'CountDown',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 10),
                              _CountdownBox(value: cd.d),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6),
                                child: Text(
                                  'Days |',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              _CountdownBox(value: cd.h),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4),
                                child: Text(
                                  ':',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              _CountdownBox(value: cd.m),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4),
                                child: Text(
                                  ':',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              _CountdownBox(value: cd.s),
                            ],
                          ),
                        ),

                      const SizedBox(height: 12),

                      // Tab Body: Reward Showcase OR Cyber-Neon Family Ranking Banners
                      if (_tab == _FamilyTab.reward)
                        const _FamilyRewardsList()
                      else if (families.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 38,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF131D46).withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFF38BDF8)
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                          child: const Column(
                            children: [
                              Icon(
                                Icons.groups_rounded,
                                color: Color(0xFFFDE047),
                                size: 46,
                              ),
                              SizedBox(height: 10),
                              Text(
                                'এখনো কোনো ফ্যামিলি তৈরি হয়নি!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'নিচের "Create My Family" বাটনে ক্লিক করে প্রথম TOP1 ফ্যামিলি তৈরি করুন!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Column(
                          children: [
                            for (var i = 0; i < families.length; i++) ...[
                              _CyberFamilyBannerCard(
                                rank: i + 1,
                                family: families[i],
                                scoreText: _formatScore(families[i].score),
                              ),
                              const SizedBox(height: 10),
                            ],
                          ],
                        ),
                    ],
                  ),
                ),

                // 3. Sticky Bottom Yellow-Gold "Create My Family" Bar
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    10,
                    16,
                    MediaQuery.paddingOf(context).bottom + 12,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF0E1B4D), Color(0xFF172554)],
                    ),
                    border: Border(
                      top: BorderSide(color: Color(0xFF38BDF8), width: 1),
                    ),
                  ),
                  child: SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: _openCreateFamilySheet,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFACC15),
                        foregroundColor: const Color(0xFF1E1B18),
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Create My Family',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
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

class _NeonCircleIconButton extends StatelessWidget {
  const _NeonCircleIconButton({this.icon, this.label, required this.onTap});

  final IconData? icon;
  final String? label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF0F294A).withValues(alpha: 0.78),
          border: Border.all(
            color: const Color(0xFF38BDF8).withValues(alpha: 0.7),
            width: 1.4,
          ),
        ),
        child: Center(
          child: icon != null
              ? Icon(icon, color: const Color(0xFF7DD3FC), size: 20)
              : Text(
                  label ?? '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
        ),
      ),
    );
  }
}

class _FamilyTop1SquadHero extends StatelessWidget {
  const _FamilyTop1SquadHero({required this.top1});

  final FamilyClubItem? top1;

  @override
  Widget build(BuildContext context) {
    final famName = top1?.name ?? 'FUN STAR TOP1';
    final ownerInitial =
        (top1?.ownerName.isNotEmpty == true) ? top1!.ownerName[0].toUpperCase() : 'F';

    return Column(
      children: [
        SizedBox(
          height: 215,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Top Center Hexagonal Family Crest
              Positioned(
                top: 0,
                child: _HexagonalCrest(
                  label: famName.isNotEmpty ? famName[0].toUpperCase() : 'F',
                  size: 86,
                  borderColor: const Color(0xFF38BDF8),
                  fillColors: const [Color(0xFFF59E0B), Color(0xFF92400E)],
                ),
              ),

              // Upper-Left Squad Member Slot
              Positioned(
                top: 44,
                left: 36,
                child: _NeonSquadAvatar(label: 'M1', size: 66),
              ),

              // Upper-Right Squad Member Slot
              Positioned(
                top: 44,
                right: 36,
                child: _NeonSquadAvatar(label: 'M2', size: 66),
              ),

              // Lower-Left Squad Member Slot
              Positioned(
                bottom: 24,
                left: 12,
                child: _NeonSquadAvatar(label: 'M3', size: 64),
              ),

              // Lower-Right Squad Member Slot
              Positioned(
                bottom: 24,
                right: 12,
                child: _NeonSquadAvatar(label: 'M4', size: 64),
              ),

              // Center Leader Avatar
              Positioned(
                bottom: 34,
                child: _NeonSquadAvatar(
                  label: ownerInitial,
                  size: 74,
                  isLeader: true,
                ),
              ),

              // "THIS WEEK TOP1" Cyan Ribbon Tag
              Positioned(
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0284C7), Color(0xFF38BDF8)],
                    ),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.6),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: const Text(
                    'THIS WEEK TOP1',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),

        // Neon Hexagonal Nameplate with Pink << >> Chevrons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '«',
              style: TextStyle(
                color: Color(0xFFEC4899),
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              constraints: const BoxConstraints(minWidth: 190, maxWidth: 240),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0C4A6E), Color(0xFF0369A1), Color(0xFF0C4A6E)],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF38BDF8), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF38BDF8).withValues(alpha: 0.5),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Text(
                famName,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFFDE047),
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              '»',
              style: TextStyle(
                color: Color(0xFFEC4899),
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NeonSquadAvatar extends StatelessWidget {
  const _NeonSquadAvatar({
    required this.label,
    required this.size,
    this.isLeader = false,
  });

  final String label;
  final double size;
  final bool isLeader;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: isLeader
              ? const [Color(0xFFFDE047), Color(0xFF38BDF8), Color(0xFFEC4899)]
              : const [Color(0xFF38BDF8), Color(0xFF818CF8)],
        ),
        boxShadow: [
          BoxShadow(
            color: (isLeader
                    ? const Color(0xFF38BDF8)
                    : const Color(0xFF6366F1))
                .withValues(alpha: 0.55),
            blurRadius: 12,
          ),
        ],
      ),
      child: CircleAvatar(
        backgroundColor: const Color(0xFF151E4A),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: isLeader ? 22 : 14,
          ),
        ),
      ),
    );
  }
}

class _HexagonalCrest extends StatelessWidget {
  const _HexagonalCrest({
    required this.label,
    required this.size,
    required this.borderColor,
    required this.fillColors,
  });

  final String label;
  final double size;
  final Color borderColor;
  final List<Color> fillColors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _HexagonPainter(
          borderColor: borderColor,
          fillColors: fillColors,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: size * 0.34,
              shadows: const [Shadow(color: Colors.black54, blurRadius: 4)],
            ),
          ),
        ),
      ),
    );
  }
}

class _HexagonPainter extends CustomPainter {
  const _HexagonPainter({required this.borderColor, required this.fillColors});

  final Color borderColor;
  final List<Color> fillColors;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.46;
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = (math.pi / 3) * i - math.pi / 2;
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: fillColors,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path, fillPaint);

    final strokePaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _HexagonPainter oldDelegate) => false;
}

class _AngledTabButton extends StatelessWidget {
  const _AngledTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF0EA5E9), Color(0xFF1D4ED8)],
                  )
                : const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF172554), Color(0xFF0F172A)],
                  ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? const Color(0xFF7DD3FC)
                  : const Color(0xFF38BDF8).withValues(alpha: 0.35),
              width: selected ? 1.8 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: const Color(0xFF0EA5E9).withValues(alpha: 0.55),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : Colors.white70,
              fontSize: 12,
              height: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _CountdownBox extends StatelessWidget {
  const _CountdownBox({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF1E3A8A),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: const Color(0xFF60A5FA).withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12.5,
          fontWeight: FontWeight.w900,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _CyberFamilyBannerCard extends StatelessWidget {
  const _CyberFamilyBannerCard({
    required this.rank,
    required this.family,
    required this.scoreText,
  });

  final int rank;
  final FamilyClubItem family;
  final String scoreText;

  @override
  Widget build(BuildContext context) {
    final colors = rank == 1
        ? const [Color(0xFF4C1D95), Color(0xFF9333EA), Color(0xFF3B82F6)]
        : rank == 2
            ? const [Color(0xFF0369A1), Color(0xFF2563EB), Color(0xFF38BDF8)]
            : rank == 3
                ? const [Color(0xFF065F46), Color(0xFF10B981), Color(0xFF0D9488)]
                : const [Color(0xFF1E293B), Color(0xFF334155)];

    final rankColor = rank == 1
        ? const Color(0xFFFDE047)
        : rank == 2
            ? const Color(0xFF7DD3FC)
            : rank == 3
                ? const Color(0xFF6EE7B7)
                : Colors.white70;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: colors.first.withValues(alpha: 0.45),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              rank <= 3 ? 'TOP$rank' : '#$rank',
              style: TextStyle(
                color: rankColor,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          _HexagonalCrest(
            label: family.name.isNotEmpty ? family.name[0].toUpperCase() : 'F',
            size: 52,
            borderColor: rankColor,
            fillColors: [colors.first, colors.last],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.32),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: rankColor.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Text(
                    family.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: rankColor,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (var m = 0; m < math.min(5, family.memberCount + 2); m++)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: CircleAvatar(
                          radius: 10,
                          backgroundColor: Colors.white24,
                          child: Text(
                            m == 0
                                ? (family.ownerName.isNotEmpty
                                    ? family.ownerName[0].toUpperCase()
                                    : 'L')
                                : '${m + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFFFDE047), Color(0xFFD97706)],
                  ),
                ),
                child: const Center(
                  child: Text(
                    '\$',
                    style: TextStyle(
                      color: Color(0xFF78350F),
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                scoreText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FamilyRewardsList extends StatelessWidget {
  const _FamilyRewardsList();

  @override
  Widget build(BuildContext context) {
    final rewards = [
      (
        rank: 'TOP1',
        title: 'Champion Family Crest + 1M Bonus Coins',
        sub: '7 Days Exclusive Neon Badge for All Members',
        colors: const [Color(0xFF5B21B6), Color(0xFF9333EA)],
      ),
      (
        rank: 'TOP2',
        title: 'Sapphire Family Crest + 500K Bonus Coins',
        sub: '7 Days Silver-Blue Squad Badge for All Members',
        colors: const [Color(0xFF0369A1), Color(0xFF2563EB)],
      ),
      (
        rank: 'TOP3',
        title: 'Emerald Family Crest + 250K Bonus Coins',
        sub: '7 Days Emerald Squad Badge for All Members',
        colors: const [Color(0xFF065F46), Color(0xFF10B981)],
      ),
    ];

    return Column(
      children: rewards.map((r) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: r.colors),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white30),
          ),
          child: Row(
            children: [
              Text(
                r.rank,
                style: const TextStyle(
                  color: Color(0xFFFDE047),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      r.sub,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
