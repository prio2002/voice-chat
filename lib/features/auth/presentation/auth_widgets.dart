import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/theme/app_colors.dart';

/// Shared light "aurora" palette for the welcome / sign-in / setup screens.
abstract final class AuthPalette {
  static const Color ink = Color(0xFF1B1533);
  static const Color muted = Color(0xFF8A86A3);
  static const Color field = Color(0xFFF4F2FB);
  static const Color line = Color(0xFFE6E2F4);
  static const LinearGradient cta = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF7C4DFF), Color(0xFFFF4D8D)],
  );
}

/// Soft pastel aurora background used behind every light auth screen.
class AuthBackdrop extends StatelessWidget {
  const AuthBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Stack(
        children: [
          Positioned(
            top: -120,
            left: -90,
            child: _blob(const Color(0xFFB9A6FF), 320),
          ),
          Positioned(
            top: 60,
            right: -140,
            child: _blob(const Color(0xFFFFB3D1), 300),
          ),
          Positioned(
            bottom: -140,
            left: -60,
            child: _blob(const Color(0xFFA5ECFF), 320),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }

  Widget _blob(Color color, double size) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

/// Fun Star app icon with a soft violet glow.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.26),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.26),
        child: Image.asset('assets/icons/app_icon.png', fit: BoxFit.cover),
      ),
    );
  }
}

/// Opens the 17-language picker; every screen rebuilds instantly on change.
void showAuthLanguagePicker(BuildContext context, WidgetRef ref) {
  final current = ref.read(appLanguageProvider);
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AuthPalette.line,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Language · ভাষা · भाषा · اللغة',
                  style: TextStyle(
                    color: AuthPalette.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: SupportedLanguages.all.length,
                  itemBuilder: (context, index) {
                    final lang = SupportedLanguages.all[index];
                    final selected = lang.code == current.code;
                    return ListTile(
                      title: Text(
                        lang.nativeName,
                        style: const TextStyle(
                          color: AuthPalette.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        '${lang.name} · ${lang.region}',
                        style: const TextStyle(
                          color: AuthPalette.muted,
                          fontSize: 12,
                        ),
                      ),
                      trailing: selected
                          ? const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primary,
                            )
                          : null,
                      onTap: () {
                        ref.read(appLanguageProvider.notifier).setLanguage(lang);
                        Navigator.of(sheetContext).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Pill-shaped "Language" button shown at the top-right of auth screens.
class AuthLanguageButton extends ConsumerWidget {
  const AuthLanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLanguageProvider);
    return Material(
      color: Colors.white.withValues(alpha: 0.75),
      shape: const StadiumBorder(
        side: BorderSide(color: AuthPalette.line),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => showAuthLanguagePicker(context, ref),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.language_rounded, size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                lang.nativeName,
                style: const TextStyle(
                  color: AuthPalette.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-width gradient call-to-action pill.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || isLoading;
    return Opacity(
      opacity: disabled ? 0.55 : 1,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: AuthPalette.cta,
          borderRadius: BorderRadius.circular(99),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(99),
            onTap: disabled ? null : onPressed,
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, color: Colors.white, size: 22),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded error banner for auth screens.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEFEF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFC9C9)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.error, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFFB42318),
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Light, explicit input decoration so fields look right regardless of app theme.
InputDecoration authFieldDecoration({String? hint, Widget? prefix}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: 1.4),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AuthPalette.muted),
    filled: true,
    fillColor: AuthPalette.field,
    prefixIcon: prefix,
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
    border: border(Colors.transparent),
    enabledBorder: border(Colors.transparent),
    focusedBorder: border(AppColors.primary),
  );
}

/// Brand-neutral social glyphs drawn with text/shapes (no third-party assets).
class SocialGlyph extends StatelessWidget {
  const SocialGlyph.google({super.key}) : _kind = _Kind.google;
  const SocialGlyph.facebook({super.key}) : _kind = _Kind.facebook;
  const SocialGlyph.x({super.key}) : _kind = _Kind.x;

  final _Kind _kind;

  @override
  Widget build(BuildContext context) {
    switch (_kind) {
      case _Kind.google:
        return ShaderMask(
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color(0xFFEA4335),
              Color(0xFFFBBC05),
              Color(0xFF34A853),
              Color(0xFF4285F4),
            ],
            stops: [0.0, 0.35, 0.65, 1.0],
          ).createShader(rect),
          child: const Text(
            'G',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
        );
      case _Kind.facebook:
        return Container(
          width: 26,
          height: 26,
          alignment: Alignment.bottomCenter,
          decoration: const BoxDecoration(
            color: Color(0xFF1877F2),
            shape: BoxShape.circle,
          ),
          child: const Text(
            'f',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              height: 1.0,
              fontWeight: FontWeight.w900,
            ),
          ),
        );
      case _Kind.x:
        return Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'X',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        );
    }
  }
}

enum _Kind { google, facebook, x }
