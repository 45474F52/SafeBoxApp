import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/error/biometrics_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/platform/biometric_channel.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';

final class BiometricsRepositoryImpl implements BiometricsRepository {
  BiometricsRepositoryImpl({
    required MasterKeyService masterKey,
    required AuditLogRepository audit,
    LocalAuthentication? auth,
    FlutterSecureStorage? storage,
    BiometricChannel? biometricChannel,
  }) : _masterKey = masterKey,
       _audit = audit,
       _auth = auth ?? LocalAuthentication(),
       _storage = storage ?? FlutterSecureStorage(),
       _biometricChannel = biometricChannel ?? BiometricChannel();

  static const _passwordKey = 'safebox.biometrics.masterPassword';

  final MasterKeyService _masterKey;
  final AuditLogRepository _audit;
  final LocalAuthentication _auth;
  final FlutterSecureStorage _storage;
  final BiometricChannel _biometricChannel;

  /// Android — нативный BiometricPrompt (weak+strong); Windows — Windows Hello.
  /// Linux/macOS не поддерживаются.
  bool get _supportedPlatform =>
      PlatformExtensions.isMobile || Platform.isWindows;

  @override
  Future<bool> isDeviceSupported() async {
    if (!_supportedPlatform) return false;
    try {
      if (Platform.isAndroid) {
        // Перепроверка на каждый вызов: пользователь мог добавить/удалить
        // палец/лицо в системных настройках.
        final caps = await _biometricChannel.getCapabilities();
        return caps.canAuthenticate;
      }
      if (!await _auth.isDeviceSupported()) return false;
      if (Platform.isWindows) {
        // Windows не раскрывает список enrolled-типов: доступность
        // UserConsentVerifier (в т.ч. PIN-only) — достаточный критерий.
        return true;
      }
      final enrolled = await _auth.getAvailableBiometrics();
      return enrolled.isNotEmpty;
    } catch (e) {
      AppLogger.error('Biometrics availability failed (${e.runtimeType})');
      return false;
    }
  }

  @override
  Future<Set<BiometricKind>> availableKinds() async {
    if (!Platform.isAndroid) return const <BiometricKind>{};
    try {
      final caps = await _biometricChannel.getCapabilities();
      if (!caps.canAuthenticate) return const <BiometricKind>{};
      return caps.kinds
          .map(
            (k) => switch (k) {
              'face' => BiometricKind.face,
              'fingerprint' => BiometricKind.fingerprint,
              'iris' => BiometricKind.iris,
              'weak' => BiometricKind.weak,
              'strong' => BiometricKind.strong,
              _ => null,
            },
          )
          .whereType<BiometricKind>()
          .toSet();
    } catch (e) {
      AppLogger.error('Biometrics kinds failed (${e.runtimeType})');
      return const <BiometricKind>{};
    }
  }

  @override
  Future<bool> isEnabled() async {
    if (!_supportedPlatform) return false;
    try {
      final stored = await _storage.read(key: _passwordKey);
      return stored != null && stored.isNotEmpty;
    } catch (e) {
      AppLogger.error('Secure storage read failed (${e.runtimeType})');
      return false;
    }
  }

  @override
  Future<void> enable({
    required String masterPassword,
    required String reason,
    AndroidAuthMessages? messages,
  }) async {
    if (masterPassword.isEmpty) throw const BiometricsFailedException();
    if (!await isDeviceSupported()) {
      throw const BiometricsUnavailableException();
    }
    await _authenticate(reason, messages);
    try {
      await _storage.write(key: _passwordKey, value: masterPassword);
    } catch (e) {
      AppLogger.error('Secure storage write failed (${e.runtimeType})');
      throw const BiometricsStorageException();
    }
    await _audit.log(AuditEventType.biometricsEnabled);
  }

  @override
  Future<void> disable() async {
    final wasEnabled = await isEnabled();
    try {
      await _storage.delete(key: _passwordKey);
    } catch (e) {
      AppLogger.error('Secure storage delete failed (${e.runtimeType})');
      throw const BiometricsStorageException();
    }
    if (wasEnabled) {
      await _audit.log(AuditEventType.biometricsDisabled);
    }
  }

  @override
  Future<VaultKey> unlock({
    required String reason,
    AndroidAuthMessages? messages,
  }) async {
    final String? password;
    try {
      password = await _storage.read(key: _passwordKey);
    } catch (e) {
      AppLogger.error('Secure storage read failed (${e.runtimeType})');
      throw const BiometricsStorageException();
    }
    if (password == null || password.isEmpty) {
      throw const BiometricsNotEnabledException();
    }
    if (!await isDeviceSupported()) {
      throw const BiometricsUnavailableException();
    }
    await _authenticate(reason, messages);
    try {
      return await _masterKey.unlockWithPassword(password);
    } on AuthException catch (e) {
      if (e.message == AuthErrorCode.wrongPassword) {
        try {
          await disable();
        } catch (_) {}
        throw const BiometricsStaleCredentialsException();
      }
      throw const BiometricsFailedException();
    } catch (e) {
      AppLogger.error('Biometric unlock failed (${e.runtimeType})');
      throw const BiometricsFailedException();
    }
  }

  @override
  Future<void> updateStoredPassword(String next) async {
    if (!_supportedPlatform) return;
    if (!await isEnabled()) return;
    try {
      final stored = await _storage.read(key: _passwordKey);
      if (stored == null || stored.isEmpty) return;
      await _storage.write(key: _passwordKey, value: next);
    } catch (e) {
      AppLogger.error('Biometrics password refresh failed (${e.runtimeType})');
      try {
        await disable();
      } catch (_) {}
    }
  }

  Future<void> _authenticate(
    String reason,
    AndroidAuthMessages? messages,
  ) async {
    if (Platform.isAndroid) {
      // Нативный мост: BIOMETRIC_WEAK, без device-credential fallback.
      // Исключения BiometricsException пробрасываются как есть.
      await _biometricChannel.authenticate(
        title: messages?.signInTitle ?? reason,
        subtitle: reason,
        cancelLabel: messages?.cancelButton ?? '',
      );
      return;
    }
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        // Windows Hello сам выбирает PIN/биометрию; biometricOnly на Windows
        // отсёк бы PIN-only машины.
        biometricOnly: !Platform.isWindows,
        sensitiveTransaction: true,
        persistAcrossBackgrounding: true,
        authMessages: [?messages],
      );
      if (!ok) throw const BiometricsFailedException();
    } on BiometricsException {
      rethrow;
    } on LocalAuthException catch (e) {
      throw switch (e.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.userRequestedFallback =>
          const BiometricsCancelledException(),
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricHardware =>
          const BiometricsUnavailableException(),
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout =>
          const BiometricsLockedException(),
        _ => const BiometricsFailedException(),
      };
    } catch (e) {
      AppLogger.error('Biometric auth failed (${e.runtimeType})');
      throw const BiometricsFailedException();
    }
  }
}
