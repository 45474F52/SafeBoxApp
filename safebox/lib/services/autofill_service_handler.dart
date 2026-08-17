import 'package:flutter/services.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/services/api/data_handler.dart';
import 'package:safebox/services/auth/biometric_auth.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/security/legacy/secure_key_manager.dart';

abstract final class AutofillServiceHandler {
  static const _channel = MethodChannel('com.safebox.autofill/methods');
  static late final BiometricAuth _auth;

  static void register(AppLocalizations strings) {
    _auth = BiometricAuth(strings);
    _channel.setMethodCallHandler(_handleMethod);
  }

  static Future<dynamic> _handleMethod(MethodCall call) async {
    switch (call.method) {
      case 'autofill.lookup':
        return _handleLookup(call.arguments);
      case 'autofill.is_unlocked':
        return SecureKeyManager.getCurrentKey() != null;
      case 'autofill.request_biometric_unlock':
        return _handleBiometricUnlock();
      default:
        throw PlatformException(
          code: 'not_implemented',
          message: 'Method ${call.method} not implemented',
        );
    }
  }

  static Future<List<Map<String, dynamic>>?> _handleLookup(dynamic args) async {
    try {
      final domain = args['domain'] as String?;
      if (domain == null) {
        return null;
      }

      final key = SecureKeyManager.getCurrentKey();
      if (key == null) {
        return null;
      }
  
      return (await DataHandler.getPasswordsForDomain(domain, key))
        .cast<Map<String, dynamic>>();
    } catch (e) {
      AppLogger.error('[Autofill] Lookup error: $e');
      return null;
    }
  }

  static Future<bool> _handleBiometricUnlock() async {
    try {
      if (!await SecureKeyManager.isBiometricsAvailable() || !await _auth.isBiometricsAvailable()) {
        AppLogger.debug('[Autofill] Biometrics not available');
        return false;
      }

      final authenticated = await _auth.authenticate();
      
      if (!authenticated) {
        AppLogger.debug('[Autofill] Biometric auth cancelled/failed');
        return false;
      }

      final success = await SecureKeyManager.loginWithBiometrics();
      
      if (success == false) {
        AppLogger.debug('[Autofill] loginWithBiometrics returned false. Last Error:\n${AppLogger.lastError}');
        return false;
      }

      AppLogger.debug('[Autofill] Vault unlocked via biometric');
      return true;
    } catch (e) {
      AppLogger.error('[Autofill] Exception: $e');
      return false;
    }
  }
}