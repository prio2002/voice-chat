import 'package:material_ui/material_ui.dart';

/// Fresh Mint-Teal Gradient Header matching the exact Fun Star reference design:
/// - Smooth emerald-mint to soft white-mint gradient backdrop
/// - Clean white outlined leading room icon & trailing search icon
/// - Bold white active tab with signature curved white smile-arc underline
/// - Optional [bottomChild] so HomeScreen's promo banner sits seamlessly on the
///   fading mint-teal gradient.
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

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final hasBottom = bottomChild != null;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomCenter,
          colors: hasBottom
              ? const [
                  Color(0xFF14C9A5),
                  Color(0xFF28DFB7),
                  Color(0xFF8EF0DA),
                  Color(0xFFF4F6FA),
                ]
              : const [
                  Color(0xFF14C9A5),
                  Color(0xFF25DBB4),
                  Color(0xFF56E6C6),
                ],
          stops: hasBottom
              ? const [0.0, 0.34, 0.66, 1.0]
              : const [0.0, 0.62, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Subtle diagonal glossy mint sheen matching the reference top-right highlight
          Positioned(
            right: -40,
            top: -20,
            child: IgnorePointer(
              child: Container(
                width: 220,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.20),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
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
                  bottom: hasBottom ? 12 : 14,
                ),
                child: Row(
                  children: [
                    // Leading icon (House with audio bars / action)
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
                                      color: Colors.white,
                                      size: 26,
                                    ),
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 40),

                    // Centered Tab Strip (Mine | Popular) with curved white smile arc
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
                                        duration:
                                            const Duration(milliseconds: 200),
                                        style: TextStyle(
                                          color: active
                                              ? Colors.white
                                              : Colors.white
                                                  .withValues(alpha: 0.78),
                                          fontSize: active ? 22 : 18,
                                          fontWeight: active
                                              ? FontWeight.w900
                                              : FontWeight.w600,
                                          letterSpacing: 0.2,
                                        ),
                                        child: Text(tabs[i]),
                                      ),
                                      const SizedBox(height: 3),
                                      SizedBox(
                                        height: 7,
                                        width: 22,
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

                    // Trailing Search Icon (clean pure white outline)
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
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 40),
                  ],
                ),
              ),

              // Optional seamless promo section sitting over the fading mint gradient
              ?bottomChild,
            ],
          ),
        ],
      ),
    );
  }
}

/// Clean white outlined house icon with 3 vertical audio bars inside (matching reference).
class _OutlinedRoomHouseIcon extends StatelessWidget {
  const _OutlinedRoomHouseIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: CustomPaint(
        painter: _RoomHousePainter(),
      ),
    );
  }
}

class _RoomHousePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Rounded house outline
    final path = Path()
      ..moveTo(w * 0.14, h * 0.46)
      ..lineTo(w * 0.50, h * 0.14)
      ..lineTo(w * 0.86, h * 0.46)
      ..lineTo(w * 0.86, h * 0.78)
      ..quadraticBezierTo(w * 0.86, h * 0.88, w * 0.75, h * 0.88)
      ..lineTo(w * 0.25, h * 0.88)
      ..quadraticBezierTo(w * 0.14, h * 0.88, w * 0.14, h * 0.78)
      ..close();

    canvas.drawPath(path, stroke);

    // 3 mini audio equalizer bars inside the house
    canvas.drawLine(
      Offset(w * 0.36, h * 0.68),
      Offset(w * 0.36, h * 0.58),
      stroke,
    );
    canvas.drawLine(
      Offset(w * 0.50, h * 0.68),
      Offset(w * 0.50, h * 0.46),
      stroke,
    );
    canvas.drawLine(
      Offset(w * 0.64, h * 0.68),
      Offset(w * 0.64, h * 0.56),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cute curved white smile arc below the active header tab.
class _SmileArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(2, 1.5)
      ..quadraticBezierTo(size.width / 2, size.height + 1.5, size.width - 2, 1.5);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
