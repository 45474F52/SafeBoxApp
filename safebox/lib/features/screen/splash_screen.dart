import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:safebox/app/settings/app_settings.dart';
import 'package:safebox/app/theme/accent_color.dart';
import 'package:safebox/features/screen/login_widget.dart';
import 'package:safebox/services/recover/digital_legacy_service.dart';
import 'package:safebox/services/reset_service.dart';
import 'package:safebox/core/security/secure_key_manager.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  late AnimationController _animationController;
  late AnimationController _fadeOutController;
  late Animation<double> _fadeAnimation;

  bool _hasMasterPassword = false;
  bool _isEmergencyModeActive = false;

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
    ResetService.clearResetFlag();

    final results = await Future.wait([
      SecureKeyManager.hasMasterPassword(),
      DigitalLegacyService.isEmergencyModeActive(),
    ]);
    
    _hasMasterPassword = results.first;
    _isEmergencyModeActive = results.last;

    await Future.delayed(const Duration(seconds: 3)); // TODO: splash timeout

    if (!mounted) return;

    await _navigateToLogin();
  }

  Future<void> _navigateToLogin() async {
    await _fadeOutController.forward();

    if (!mounted) {
      return;
    }

    await Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) {
          return LoginWidget(
            hasMasterPassword: _hasMasterPassword,
            isEmergencyModeActive: _isEmergencyModeActive,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.5),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic
                ),
              ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(seconds: 2),
      ),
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
    final dark = hsl.withLightness((hsl.lightness - 0.3).clamp(0.0, 1.0)).toColor();
    final light = hsl.withLightness((hsl.lightness + 0.2).clamp(0.0, 1.0)).toColor();

    return FadeTransition(
      opacity: _fadeOutController.drive(Tween<double>(begin: 1.0, end: 0.0)),
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                dark,
                accent,
                light,
              ],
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
                    child: Icon(
                      Icons.lock_outline,
                      size: 60.0,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 32.0),
                  // Название с Shimmer эффектом
                  ShimmerWidget(
                    child: Text(
                      'SafeBox',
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
        // Меняем текст в зависимости от прогресса анимации
        String text;
        if (_animationController.value < 0.33) {
          text = 'Initializing...';
        } else if (_animationController.value < 0.66) {
          text = 'Securing vault...';
        } else {
          text = 'Almost ready...';
        }
        
        return Text(
          text,
          style: TextStyle(
            color: Colors.white.withAlpha(178),
            fontSize: 14.0,
          ),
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
          colors: [
            Colors.white,
            Colors.white.withAlpha(76),
            Colors.white,
          ],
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