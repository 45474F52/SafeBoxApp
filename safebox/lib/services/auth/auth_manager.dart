import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:safebox/models/login_result.dart';
import 'package:safebox/services/auth/biometric_auth.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/services/recover/digital_legacy_service.dart';
import 'package:safebox/core/security/legacy/secure_key_manager.dart';

abstract final class AuthManager {
  
  /// Вход по мастер-паролю
  static Future<LoginResult> loginWithMasterPassword(String password) async {
    try {
      if (!await SecureKeyManager.hasMasterPassword()) {
        await SecureKeyManager.setupMasterPassword(password);
        final key = SecureKeyManager.getCurrentKey();
        await DigitalLegacyService.updateLastActivity();
        return LoginResult.success(key!);
      } else {
        final success = await SecureKeyManager.loginWithPassword(password);
        if (success) {
          final key = SecureKeyManager.getCurrentKey();
          if (key == null) {
            return LoginResult.failed('Load encrypted key error');
          }
          await DigitalLegacyService.updateLastActivity();
          return LoginResult.success(key);
        }
        return LoginResult.failed('Invalid master-password');
      }
    } catch (e) {
      return LoginResult.failed('Login error: $e');
    }
  }

  /// Вход по биометрии
  static Future<encrypt.Key?> loginWithBiometrics(BiometricAuth provider) async {
    try {
      if (!await SecureKeyManager.isBiometricsAvailable()) {
        AppLogger.debug('Biometrcis is not available. Return null key');
        return null;
      }
      
      final authenticated = await provider.authenticate();
      if (!authenticated) {
        AppLogger.debug('Authenticated by provider failture. Return null key');
        return null;
      }
      
      final key = await SecureKeyManager.readStoredKey();
      if (key == null) {
        AppLogger.debug('Key stored in FlutterSecureStorage is null. Return null key');
        return null;
      }
      
      final isValid = await SecureKeyManager.validateKey(key);
      if (!isValid) {
        AppLogger.debug('Key is not valid. Return null key');
        return null;
      }
      
      await SecureKeyManager.saveKeyToMemory(key);
      await DigitalLegacyService.updateLastActivity();
      
      return key;
    } catch (e) {
      AppLogger.error('Exception in loginWithBiometrics: $e');
      return null;
    }
  }

  static Future<bool> hasMasterPassword() async {
    return await SecureKeyManager.hasMasterPassword();
  }

  static Future<bool> isBiometricsAvailable() async {
    return await SecureKeyManager.isBiometricsAvailable();
  }

  static Future<bool> setupBiometrics() async {
    final currentKey = SecureKeyManager.getCurrentKey();
    if (currentKey == null) return false;
    
    return await SecureKeyManager.setupBiometrics();
  }

  static Future<void> removeBiometrics() async {
    await SecureKeyManager.removeBiometrics();
  }

  static encrypt.Key? getCurrentKey() {
    return SecureKeyManager.getCurrentKey();
  }

  static void logout() {
    SecureKeyManager.clearCurrentKey();
  }
}