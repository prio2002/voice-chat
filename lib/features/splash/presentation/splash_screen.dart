import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../auth/presentation/auth_providers.dart';

/// Animated brand splash screen that checks for a persisted login session.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({
    super.key,
    this.autoNavigate = true,
  });

  /// Allows disabling auto-navigation during isolated widget tests.
  final bool autoNavigate;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  Timer? _navigationTimer;
  bool _minSplashElapsed = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    if (widget.autoNavigate) {
      _navigationTimer = Timer(const Duration(milliseconds: 1400), () {
        _minSplashElapsed = true;
        _tryNavigateNext();
      });
    }
  }

  void _tryNavigateNext({bool force = false}) {
    if (!mounted || _hasNavigated) return;
    final authState = ref.read(authControllerProvider);
    if (authState.isInitializing) return;
    if (!force && !_minSplashElapsed) return;
    _hasNavigated = true;
    if (authState.isAuthenticated) {
      context.go(AppRoutes.home);
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final authState = ref.watch(authControllerProvider);
    final strings = ref.watch(appStringsProvider);

    if (widget.autoNavigate) {
      ref.listen<AuthState>(authControllerProvider, (previous, next) {
        if (!next.isInitializing && _minSplashElapsed) {
          _tryNavigateNext();
        }
      });
    }

    return Directionality(
      textDirection: strings.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Clean Royal Amethyst & Gold gradient backdrop (zero demo photos)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF14082E),
                    Color(0xFF2E1065),
                    Color(0xFF5B21B6),
                    Color(0xFF0E0720),
                  ],
                  stops: [0.0, 0.35, 0.72, 1.0],
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      children: [
                        const Spacer(flex: 3),
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            final glow = 20.0 + (_pulseController.value * 22.0);
                            final scale = 0.97 + (_pulseController.value * 0.05);
                            return Transform.scale(
                              scale: scale,
                              child: Container(
                                width: 118,
                                height: 118,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(32),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withValues(alpha: 0.55),
                                      blurRadius: glow,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(32),
                                  child: Image.asset(
                                    'assets/icons/app_icon.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 22),
                        Text(
                          AppConfig.appName,
                          style: textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          strings.t('tagline'),
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(flex: 4),
                        GradientButton(
                          label: strings.t('get_started'),
                          icon: Icons.arrow_forward_rounded,
                          isLoading: authState.isInitializing,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7C4DFF), Color(0xFFFF4D8D)],
                          ),
                          onPressed: () {
                            _navigationTimer?.cancel();
                            _tryNavigateNext(force: true);
                          },
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Android • iOS • Web',
                          style: textTheme.labelMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
