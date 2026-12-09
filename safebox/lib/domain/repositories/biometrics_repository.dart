import 'package:local_auth_android/local_auth_android.dart';
import 'package:riverpod/riverpod.dart';
import 'package:safebox/core/crypto/vault_key.dart';

/// Локальный вход: authenticate → мастер-пароль из secure storage →
/// MasterKeyService.unlockWithPassword → VaultKey.
/// Plaintext-пароль за границу репозитория не выходит никогда.
abstract interface class BiometricsRepository {
  /// Устройство поддерживает биометрию И что-то записано (enrolled).
  Future<bool> isDeviceSupported();

  /// Мастер-пароль сохранён в secure storage.
  Future<bool> isEnabled();

  /// authenticate + сохранение пароля. [reason] — локализованный текст промпта.
  Future<void> enable({
    required String masterPassword,
    required String reason,
    required AndroidAuthMessages messages,
  });

  /// Удаление пароля из secure storage.
  Future<void> disable();

  /// authenticate + разблокировка vault сохранённым паролем.
  Future<VaultKey> unlock({
    required String reason,
    required AndroidAuthMessages messages,
  });

  /// После смены мастера.
  Future<void> updateStoredPassword(String next);
}

final biometricsRepositoryProvider = Provider<BiometricsRepository>(
  (ref) => throw UnimplementedError(
    'BiometricsRepository: нужен override в app/providers',
  ),
);
