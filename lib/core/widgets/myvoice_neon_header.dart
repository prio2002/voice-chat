import 'package:material_ui/material_ui.dart';

/// Dark Emerald-Teal Aurora Header with Luminous Gold Icons & Smile Arc
/// matching the exact Fun Star luxury Home reference design.
class MyVoiceNeonHeader extends StatelessWidget {
  const MyVoiceNeonHeader({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
    this.leadingIcon,
    this.leadingTooltip,
    this.onLeadingTap,
    this.trailingIcon,
    this.trailingTooltip,
    this.onTrailingTap,
    this.bottomChild,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final IconData? leadingIcon;
  final String? leadingTooltip;
  final VoidCallback? onLeadingTap;
  final IconData? trailingIcon;
  final String? trailingTooltip;
  final VoidCallback? onTrailingTap;
  final Widget? bottomChild;

  static const Color _goldBright = Color(0xFFFFDE4A);
  static const Color _goldGlow = Color(0xFFF5B82E);

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final hasBottom = bottomChild != null;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF063D3B), Color(0xFF04222B), Color(0xFF031520)],
          stops: [0.0, 0.48, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Glowing diagonal emerald-cyan aurora silk ribbon across the top
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _HeaderAuroraPainter()),
            ),
          ),

          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Navigation Bar
              Padding(
                padding: EdgeInsets.only(
                  top: topPadding + 10,
                  left: 14,
                  right: 14,
                  bottom: hasBottom ? 10 : 12,
                ),
                child: Row(
                  children: [
                    // Leading icon (Glowing golden house outline)
                    if (leadingIcon != null)
                      Tooltip(
                        message: leadingTooltip ?? '',
                        child: InkWell(
                          onTap: onLeadingTap,
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Center(
                              child: leadingIcon == Icons.add_home_work_rounded
                                  ? const _OutlinedRoomHouseIcon()
                                  : Icon(
                                      leadingIcon,
                                      color: _goldBright,
                                      size: 26,
                                      shadows: const [
                                        Shadow(
                                          color: _goldGlow,
                                          blurRadius: 12,
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 40),

                    // Centered Tab Strip (Mine | Popular) with curved golden smile arc
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: List.generate(tabs.length, (i) {
                              final active = selectedIndex == i;
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => onTabSelected(i),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AnimatedDefaultTextStyle(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        style: TextStyle(
                                          color: active
                                              ? Colors.white
                                              : Colors.white.withValues(
                                                  alpha: 0.82,
                                                ),
                                          fontSize: active ? 22 : 18,
                                          fontWeight: active
                                              ? FontWeight.w900
                                              : FontWeight.w700,
                                          letterSpacing: 0.2,
                                        ),
                                        child: Text(tabs[i]),
                                      ),
                                      const SizedBox(height: 3),
                                      SizedBox(
                                        height: 7,
                                        width: 28,
                                        child: active
                                            ? CustomPaint(
                                                painter: _SmileArcPainter(),
                                              )
                                            : null,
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

                    // Trailing Search Icon (glowing golden outline)
                    if (trailingIcon != null)
                      Tooltip(
                        message: trailingTooltip ?? '',
                        child: InkWell(
                          onTap: onTrailingTap,
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              trailingIcon,
                              color: _goldBright,
                              size: 29,
                              shadows: const [
                                Shadow(color: _goldGlow, blurRadius: 12),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 40),
                  ],
                ),
              ),

              ?bottomChild,
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderAuroraPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ribbon = Path()
      ..moveTo(0, size.height * 0.85)
      ..quadraticBezierTo(
        size.width * 0.42,
        size.height * 0.15,
        size.width,
        size.height * 0.05,
      )
      ..lineTo(size.width, size.height * 0.42)
      ..quadraticBezierTo(
        size.width * 0.55,
        size.height * 0.55,
        size.width * 0.12,
        size.height,
      )
      ..close();

    canvas.drawPath(
      ribbon,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            const Color(0xFF14F1C8).withValues(alpha: 0.34),
            const Color(0xFF0EA5A8).withValues(alpha: 0.16),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Glowing golden outlined house icon matching the luxury reference design.
class _OutlinedRoomHouseIcon extends StatelessWidget {
  const _OutlinedRoomHouseIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      height: 30,
      child: CustomPaint(painter: _RoomHousePainter()),
    );
  }
}

class _RoomHousePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final housePath = Path()
      ..moveTo(w * 0.14, h * 0.46)
      ..lineTo(w * 0.50, h * 0.13)
      ..lineTo(w * 0.86, h * 0.46)
      ..lineTo(w * 0.86, h * 0.78)
      ..quadraticBezierTo(w * 0.86, h * 0.89, w * 0.75, h * 0.89)
      ..lineTo(w * 0.25, h * 0.89)
      ..quadraticBezierTo(w * 0.14, h * 0.89, w * 0.14, h * 0.78)
      ..close();

    // Soft golden outer glow
    canvas.drawPath(
      housePath,
      Paint()
        ..color = const Color(0xFFF5B82E).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    final stroke = Paint()
      ..color = const Color(0xFFFFDE4A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(housePath, stroke);

    // Inner rounded door arch matching reference
    final doorPath = Path()
      ..moveTo(w * 0.38, h * 0.74)
      ..lineTo(w * 0.38, h * 0.57)
      ..quadraticBezierTo(w * 0.38, h * 0.48, w * 0.50, h * 0.48)
      ..quadraticBezierTo(w * 0.62, h * 0.48, w * 0.62, h * 0.57)
      ..lineTo(w * 0.62, h * 0.74);

    canvas.drawPath(doorPath, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Luminous golden curved smile arc below the active header tab.
class _SmileArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(2, 1.5)
      ..quadraticBezierTo(size.width / 2, size.height + 2, size.width - 2, 1.5);

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFF5B82E).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFDE4A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.1
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
