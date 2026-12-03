import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/utils/sensitive.dart';

abstract class MasterKeyService {
  Future<bool> hasMasterPassword();

  /// Создаёт vault: мнемоника → VaultKey → шифруется паролем.
  /// Возвращает мнемонику для показа пользователю.
  Future<Sensitive<String>> createMasterPassword(String password);

  Future<VaultKey> unlockWithPassword(String password);
  Future<VaultKey> unlockWithBiometrics();
  Future<bool> isBiometricsEnabled();
  Future<void> enableBiometrics(VaultKey key);
  Future<void> disableBiometrics();

  /// Возвращает мнемонику (расшифровывает из метафайла через ключ сессии).
  Future<Sensitive<String>> getMnemonic(VaultKey key);

  /// Смена пароля: перешифровывает encryptedVaultKey. Сам ключ не меняется.
  Future<VaultKey> changeMasterPassword({
    required String current,
    required String next,
  });

  /// Сброс по verified key (recovery): перешифровывает под новый пароль.
  Future<void> resetMasterPassword({
    required VaultKey verifiedKey,
    required String newPassword,
  });

  Future<void> commitPasswordChange();
  Future<void> discardPasswordChange();
  Future<bool> verifyKey(VaultKey key);
  void lock();
}
