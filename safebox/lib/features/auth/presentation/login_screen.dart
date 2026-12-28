import 'dart:async';
import 'dart:io';

import 'package:local_auth_android/local_auth_android.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/biometrics_messages.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/biometrics_providers.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/data/platform/usb_key_service.dart';
import 'package:safebox/domain/entities/usb_key_info.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';
import 'package:safebox/features/auth/application/biometrics_login_controller.dart';
import 'package:safebox/features/auth/application/usb_key_controller.dart';
import 'package:safebox/features/auth/presentation/widgets/usb_pin_dialog.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';
import 'package:safebox/shared/widgets/lockout_timer.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _biometricsAttempted = false;
  String? _errorMessage;
  int? _remainingAttempts;
  Timer? _usbScanTimer;

  late final LockoutTimer _lockout = LockoutTimer(
    onTick: () {
      if (mounted) setState(() {});
    },
  );

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void dispose() {
    _lockout.dispose();
    _usbScanTimer?.cancel();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final service = ref.read(masterKeyServiceProvider);
    final hasMaster = await service.hasMasterPassword();
    if (!mounted) return;
    if (!hasMaster) {
      context.go('/create-master');
      return;
    }
    if (UsbKeyService.isSupported) {
      _usbScanTimer = Timer.periodic(const Duration(seconds: 3), (_) {
        if (mounted) ref.invalidate(usbKeyScanProvider);
      });
    }
    final Duration? remaining;
    try {
      remaining = await service.passwordLockoutRemaining();
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = context.l10n.loginError);
      return;
    }
    if (!mounted) return;
    if (remaining != null) {
      _lockout.start(remaining);
      return;
    }
    final available = await ref.read(biometricsLoginAvailableProvider.future);
    if (!mounted || !available || _biometricsAttempted) return;
    // Авто-промпт только на mobile; на Windows — явная кнопка Windows Hello.
    if (!PlatformExtensions.isMobile) return;
    await _unlockWithBiometrics();
  }

  Future<void> _unlockWithBiometrics() async {
    if (_isLoading || ref.read(biometricsLoginControllerProvider)) return;
    _biometricsAttempted = true;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final messages = Platform.isWindows
        ? null
        : AndroidAuthMessages(
            signInTitle: context.l10n.biometricSignInTitle,
            signInHint: '',
            cancelButton: context.l10n.biometricCancelButton,
          );
    final errorKey = await ref
        .read(biometricsLoginControllerProvider.notifier)
        .unlock(
          reason: Platform.isWindows
              ? context.l10n.windowsHelloPromptUnlock
              : context.l10n.biometricSignInHint,
          messages: messages,
        );
    if (!mounted) return;
    if (errorKey == null) {
      context.go('/vault/passwords');
      return;
    }
    setState(() => _isLoading = false);
    if (errorKey == 'biometricsCancelled') return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(biometricsMessage(context.l10n, errorKey))),
    );
  }

  Future<void> _unlockWithUsb(List<UsbKeyLocation> locations) async {
    if (_isLoading) return;
    final success = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => UsbPinDialog(locations: locations),
    );
    if (!mounted) return;
    if (success == true) {
      context.go('/vault/passwords');
      return;
    }
    ref.invalidate(usbKeyScanProvider);
    final remaining = await ref
        .read(masterKeyServiceProvider)
        .passwordLockoutRemaining();
    if (!mounted || remaining == null) return;
    _lockout.start(remaining);
  }

  Future<void> _onSubmit() async {
    if (_lockout.isActive) return;
    if (ref.read(usbLoginControllerProvider)) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final vaultKey = await ref
          .read(masterKeyServiceProvider)
          .unlockWithPassword(_passwordController.text);
      await ref.read(sessionControllerProvider.notifier).unlock(vaultKey);
      if (mounted) context.go('/vault/passwords');
    } on AuthException catch (e) {
      if (!mounted) return;
      _passwordController.clear();
      final retryAfter = e.retryAfter;
      if (retryAfter != null) {
        _lockout.start(retryAfter);
        setState(() {
          _isLoading = false;
          _remainingAttempts = null;
          _errorMessage = null;
        });
      } else {
        setState(() {
          _isLoading = false;
          _remainingAttempts = e.remainingAttempts;
          _errorMessage = e.message == AuthErrorCode.wrongPassword
              ? context.l10n.loginWrongPassword
              : context.l10n.loginError;
        });
        FocusScope.of(context).requestFocus();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = context.l10n.loginError;
      });
      _passwordController.clear();
      FocusScope.of(context).requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final biometricsAvailable =
        ref.watch(biometricsLoginAvailableProvider).value ?? false;
    final biometricKinds =
        ref.watch(biometricsKindsProvider).value ?? const <BiometricKind>{};
    final locked = _lockout.isActive;
    final attemptsLeft = _remainingAttempts;
    final usbBusy = ref.watch(usbLoginControllerProvider);
    final usbLocations =
        ref.watch(usbKeyScanProvider).value ?? const <UsbKeyLocation>[];
    final biometricsBusy = ref.watch(biometricsLoginControllerProvider);

    String? errorText = _errorMessage;
    if (locked) {
      errorText = context.l10n.loginLockedOut(
        formatLockoutRetry(context.l10n, _lockout.remaining),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: CenteredScrollLayout(
          maxWidth: 420,
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.appName,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                AppSecureField(
                  controller: _passwordController,
                  label: context.l10n.masterPassword,
                  onChanged: (_) {
                    if (_errorMessage != null) {
                      setState(() => _errorMessage = null);
                    }
                  },
                  errorText: errorText,
                  helperText:
                      !locked && attemptsLeft != null && attemptsLeft > 0
                      ? context.l10n.loginAttemptsLeft(attemptsLeft)
                      : null,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return context.l10n.fieldRequired;
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _onSubmit(),
                  textInputAction: TextInputAction.done,
                  enabled: !_isLoading && !locked,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isLoading || locked || usbBusy ? null : _onSubmit,
                  child: _isLoading && !biometricsBusy
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(context.l10n.login),
                ),
                if (biometricsAvailable) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _isLoading || biometricsBusy || usbBusy || locked
                        ? null
                        : _unlockWithBiometrics,
                    icon: biometricsBusy
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            Platform.isWindows
                                ? Icons.face_unlock_outlined
                                : biometricsIcon(biometricKinds),
                          ),
                    label: Text(
                      Platform.isWindows
                          ? context.l10n.loginWithWindowsHello
                          : biometricsLoginLabel(context.l10n, biometricKinds),
                    ),
                  ),
                ],
                if (usbLocations.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _isLoading || biometricsBusy || usbBusy || locked
                        ? null
                        : () => _unlockWithUsb(usbLocations),
                    icon: const Icon(Icons.usb),
                    label: Text(context.l10n.loginWithUsbKey),
                  ),
                ],
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    onPressed: () => context.push('/recovery/reset'),
                    child: Text(context.l10n.forgotPasswordBtnQuestion),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
