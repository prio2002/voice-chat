import 'package:material_ui/material_ui.dart';

/// Custom Neon Concert Wave Header matching the user's signature Fun Star design:
/// Crowned-headphone concert backdrop, glowing magenta→cyan wave rim,
/// ringed circular action buttons, and glowing pill active tab indicator.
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

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return CustomPaint(
      foregroundPainter: _NeonWaveBorderPainter(),
      child: ClipPath(
        clipper: _NeonWaveClipper(),
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0xFF0E0829),
          ),
          child: Stack(
            children: [
              // Crowned-Headphone Concert Backdrop
              Positioned.fill(
                child: Image.asset(
                  'assets/images/ui/header_backdrop.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
              // Smooth lower cosmic dark fade so tabs pop with high contrast
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF0E0829).withValues(alpha: 0.12),
                        const Color(0xFF0E0829).withValues(alpha: 0.58),
                        const Color(0xFF100A2E).withValues(alpha: 0.94),
                      ],
                      stops: const [0.0, 0.52, 1.0],
                    ),
                  ),
                ),
              ),

              // Interactive Header Bar
              Padding(
                padding: EdgeInsets.only(
                  top: topPadding + 42,
                  left: 14,
                  right: 14,
                  bottom: 24,
                ),
                child: Row(
                  children: [
                    if (leadingIcon != null)
                      Tooltip(
                        message: leadingTooltip ?? '',
                        child: InkWell(
                          onTap: onLeadingTap,
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 44,
                            height: 44,
                            padding: const EdgeInsets.all(2.2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFFFF2DF7),
                                  Color(0xFF3B82F6),
                                  Color(0xFF00F0FF),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF2DF7)
                                      .withValues(alpha: 0.45),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Color(0xFF181042),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                leadingIcon,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 8),

                    // Centered Tab Strip with Dividers + Glowing Active Pill
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(tabs.length, (i) {
                              final active = selectedIndex == i;
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (i > 0 && !active && selectedIndex != i - 1)
                                    Container(
                                      width: 1,
                                      height: 18,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      color: Colors.white24,
                                    ),
                                  InkWell(
                                    onTap: () => onTabSelected(i),
                                    borderRadius: BorderRadius.circular(999),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 220),
                                          curve: Curves.easeOutCubic,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: active ? 16 : 10,
                                            vertical: active ? 8 : 6,
                                          ),
                                          decoration: active
                                              ? BoxDecoration(
                                                  gradient:
                                                      const LinearGradient(
                                                    begin: Alignment.centerLeft,
                                                    end: Alignment.centerRight,
                                                    colors: [
                                                      Color(0xFFCC2BFF),
                                                      Color(0xFF2563EB),
                                                      Color(0xFF00D4FF),
                                                    ],
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    999,
                                                  ),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: const Color(
                                                        0xFF00D4FF,
                                                      ).withValues(alpha: 0.45),
                                                      blurRadius: 12,
                                                    ),
                                                  ],
                                                )
                                              : null,
                                          child: Text(
                                            tabs[i],
                                            style: TextStyle(
                                              color: active
                                                  ? Colors.white
                                                  : Colors.white
                                                      .withValues(alpha: 0.85),
                                              fontSize: active ? 16 : 15,
                                              fontWeight: active
                                                  ? FontWeight.w800
                                                  : FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        if (active)
                                          Container(
                                            margin:
                                                const EdgeInsets.only(top: 3),
                                            width: 24,
                                            height: 3.5,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(99),
                                              boxShadow: const [
                                                BoxShadow(
                                                  color: Color(0xFF00F0FF),
                                                  blurRadius: 6,
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
                    ),

                    if (trailingIcon != null)
                      Tooltip(
                        message: trailingTooltip ?? '',
                        child: InkWell(
                          onTap: onTrailingTap,
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.22),
                              ),
                            ),
                            child: Icon(
                              trailingIcon,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 8),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NeonWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - 14)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height - 2,
        size.width * 0.52,
        size.height - 10,
      )
      ..quadraticBezierTo(
        size.width * 0.80,
        size.height - 18,
        size.width,
        size.height - 6,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _NeonWaveBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height - 14)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height - 2,
        size.width * 0.52,
        size.height - 10,
      )
      ..quadraticBezierTo(
        size.width * 0.80,
        size.height - 18,
        size.width,
        size.height - 6,
      );

    final glowPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFF2DF7), Color(0xFF7C4DFF), Color(0xFF00F0FF)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final linePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFF2DF7), Color(0xFF7C4DFF), Color(0xFF00F0FF)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
