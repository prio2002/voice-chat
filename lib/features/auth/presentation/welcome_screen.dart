import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/auth_repository.dart';
import 'auth_providers.dart';
import 'auth_widgets.dart';

/// First screen after the splash: social, phone, email and quick registration.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(authControllerProvider.notifier).clearMessages();
    });
  }

  Future<void> _social(SocialProvider provider) async {
    await ref.read(authControllerProvider.notifier).signInWithSocial(provider);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final auth = ref.watch(authControllerProvider);

    // A returning OAuth session (or any sign-in) goes straight to Home.
    ref.listen(authControllerProvider.select((s) => s.user), (prev, next) {
      if (next != null && mounted) context.go(AppRoutes.home);
    });

    final error = auth.errorMessage == null
        ? null
        : (auth.errorMessage == AuthController.notConfiguredCode
            ? strings.t('not_configured')
            : auth.errorMessage);

    return Directionality(
      textDirection: strings.textDirection,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: AuthBackdrop(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 28,
                      maxWidth: 460,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: AuthLanguageButton(),
                            ),
                            const SizedBox(height: 18),
                            const Center(child: BrandMark(size: 104)),
                            const SizedBox(height: 18),
                            Center(
                              child: ShaderMask(
                                shaderCallback: (rect) =>
                                    AuthPalette.cta.createShader(rect),
                                child: Text(
                                  AppConfig.appName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              strings.t('tagline'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AuthPalette.muted,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 28),
                            if (error != null) ...[
                              AuthErrorBanner(message: error),
                              const SizedBox(height: 12),
                            ],
                            AuthPrimaryButton(
                              label: strings.t('quick_reg'),
                              icon: Icons.bolt_rounded,
                              isLoading: auth.isLoading,
                              onPressed: () => context.push(AppRoutes.setup),
                            ),
                            const SizedBox(height: 12),
                            _SocialPill(
                              glyph: const Icon(
                                Icons.phone_iphone_rounded,
                                color: AppColors.primary,
                                size: 26,
                              ),
                              label: strings.t('phone_number'),
                              onTap: () => context.push(AppRoutes.phoneLogin),
                            ),
                            const SizedBox(height: 12),
                            _SocialPill(
                              glyph: const SocialGlyph.google(),
                              label: strings
                                  .t('continue_with')
                                  .replaceAll('{p}', 'Google'),
                              onTap: () => _social(SocialProvider.google),
                            ),
                            const SizedBox(height: 12),
                            _SocialPill(
                              glyph: const SocialGlyph.facebook(),
                              label: strings
                                  .t('continue_with')
                                  .replaceAll('{p}', 'Facebook'),
                              onTap: () => _social(SocialProvider.facebook),
                            ),
                            const SizedBox(height: 12),
                            _SocialPill(
                              glyph: const SocialGlyph.x(),
                              label: strings
                                  .t('continue_with')
                                  .replaceAll('{p}', 'X'),
                              onTap: () => _social(SocialProvider.twitter),
                            ),
                            const SizedBox(height: 18),
                            Center(
                              child: TextButton.icon(
                                onPressed: () =>
                                    context.push(AppRoutes.emailLogin),
                                icon: const Icon(
                                  Icons.alternate_email_rounded,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                label: Text(
                                  strings.t('email_login'),
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              strings.t('terms'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AuthPalette.muted,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialPill extends StatelessWidget {
  const _SocialPill({
    required this.glyph,
    required this.label,
    required this.onTap,
  });

  final Widget glyph;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      elevation: 0,
      shape: const StadiumBorder(side: BorderSide(color: AuthPalette.line, width: 1.3)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              const SizedBox(width: 22),
              SizedBox(width: 30, child: Center(child: glyph)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AuthPalette.ink,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 52),
            ],
          ),
        ),
      ),
    );
  }
}
