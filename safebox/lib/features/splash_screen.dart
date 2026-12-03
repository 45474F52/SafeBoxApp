import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/app/settings/app_settings.dart';
import 'package:safebox/app/theme/accent_color.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _fadeOutController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    FlutterNativeSplash.remove();
    _setupAnimations();
    _checkAndNavigate();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _fadeOutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _animationController.forward();
  }

  Future<void> _checkAndNavigate() async {
    // TODO: splash timeout
    final minDisplay = Future.delayed(const Duration(seconds: 3));

    bool hasVault = false;
    bool emergency = false;

    try {
      final results = await Future.wait([
        ref.read(masterKeyServiceProvider).hasMasterPassword(),
        ref.read(emergencyAccessRepositoryProvider).isEmergencyModeActive(),
        minDisplay,
      ]);

      hasVault = results[0] as bool;
      emergency = results[1] as bool;
    } catch (_) {
      try {
        hasVault = await ref.read(masterKeyServiceProvider).hasMasterPassword();
      } catch (_) {
        hasVault = false;
      }
    }

    if (!mounted) return;

    await _fadeOutController.forward();

    if (!mounted) return;

    context.go(
      emergency
          ? '/recovery/emergency'
          : (hasVault ? '/login' : '/create-master'),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _fadeOutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final savedColorId = AppSettings.accentColor.cached;
    final accent = AppAccentColor.fromId(savedColorId).color;

    final hsl = HSLColor.fromColor(accent);
    final dark = hsl
        .withLightness((hsl.lightness - 0.3).clamp(0.0, 1.0))
        .toColor();
    final light = hsl
        .withLightness((hsl.lightness + 0.2).clamp(0.0, 1.0))
        .toColor();

    return FadeTransition(
      opacity: _fadeOutController.drive(Tween<double>(begin: 1.0, end: 0.0)),
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [dark, accent, light],
            ),
          ),
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120.0,
                    height: 120.0,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(76),
                          blurRadius: 20.0,
                          spreadRadius: 5.0,
                        ),
                      ],
                    ),
                    child: Icon(Icons.lock_outline, size: 60.0, color: accent),
                  ),
                  const SizedBox(height: 32.0),
                  // Название с Shimmer эффектом
                  ShimmerWidget(
                    child: Text(
                      AppLocalizations.of(context).appName,
                      style: TextStyle(
                        fontSize: 36.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  // Индикатор загрузки
                  const SizedBox(
                    width: 40.0,
                    height: 40.0,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.0,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  // Меняющаяся подпись
                  _buildLoadingText(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingText() {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final l10n = AppLocalizations.of(context);
        // Меняем текст в зависимости от прогресса анимации
        String text;
        if (_animationController.value < 0.33) {
          text = l10n.splashInitializing;
        } else if (_animationController.value < 0.66) {
          text = l10n.splashSecuring;
        } else {
          text = l10n.splashAlmostReady;
        }

        return Text(
          text,
          style: TextStyle(color: Colors.white.withAlpha(178), fontSize: 14.0),
        );
      },
    );
  }
}

// Shimmer эффект для текста
class ShimmerWidget extends StatefulWidget {
  final Widget child;

  const ShimmerWidget({super.key, required this.child});

  @override
  State<ShimmerWidget> createState() => _ShimmerWidgetState();
}

class _ShimmerWidgetState extends State<ShimmerWidget>
    with TickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController.unbounded(vsync: this)
      ..repeat(min: -0.5, max: 1.5, period: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) {
        return LinearGradient(
          colors: [Colors.white, Colors.white.withAlpha(76), Colors.white],
          stops: const [0.0, 0.5, 1.0],
          begin: Alignment(
            -1.0 + _shimmerController.value * 2,
            -1.0 + _shimmerController.value * 2,
          ),
          end: Alignment(
            1.0 + _shimmerController.value * 2,
            1.0 + _shimmerController.value * 2,
          ),
        ).createShader(bounds);
      },
      child: widget.child,
    );
  }
}
