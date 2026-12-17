import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/constants/app_assets.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

/// Modern HCI-enhanced Splash Screen with light white pattern background,
/// smooth logo entrance, real-time status feedback, and secure route determination.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoAnimController;
  late final AnimationController _textAnimController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _textFade;

  int _startupStage = 0;

  @override
  void initState() {
    super.initState();

    // 1. Logo scale & fade entrance
    _logoAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _logoScale = CurvedAnimation(
      parent: _logoAnimController,
      curve: Curves.easeOutBack,
    );
    _logoFade = CurvedAnimation(
      parent: _logoAnimController,
      curve: Curves.easeIn,
    );

    // 2. Text slide & fade entrance
    _textAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _textSlide =
        Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _textAnimController,
            curve: Curves.easeOutCubic,
          ),
        );
    _textFade = CurvedAnimation(
      parent: _textAnimController,
      curve: Curves.easeIn,
    );

    _startAnimations();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && MediaQuery.disableAnimationsOf(context)) {
        _logoAnimController.value = 1.0;
        _textAnimController.value = 1.0;
      }
      if (mounted) unawaited(_initializeAndNavigate());
    });
  }

  void _startAnimations() {
    _logoAnimController.forward().ignore();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _textAnimController.forward().ignore();
      }
    }).ignore();
  }

  @override
  void dispose() {
    _logoAnimController.dispose();
    _textAnimController.dispose();
    super.dispose();
  }

  Future<void> _initializeAndNavigate() async {
    final startTime = DateTime.now();

    // HCI System Status Step 1
    if (mounted) {
      setState(() => _startupStage = 1);
    }

    // Check stored user session status
    await ref.read(authControllerProvider.notifier).checkAuthStatus();
    final tokenStorage = ref.read(tokenStorageProvider);
    final onboardingDone = await tokenStorage.isOnboardingCompleted();

    // HCI System Status Step 2
    if (mounted) {
      setState(() => _startupStage = 2);
    }

    // Enforce minimum 1.8s splash duration for smooth branding transition
    final elapsed = DateTime.now().difference(startTime);
    if (elapsed < const Duration(milliseconds: 1800)) {
      await Future<void>.delayed(
        Duration(milliseconds: 1800 - elapsed.inMilliseconds),
      );
    }

    if (!mounted) return;

    final authState = ref.read(authControllerProvider);

    if (authState is Authenticated) {
      context.go('/home');
    } else if (!onboardingDone) {
      context.go('/onboarding');
    } else {
      context.go('/auth/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    final textColor = colorScheme.onSurface;
    final subtitleColor = colorScheme.onSurfaceVariant;

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient Canvas
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colorScheme.surface, colorScheme.surfaceContainerLow],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Geometric Pattern Painter
          Positioned.fill(
            child: CustomPaint(
              painter: _ClinicalPatternPainter(
                isDark: isDark,
                brandColor: vitality.brandPrimary,
              ),
            ),
          ),

          // Foreground Main Content Column
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),

                // Animated Clean Brand Emblem Logo
                Center(
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: FadeTransition(
                      opacity: _logoFade,
                      child: ExcludeSemantics(
                        child: AppAssets.logoWidget(isDark: isDark, height: 52),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: DesignTokens.space24),

                // Animated Title & Tagline
                SlideTransition(
                  position: _textSlide,
                  child: FadeTransition(
                    opacity: _textFade,
                    child: Column(
                      children: [
                        Text(
                          'HealthDastaan',
                          style: textTheme.displaySmall?.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space8),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignTokens.space24,
                          ),
                          child: Text(
                            context.l10n.splashSubtitle,
                            style: textTheme.bodySmall?.copyWith(
                              color: subtitleColor,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),

                // HCI Progress Spinner & System Status Message
                SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isDark ? vitality.brandCyan : vitality.brandPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: DesignTokens.space12),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    switch (_startupStage) {
                      1 => context.l10n.splashChecking,
                      2 => context.l10n.splashPreparing,
                      _ => context.l10n.splashInitializing,
                    },
                    key: ValueKey<String>(switch (_startupStage) {
                      1 => context.l10n.splashChecking,
                      2 => context.l10n.splashPreparing,
                      _ => context.l10n.splashInitializing,
                    }),
                    style: textTheme.labelSmall?.copyWith(
                      color: subtitleColor,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: DesignTokens.space48),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter rendering subtle geometric vitality circles and grid lines in background.
class _ClinicalPatternPainter extends CustomPainter {
  const _ClinicalPatternPainter({
    required this.isDark,
    required this.brandColor,
  });

  final bool isDark;
  final Color brandColor;

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.03)
          : brandColor.withValues(alpha: 0.04)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height * 0.42);

    for (var r = 60.0; r <= 360.0; r += 60.0) {
      canvas.drawCircle(center, r, ringPaint);
    }

    final gridPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.02)
          : brandColor.withValues(alpha: 0.03)
      ..strokeWidth = 0.8;

    const step = 40.0;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ClinicalPatternPainter oldDelegate) {
    return oldDelegate.isDark != isDark || oldDelegate.brandColor != brandColor;
  }
}
