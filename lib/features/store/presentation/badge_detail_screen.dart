import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../profile/presentation/profile_customization_provider.dart';

/// Sculpted 3D metallic winged shield badge emblem.
/// Renders in sculpted platinum-silver when [isColored] is false (unearned/tier preview)
/// and in vibrant animated royal gold + jewel tones when [isColored] is true.
class Metallic3dBadgeCrest extends StatefulWidget {
  const Metallic3dBadgeCrest({
    super.key,
    required this.badge,
    this.size = 112,
    this.isColored = false,
    this.isAnimated = false,
  });

  final HonorBadge badge;
  final double size;
  final bool isColored;
  final bool isAnimated;

  @override
  State<Metallic3dBadgeCrest> createState() => _Metallic3dBadgeCrestState();
}

class _Metallic3dBadgeCrestState extends State<Metallic3dBadgeCrest>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    if (widget.isAnimated) {
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant Metallic3dBadgeCrest oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimated && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if (!widget.isAnimated && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final colored = widget.isColored;
    final c1 = colored ? widget.badge.colors.first : const Color(0xFFD5DAE3);
    final c2 = colored ? widget.badge.colors.last : const Color(0xFF7B8291);
    final rimLight = colored ? const Color(0xFFFFE59D) : const Color(0xFFF3F6FB);
    final rimDark = colored ? const Color(0xFFB46918) : const Color(0xFF5D6472);

    Widget buildEmblem(double t) {
      final floatDy = widget.isAnimated ? math.sin(t * math.pi) * -6.0 : 0.0;
      final glowAlpha = colored ? (0.36 + t * 0.22) : 0.12;

      return Transform.translate(
        offset: Offset(0, floatDy),
        child: SizedBox(
          width: s,
          height: s * 1.06,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Ambient glow behind crest
              Container(
                width: s * 0.84,
                height: s * 0.84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (colored ? c2 : const Color(0xFFE2E8F0))
                          .withValues(alpha: glowAlpha),
                      blurRadius: s * 0.3,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),

              // Winged metallic shield frame
              CustomPaint(
                size: Size(s, s * 1.02),
                painter: _WingedCrestPainter(
                  rimLight: rimLight,
                  rimDark: rimDark,
                  accent: c2,
                  isColored: colored,
                ),
              ),

              // Inner jewel medallion
              Container(
                width: s * 0.58,
                height: s * 0.58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.3, -0.35),
                    radius: 0.95,
                    colors: colored
                        ? [
                            Color.lerp(c1, Colors.white, 0.28)!,
                            c1,
                            Color.lerp(c2, Colors.black, 0.35)!,
                          ]
                        : const [
                            Color(0xFF474C57),
                            Color(0xFF23262E),
                            Color(0xFF13151A),
                          ],
                  ),
                  border: Border.all(
                    color: rimLight.withValues(alpha: 0.9),
                    width: s * 0.032,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.45),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  widget.badge.icon,
                  size: s * 0.30,
                  color: colored ? Colors.white : const Color(0xFFE5E9F0),
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),

              // Top crown gem
              Positioned(
                top: s * 0.03,
                child: Container(
                  width: s * 0.14,
                  height: s * 0.14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: colored
                          ? [const Color(0xFFFFF7D6), const Color(0xFFF59E0B)]
                          : [const Color(0xFFF8FAFC), const Color(0xFF94A3B8)],
                    ),
                    border: Border.all(color: Colors.white, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: (colored ? const Color(0xFFF59E0B) : Colors.white)
                            .withValues(alpha: 0.6),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.diamond_rounded,
                    size: s * 0.085,
                    color: colored
                        ? const Color(0xFF78350F)
                        : const Color(0xFF334155),
                  ),
                ),
              ),

              // Bottom metallic ribbon label (SVIP10 / 1st / PK / I / III / etc.)
              if (widget.badge.crestLabel != null)
                Positioned(
                  bottom: s * 0.09,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: s * 0.10,
                      vertical: s * 0.025,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: colored
                            ? [
                                const Color(0xFF3B1A08),
                                const Color(0xFF1E0B04),
                                const Color(0xFF3B1A08),
                              ]
                            : [
                                const Color(0xFF3A3E47),
                                const Color(0xFF1F2229),
                                const Color(0xFF3A3E47),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: rimLight,
                        width: math.max(1.0, s * 0.015),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.55),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      widget.badge.crestLabel!,
                      style: TextStyle(
                        color: colored
                            ? const Color(0xFFFFE59D)
                            : const Color(0xFFF1F5F9),
                        fontSize: (s * 0.095).clamp(8.5, 16.0),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    if (!widget.isAnimated) {
      return buildEmblem(0.5);
    }
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) => buildEmblem(_ctrl.value),
    );
  }
}

