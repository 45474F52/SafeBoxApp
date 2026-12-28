import 'package:local_auth_android/local_auth_android.dart';
import 'package:safebox/core/crypto/vault_key.dart';

/// Типы биометрии для динамических подписей/иконок.
enum BiometricKind { face, fingerprint, iris, weak, strong }

/// Локальный вход: authenticate → мастер-пароль из secure storage →
/// MasterKeyService.unlockWithPassword → VaultKey.
/// Plaintext-пароль за границу репозитория не выходит никогда.
///
/// Android: нативный BiometricPrompt (BIOMETRIC_WEAK, без PIN-fallback).
/// Windows: Windows Hello (PIN или биометрия — решает ОС),
/// [messages] не используется.
abstract interface class BiometricsRepository {
  /// Устройство поддерживает биометрию/Windows Hello И что-то записано.
  Future<bool> isDeviceSupported();

  /// Доступные типы (Android). Windows/неподдерживаемые платформы — {}.
  Future<Set<BiometricKind>> availableKinds();

  /// Мастер-пароль сохранён в secure storage.
  Future<bool> isEnabled();

  /// authenticate + сохранение пароля. [reason] — локализованный текст промпта.
  Future<void> enable({
    required String masterPassword,
    required String reason,
    AndroidAuthMessages? messages,
  });

  /// Удаление пароля из secure storage.
  Future<void> disable();

  /// authenticate + разблокировка vault сохранённым паролем.
  Future<VaultKey> unlock({
    required String reason,
    AndroidAuthMessages? messages,
  });

  /// После смены мастера.
  Future<void> updateStoredPassword(String next);
}
