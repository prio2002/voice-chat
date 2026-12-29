import 'package:material_ui/material_ui.dart';

/// Design tokens for Fun Star's modern social audio palette.
abstract final class AppColors {
  // Surfaces (dark-first premium social audio theme)
  static const Color background = Color(0xFF0D0B1A);
  static const Color surface = Color(0xFF171429);
  static const Color surfaceElevated = Color(0xFF221E3A);
  static const Color border = Color(0xFF2F2A4D);

  // Brand accents
  static const Color primary = Color(0xFF7C4DFF);
  static const Color secondary = Color(0xFF00D4FF);
  static const Color accentPink = Color(0xFFFF4D8D);

  // Text
  static const Color textPrimary = Color(0xFFF8F7FF);
  static const Color textSecondary = Color(0xFFA9A4C7);
  static const Color textMuted = Color(0xFF736D94);

  // Semantic states
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Gradients
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, accentPink],
  );

  static const LinearGradient roomCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF261E4A), Color(0xFF18142E)],
  );

  static const LinearGradient liveBadgeGradient = LinearGradient(
    colors: [Color(0xFFFF4D8D), Color(0xFFFF7A59)],
  );
}
