import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:safebox/screen/login_widget.dart';
import 'package:safebox/services/recover/digital_legacy_service.dart';
import 'package:safebox/services/reset_service.dart';
import 'package:safebox/services/security/secure_key_manager.dart';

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
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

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

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );

    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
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

    await Future.delayed(const Duration(seconds: 3));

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
        transitionDuration: const Duration(milliseconds: 2000),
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
    return FadeTransition(
      opacity: _fadeOutController.drive(Tween<double>(begin: 1.0, end: 0.0)),
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.deepPurple.shade800,
                Colors.deepPurple.shade600,
                Colors.purple.shade500,
              ],
            ),
          ),
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _scaleAnimation.value,
                        child: Transform.rotate(
                          angle: _rotationAnimation.value * 2 * 3.14159,
                          child: child,
                        ),
                      );
                    },
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(76),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.lock_outline,
                        size: 60,
                        color: Colors.deepPurple.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Название с Shimmer эффектом
                  ShimmerWidget(
                    child: Text(
                      'SafeBox',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Индикатор загрузки
                  const SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 16),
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
            fontSize: 14,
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