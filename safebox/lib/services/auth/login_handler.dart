import 'dart:io';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/crypto/vault_generation.dart';
import 'package:safebox/app/settings/app_settings.dart';
import 'package:safebox/services/auth/auth_manager.dart';
import 'package:safebox/services/auth/biometric_auth.dart';
import 'package:safebox/services/auth/login_attempt_manager.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/core/logging/app_logger.dart';

class LoginHandler {
  static const autofillChannel = MethodChannel('safebox/autofill_bridge');

  final BuildContext context;
  final AppLocalizations strings;
  final BiometricAuth? biometricAuth;
  final Function(encrypt.Key) onSuccess;
  final VoidCallback? onFailure;
  final void Function(int remainingSeconds)? onLockout;
  final Function(bool)? onLoadingChanged;
  
  bool _isLoading = false;
  
  LoginHandler({
    required this.context,
    required this.strings,
    this.biometricAuth,
    required this.onSuccess,
    this.onFailure,
    this.onLockout,
    this.onLoadingChanged,
  });
  
  bool get isLoading => _isLoading;
  
  Future<bool> canAttempt() async {
    final remaining = await LoginAttemptManager.getRemainingLockoutSeconds();

    if (remaining > 0) {
      onLockout?.call(remaining);
      return false;
    }

    return true;
  }

  Future<void> _notifyAutofillService(encrypt.Key key) async {
    if (!Platform.isAndroid) return;
    
    final generationId = await VaultGeneration.id();
    if (generationId == null) {
      throw ArgumentError.notNull('generationId');
    }

    await autofillChannel.invokeMethod('saveMasterKey', {
      'key': key.bytes,
      'generationId': generationId,
    });
  }

  Future<void> _notifyAutofillServiceAboutLock() async {
    await autofillChannel.invokeMethod('clearMasterKey');
  }
  
  Future<void> loginWithPassword(String password) async {
    if (!await canAttempt()) return;
    if (password.isEmpty) return;
    
    _setLoading(true);
    
    try {
      final result = await AuthManager.loginWithMasterPassword(password);
      
      if (result.isSuccess && result.key != null) {
        await LoginAttemptManager.resetAttempts();
        await _notifyAutofillService(result.key!);
        onSuccess(result.key!);
      } else {
        await _notifyAutofillServiceAboutLock();
        await _handleFailure();
      }
    } catch (e) {
      _showError(e);
    } finally {
      _setLoading(false);
    }
  }
  
  Future<void> loginWithBiometrics() async {
    if (biometricAuth == null) return;
    if (!await canAttempt()) return;
    
    _setLoading(true);
    
    try {
      final key = await AuthManager.loginWithBiometrics(biometricAuth!);
      
      if (key != null) {
        await LoginAttemptManager.resetAttempts();
        await _notifyAutofillService(key);
        onSuccess(key);
      } else {
        await _notifyAutofillServiceAboutLock();
        await _handleFailure();
      }
    } catch (e) {
      AppLogger.error('Getting error: $e');
      _showError(e);
    } finally {
      _setLoading(false);
    }
  }
  
  Future<void> checkAndAutoBiometrics(Function(bool) onAvailabilityChanged) async {
    if (biometricAuth == null) return;
    
    try {
      if (AppSettings.biometricsEnabled.cached) {
        final isAvailable = await biometricAuth!.isBiometricsAvailable();
        onAvailabilityChanged(isAvailable);
      }
    } on MissingPluginException {
      await AppSettings.biometricsEnabled.set(false);
      _showWarning(strings.biometricsPluginNotSupportedWarning);
    } catch (e) {
      _showError(e);
    }
  }
  
  Future<void> _handleFailure() async {
    await LoginAttemptManager.incrementAttempts();

    final remaining =
        await LoginAttemptManager.getRemainingLockoutSeconds();

    if (remaining > 0) {
      onLockout?.call(remaining);
    } else {
      onFailure?.call();
    }
  }
  
  void _setLoading(bool loading) {
    _isLoading = loading;
    onLoadingChanged?.call(loading);
  }
  
  void _showError(dynamic error) {
    if (context.mounted) {
      SnackBarProvider.showError(context, error);
    }
  }
  
  void _showWarning(String message) {
    if (context.mounted) {
      SnackBarProvider.showWarning(context, message);
    }
  }
}