class _WingedCrestPainter extends CustomPainter {
  const _WingedCrestPainter({
    required this.rimLight,
    required this.rimDark,
    required this.accent,
    required this.isColored,
  });

  final Color rimLight;
  final Color rimDark;
  final Color accent;
  final bool isColored;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;

    final wingPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [rimLight, rimDark],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    // Draw symmetric left & right metallic feathers/wings
    for (final dir in [-1.0, 1.0]) {
      for (var i = 0; i < 4; i++) {
        final angle = (-0.52 + i * 0.28);
        final length = r * (1.16 - i * 0.08);
        final wingPath = Path()
          ..moveTo(cx + dir * r * 0.52, cy + (i - 1.5) * r * 0.22)
          ..quadraticBezierTo(
            cx + dir * length * 0.92,
            cy + math.sin(angle) * length * 0.55 - r * 0.16,
            cx + dir * length,
            cy + math.sin(angle) * length * 0.72,
          )
          ..quadraticBezierTo(
            cx + dir * length * 0.85,
            cy + math.sin(angle) * length * 0.85 + r * 0.12,
            cx + dir * r * 0.48,
            cy + (i - 1.0) * r * 0.24,
          )
          ..close();
        canvas.drawPath(wingPath, wingPaint);
      }
    }

    // Hexagonal/Shield outer crest frame
    final shieldPath = Path()
      ..moveTo(cx, cy - r * 0.96)
      ..lineTo(cx + r * 0.76, cy - r * 0.46)
      ..lineTo(cx + r * 0.68, cy + r * 0.46)
      ..lineTo(cx, cy + r * 0.92)
      ..lineTo(cx - r * 0.68, cy + r * 0.46)
      ..lineTo(cx - r * 0.76, cy - r * 0.46)
      ..close();

    final shieldFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          rimLight,
          isColored ? accent : const Color(0xFF94A3B8),
          rimDark,
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));

    canvas.drawPath(shieldPath, shieldFill);

    final innerShield = Path()
      ..moveTo(cx, cy - r * 0.80)
      ..lineTo(cx + r * 0.62, cy - r * 0.38)
      ..lineTo(cx + r * 0.55, cy + r * 0.36)
      ..lineTo(cx, cy + r * 0.75)
      ..lineTo(cx - r * 0.55, cy + r * 0.36)
      ..lineTo(cx - r * 0.62, cy - r * 0.38)
      ..close();

    canvas.drawPath(
      innerShield,
      Paint()..color = const Color(0xFF18161A),
    );
  }

  @override
  bool shouldRepaint(covariant _WingedCrestPainter oldDelegate) =>
      oldDelegate.isColored != isColored || oldDelegate.accent != accent;
}

/// Full-Screen 3D Luxury Badge Showcase Page (opened when tapping any badge).
class BadgeDetailScreen extends ConsumerWidget {
  const BadgeDetailScreen({
    super.key,
    required this.badge,
  });

  final HonorBadge badge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final custom = ref.watch(profileCustomizationProvider);
    final isEquipped = custom.equippedBadgeId == badge.id;
    final progress = badge.isUnlockedByDefault ? (badge.targetCount ?? 1) : 0;
    final target = badge.targetCount;

    return Scaffold(
      backgroundColor: const Color(0xFF1B1918),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Top golden spotlight glow & rays
          const CustomPaint(
            painter: _GoldenSpotlightPainter(),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Back Button Row
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),

                        // Floating 3D Full-Color Crest over Golden Pedestal
                        Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            // Glowing 3D Golden Pedestal
                            Padding(
                              padding: const EdgeInsets.only(top: 162),
                              child: _GoldenPedestal(),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 34),
                              child: Metallic3dBadgeCrest(
                                badge: badge,
                                size: 184,
                                isColored: true,
                                isAnimated: true,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        // Badge Title in Luxury Gold
                        Text(
                          badge.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFF3D078),
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.3,
                          ),
                        ),

