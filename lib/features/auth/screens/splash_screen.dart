import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/providers/app_settings_provider.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../providers/auth_provider.dart';
import '../providers/location_sync_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _glowController;
  late final AnimationController _dotsController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  Timer? _logoTimer;
  Timer? _navTimer;

  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _logoScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutCubic),
    );
    _logoOpacity = CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeOut,
    );

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _logoTimer = Timer(const Duration(milliseconds: 200), () {
      if (mounted) _logoController.forward();
    });

    _navTimer = Timer(const Duration(milliseconds: 2500), _goNext);
  }

  Future<void> _goNext() async {
    if (!mounted || _navigated) return;
    _navigated = true;

    // Wait for SharedPreferences + secure storage to finish hydrating
    // before deciding where to route. In practice both complete well
    // within the 2.5s splash animation, but the guard below keeps the
    // screen pinned if the disk is slow rather than flickering.
    while (mounted) {
      final settings = ref.read(appSettingsProvider);
      final auth = ref.read(authStateProvider);
      if (settings.hydrated && auth.hydrated) break;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    if (!mounted) return;

    final settings = ref.read(appSettingsProvider);
    final auth = ref.read(authStateProvider);

    if (auth.isAuthenticated) {
      // A token is in secure storage. Refresh the cached user — if the
      // token is still valid we land on home; if it was revoked on the
      // server, `loadCurrentUser()` returns false and the 401 interceptor
      // will have already cleared the session, so fall through to the
      // login flow below.
      final stillValid = await ref
          .read(authControllerProvider.notifier)
          .loadCurrentUser();
      if (!mounted) return;
      if (stillValid) {
        // Fire-and-forget: push the device's current coordinates to
        // PUT /auth/me/location so the home feed is centered on where
        // the user is right now. Never block navigation on this call.
        unawaited(
          ref.read(locationSyncProvider.notifier).syncOnAppOpen(),
        );
        context.go(AppRoutes.home);
        return;
      }
    }

    final target = settings.onboardingSeen
        ? AppRoutes.login
        : AppRoutes.onboarding;
    context.go(target);
  }

  @override
  void dispose() {
    _logoTimer?.cancel();
    _navTimer?.cancel();
    _logoController.dispose();
    _glowController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Stack(
        alignment: Alignment.center,
        children: [
          _BackgroundDots(),
          _Glow(animation: _glowController),
          Center(
            child: FadeTransition(
              opacity: _logoOpacity,
              child: ScaleTransition(
                scale: _logoScale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LogoMark(),
                    const SizedBox(height: AppSpacing.base),
                    Text(
                      l10n.appName,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w700,
                        fontSize: 40,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.appTagline,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w400,
                        fontSize: 14,
                        letterSpacing: 0.5,
                        color: const Color(0xA6FFFFFF),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: 100,
            child: _LoadingDots(animation: _dotsController),
          ),
          PositionedDirectional(
            bottom: 40,
            child: Text(
              l10n.appVersionLabel('1.0.0'),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: Color(0x4DFFFFFF),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final Animation<double> animation;
  const _Glow({required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        final opacity = 0.5 + (0.3 * t);
        final scale = 1.0 + (0.1 * t);
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity,
            child: Container(
              width: 300,
              height: 300,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0x6614A76C),
                    Color(0x0014A76C),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BackgroundDots extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Opacity(
        opacity: 0.07,
        child: CustomPaint(painter: _DotsPainter()),
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    final rand = math.Random(7);
    for (var i = 0; i < 40; i++) {
      final dx = rand.nextDouble() * size.width;
      final dy = rand.nextDouble() * size.height;
      final r = 1.5 + rand.nextDouble() * 2.5;
      canvas.drawCircle(Offset(dx, dy), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LogoMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: const Icon(
        LucideIcons.wrench,
        size: 52,
        color: Colors.white,
      ),
    );
  }
}

class _LoadingDots extends StatelessWidget {
  final Animation<double> animation;
  const _LoadingDots({required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final phase = (animation.value + (i * 0.2)) % 1.0;
            final scale = phase < 0.4
                ? 1.0 + (phase / 0.4) * 0.5
                : phase < 0.5
                    ? 1.5 - ((phase - 0.4) / 0.1) * 0.5
                    : 1.0;
            final opacity = 0.4 + (i * 0.2);
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: opacity),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
