import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/daily_reward_service.dart';

/// Shows the Fun Star 7-Day Daily Reward popup dialog.
Future<void> showDailyRewardDialog(
  BuildContext context, {
  required String userId,
  required DailyRewardStatus initialStatus,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (_) => _DailyRewardDialog(
      userId: userId,
      initialStatus: initialStatus,
    ),
  );
}

class _DailyRewardDialog extends StatefulWidget {
  const _DailyRewardDialog({
    required this.userId,
    required this.initialStatus,
  });

  final String userId;
  final DailyRewardStatus initialStatus;

  @override
  State<_DailyRewardDialog> createState() => _DailyRewardDialogState();
}

class _DailyRewardDialogState extends State<_DailyRewardDialog>
    with SingleTickerProviderStateMixin {
  late DailyRewardStatus _status;
  late final AnimationController _animCtrl;
  bool _claiming = false;

  static const Color _tealStart = Color(0xFF14D9A2);
  static const Color _tealEnd = Color(0xFF07B385);
  static const Color _cardBg = Color(0xFFF3F5F8);
  static const Color _activeBg = Color(0xFFE7FBF4);

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (_claiming) return;
    final now = DateTime.now();
    if (_status.isClaimedToday(now)) {
      Navigator.of(context).pop();
      return;
    }

    setState(() => _claiming = true);
    final result = await DailyRewardService.claimToday(widget.userId, now: now);
    if (!mounted) return;
    setState(() {
      _status = result.status;
      _claiming = false;
    });

    final claimed = result.claimed;
    if (claimed != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF0A8F6B),
          content: Text(
            '🎉 Day ${claimed.day} Reward Claimed: ${claimed.rewardSummary ?? '${claimed.coins} Coins'}!',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      );
    }

    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final claimedToday = _status.isClaimedToday(now);
    final activeDay = _status.activeDay(now);

    bool isClaimed(int day) {
      if (claimedToday) return day <= _status.claimedDays;
      return day < activeDay;
    }

    bool isActive(int day) => day == activeDay;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            // Main White Rounded Card
            Container(
              margin: const EdgeInsets.only(top: 44),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.32),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Vibrant Emerald-Teal Curved Top Header
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 28, 18, 18),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_tealStart, _tealEnd],
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -6,
                            top: -18,
                            child: IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: double.infinity,
                            child: Column(
                              children: [
                                Text(
                                  'Daily Reward',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 23,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Sign in for 7 days for rich rewards',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 7-Day Reward Grid Body
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Row 1: Days 1, 2, 3, 4
                        Row(
                          children: [
                            Expanded(
                              child: _SmallDayTile(
                                day: 1,
                                isActive: isActive(1),
                                isClaimed: isClaimed(1),
                                visual: const _GoldCoinStack(size: 38),
                                label: '6000',
                                showCoinDot: true,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _SmallDayTile(
                                day: 2,
                                isActive: isActive(2),
                                isClaimed: isClaimed(2),
                                visual: const _GoldCoinStack(size: 38),
                                label: '6000',
                                showCoinDot: true,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _SmallDayTile(
                                day: 3,
                                isActive: isActive(3),
                                isClaimed: isClaimed(3),
                                visual: const _GoldFrameRing(size: 38),
                                label: 'x1 Day',
                                showCoinDot: false,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _SmallDayTile(
                                day: 4,
                                isActive: isActive(4),
                                isClaimed: isClaimed(4),
                                visual: const _GoldCoinStack(size: 38),
                                label: '12000',
                                showCoinDot: true,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // Row 2: Days 5 & 6 (2 wide cards)
                        Row(
                          children: [
                            Expanded(
                              child: _MediumDayTile(
                                day: 5,
                                isActive: isActive(5),
                                isClaimed: isClaimed(5),
                                leftVisual: const _GoldCoinStack(size: 36),
                                leftLabel: '12000',
                                rightVisual: _MiniRideBadge(
                                  icon: Icons.two_wheeler_rounded,
                                  colors: const [
                                    Color(0xFFFFD54F),
                                    Color(0xFFD97706),
                                  ],
                                ),
                                rightLabel: 'x1 Day',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MediumDayTile(
                                day: 6,
                                isActive: isActive(6),
                                isClaimed: isClaimed(6),
                                leftVisual: const _GoldCoinStack(size: 36),
                                leftLabel: '12000',
                                rightVisual: Container(
                                  width: 34,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0xFFFF7A59),
                                        Color(0xFFFFC15E),
                                        Color(0xFF311B92),
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFFF7A59)
                                            .withValues(alpha: 0.35),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.wb_twilight_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                                rightLabel: 'x3 Days',
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // Row 3: Day 7 Full-Width "Big Reward" Banner
                        _BigRewardDay7Card(
                          isActive: isActive(7),
                          isClaimed: isClaimed(7),
                        ),

                        const SizedBox(height: 18),

                        // Sign In CTA Pill Button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: claimedToday
                                    ? const [
                                        Color(0xFF94A3B8),
                                        Color(0xFF64748B),
                                      ]
                                    : const [_tealStart, _tealEnd],
                              ),
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                if (!claimedToday)
                                  BoxShadow(
                                    color: _tealEnd.withValues(alpha: 0.38),
                                    blurRadius: 14,
                                    offset: const Offset(0, 6),
                                  ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _claiming ? null : _handleSignIn,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              child: _claiming
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      claimedToday
                                          ? 'Signed In Today ✓'
                                          : 'Sign In',
                                      style: const TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.3,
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
            ),

            // Floating 3D Calendar + Checkmark + Sparkle Stars Icon on Top
            AnimatedBuilder(
              animation: _animCtrl,
              builder: (context, _) {
                final dy = math.sin(_animCtrl.value * math.pi) * -4.0;
                return Transform.translate(
                  offset: Offset(0, dy),
                  child: const _Floating3dCalendarBadge(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Floating3dCalendarBadge extends StatelessWidget {
  const _Floating3dCalendarBadge();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 76,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Left sparkle star
          const Positioned(
            left: 12,
            top: 8,
            child: Icon(
              Icons.star_rounded,
              color: Color(0xFFFFD54F),
              size: 20,
            ),
          ),
          // Right sparkle star
          const Positioned(
            right: 8,
            bottom: 4,
            child: Icon(
              Icons.star_rounded,
              color: Color(0xFFFFC107),
              size: 26,
            ),
          ),
          // 3D Calendar Tile
          Transform.rotate(
            angle: 0.08,
            child: Container(
              width: 78,
              height: 62,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.22),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    height: 18,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF14D9A2), Color(0xFF07B385)],
                      ),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        CircleAvatar(radius: 3, backgroundColor: Colors.white),
                        CircleAvatar(radius: 3, backgroundColor: Colors.white),
                      ],
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Icon(
                        Icons.check_rounded,
                        color: Color(0xFF07B385),
                        size: 30,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Tilted pencil accent on left
          Positioned(
            left: 20,
            bottom: 4,
            child: Transform.rotate(
              angle: -0.65,
              child: Container(
                width: 14,
                height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFB74D), Color(0xFFF57C00)],
                  ),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCornerBadge extends StatelessWidget {
  const _DayCornerBadge({required this.day});

  final int day;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: const BoxDecoration(
        color: Color(0xFF12CE9A),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
      ),
      child: Text(
        '$day',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _SmallDayTile extends StatelessWidget {
  const _SmallDayTile({
    required this.day,
    required this.isActive,
    required this.isClaimed,
    required this.visual,
    required this.label,
    required this.showCoinDot,
  });

  final int day;
  final bool isActive;
  final bool isClaimed;
  final Widget visual;
  final String label;
  final bool showCoinDot;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 102,
      decoration: BoxDecoration(
        color: isActive
            ? _DailyRewardDialogState._activeBg
            : _DailyRewardDialogState._cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? const Color(0xFF12CE9A) : Colors.transparent,
          width: 1.8,
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: 0, left: 0, child: _DayCornerBadge(day: day)),
          if (isClaimed)
            const Positioned(
              top: 4,
              right: 4,
              child: Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF10B981),
                size: 16,
              ),
            ),
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                visual,
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: Color(0xFF1E2230),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (showCoinDot) ...[
                      const SizedBox(width: 2),
                      const _MiniCoinDot(),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MediumDayTile extends StatelessWidget {
  const _MediumDayTile({
    required this.day,
    required this.isActive,
    required this.isClaimed,
    required this.leftVisual,
    required this.leftLabel,
    required this.rightVisual,
    required this.rightLabel,
  });

  final int day;
  final bool isActive;
  final bool isClaimed;
  final Widget leftVisual;
  final String leftLabel;
  final Widget rightVisual;
  final String rightLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      decoration: BoxDecoration(
        color: isActive
            ? _DailyRewardDialogState._activeBg
            : _DailyRewardDialogState._cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? const Color(0xFF12CE9A) : Colors.transparent,
          width: 1.8,
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: 0, left: 0, child: _DayCornerBadge(day: day)),
          if (isClaimed)
            const Positioned(
              top: 4,
              right: 6,
              child: Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF10B981),
                size: 16,
              ),
            ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 16, 6, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        leftVisual,
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              leftLabel,
                              style: const TextStyle(
                                color: Color(0xFF1E2230),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const _MiniCoinDot(),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        rightVisual,
                        const SizedBox(height: 6),
                        Text(
                          rightLabel,
                          style: const TextStyle(
                            color: Color(0xFF1E2230),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BigRewardDay7Card extends StatelessWidget {
  const _BigRewardDay7Card({
    required this.isActive,
    required this.isClaimed,
  });

  final bool isActive;
  final bool isClaimed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isActive
              ? const [Color(0xFFFFF8E1), Color(0xFFE7FBF4)]
              : const [Color(0xFFFFFBF0), Color(0xFFF6F2EA)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActive
              ? const Color(0xFF12CE9A)
              : const Color(0xFFF59E0B).withValues(alpha: 0.35),
          width: isActive ? 1.8 : 1.1,
        ),
      ),
      child: Stack(
        children: [
          // Top-left Day 7 + Big Reward ribbon
          Positioned(
            top: 0,
            left: 0,
            child: Row(
              children: [
                const _DayCornerBadge(day: 7),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFFB74D), Color(0xFFF59E0B)],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomRight: Radius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Big Reward',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isClaimed)
            const Positioned(
              top: 6,
              right: 8,
              child: Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF10B981),
                size: 18,
              ),
            ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 22, 10, 6),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _GoldCoinStack(size: 38),
                        SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '18000',
                              style: TextStyle(
                                color: Color(0xFF1E2230),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(width: 2),
                            _MiniCoinDot(),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _GoldFrameRing(size: 38, isSuperFans: true),
                        SizedBox(height: 6),
                        Text(
                          'x3 Days',
                          style: TextStyle(
                            color: Color(0xFF1E2230),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _MiniRideBadge(
                          icon: Icons.directions_car_filled_rounded,
                          colors: const [Color(0xFFFACC15), Color(0xFFEA580C)],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'x3 Days',
                          style: TextStyle(
                            color: Color(0xFF1E2230),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Treasure Chest accent on right
                  Container(
                    width: 48,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFA7F3D0), Color(0xFFFDE68A)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.5),
                      ),
                    ),
                    child: const Icon(
                      Icons.card_giftcard_rounded,
                      color: Color(0xFFB45309),
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldCoinStack extends StatelessWidget {
  const _GoldCoinStack({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [Color(0xFFFFF59D), Color(0xFFFFC107), Color(0xFFE65100)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.monetization_on_rounded,
          color: const Color(0xFF7C2D12),
          size: size * 0.62,
        ),
      ),
    );
  }
}

class _GoldFrameRing extends StatelessWidget {
  const _GoldFrameRing({required this.size, this.isSuperFans = false});

  final double size;
  final bool isSuperFans;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSuperFans ? const Color(0xFFEF4444) : const Color(0xFFF59E0B),
          width: 4,
        ),
        boxShadow: [
          BoxShadow(
            color: (isSuperFans
                    ? const Color(0xFFEF4444)
                    : const Color(0xFFF59E0B))
                .withValues(alpha: 0.35),
            blurRadius: 8,
          ),
        ],
      ),
      child: Center(
        child: Icon(
          isSuperFans
              ? Icons.workspace_premium_rounded
              : Icons.auto_awesome_rounded,
          color: isSuperFans ? const Color(0xFFDC2626) : const Color(0xFFD97706),
          size: size * 0.45,
        ),
      ),
    );
  }
}

class _MiniRideBadge extends StatelessWidget {
  const _MiniRideBadge({required this.icon, required this.colors});

  final IconData icon;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 22),
    );
  }
}

class _MiniCoinDot extends StatelessWidget {
  const _MiniCoinDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFFFFE082), Color(0xFFF59E0B)],
        ),
      ),
      child: const Center(
        child: Text(
          '\$',
          style: TextStyle(
            color: Color(0xFF78350F),
            fontSize: 8,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