                        if (badge.stars > 0) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              badge.stars,
                              (_) => const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 2),
                                child: Icon(
                                  Icons.star_rounded,
                                  color: Color(0xFFFBBF24),
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 12),

                        // Requirement Subtitle
                        Text(
                          badge.requirementText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 14,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        // Progress Bar & Target
                        if (target != null) ...[
                          const SizedBox(height: 24),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: (progress / target).clamp(0.0, 1.0),
                              minHeight: 7,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.14,
                              ),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFFE5B55C),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$progress',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '$target',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'প্রয়োজন: $target',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],

                        const SizedBox(height: 28),

                        // Ornamental Golden Divider
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80,
                              height: 1,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    const Color(0xFFE5B55C)
                                        .withValues(alpha: 0.55),
                                  ],
                                ),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Icon(
                                Icons.diamond_outlined,
                                color: Color(0xFFE5B55C),
                                size: 14,
                              ),
                            ),
                            Container(
                              width: 80,
                              height: 1,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color(0xFFE5B55C)
                                        .withValues(alpha: 0.55),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Tier Progression Row (1 or 3 silver crests with >> chevrons)
                        if (badge.tierCount > 1)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Metallic3dBadgeCrest(
                                badge: badge,
                                size: 78,
                                isColored: false,
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6),
                                child: Icon(
                                  Icons.keyboard_double_arrow_right_rounded,
                                  color: Color(0xFFE5B55C),
                                  size: 24,
                                ),
                              ),
                              Metallic3dBadgeCrest(
                                badge: badge,
                                size: 66,
                                isColored: false,
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6),
                                child: Icon(
                                  Icons.keyboard_double_arrow_right_rounded,
                                  color: Color(0xFFE5B55C),
                                  size: 24,
                                ),
                              ),
                              Metallic3dBadgeCrest(
                                badge: badge,
                                size: 66,
                                isColored: false,
                              ),
                            ],
                          )
                        else
                          Metallic3dBadgeCrest(
                            badge: badge,
                            size: 86,
                            isColored: false,
                          ),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),

                // Sticky Bottom Golden Equip Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: isEquipped
                          ? null
                          : () {
                              ref
                                  .read(profileCustomizationProvider.notifier)
                                  .equipBadge(badge.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${badge.title} — প্রোফাইলে যুক্ত হয়েছে!',
                                  ),
                                ),
                              );
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFE5B55C),
                        disabledBackgroundColor:
                            const Color(0xFFE5B55C).withValues(alpha: 0.35),
                        foregroundColor: const Color(0xFF2B1C06),
                        disabledForegroundColor: Colors.white70,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: Text(
                        isEquipped ? 'ব্যবহৃত হচ্ছে ✓' : 'ব্যাজ ব্যবহার করুন',
                        style: const TextStyle(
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

class _GoldenPedestal extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      height: 44,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFE096),
            Color(0xFFC88B38),
            Color(0xFF5A3912),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE5B55C).withValues(alpha: 0.45),
            blurRadius: 28,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 185,
          height: 22,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFFF0C2),
                Color(0xFFE5B55C),
                Color(0xFFFFF0C2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoldenSpotlightPainter extends CustomPainter {
  const _GoldenSpotlightPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bgRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final topGlow = RadialGradient(
      center: const Alignment(0, -0.58),
      radius: 0.85,
      colors: [
        const Color(0xFFD99B38).withValues(alpha: 0.34),
        const Color(0xFF6B4416).withValues(alpha: 0.14),
        Colors.transparent,
      ],
    );
    canvas.drawRect(bgRect, Paint()..shader = topGlow.createShader(bgRect));

    // Subtle golden diagonal light arcs
    final rayPaint = Paint()
      ..color = const Color(0xFFE5B55C).withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (var i = 0; i < 3; i++) {
      final path = Path()
        ..moveTo(-40, size.height * (0.28 + i * 0.05))
        ..quadraticBezierTo(
          size.width * 0.5,
          -40 + i * 24,
          size.width + 40,
          size.height * (0.28 + i * 0.05),
        );
      canvas.drawPath(path, rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
