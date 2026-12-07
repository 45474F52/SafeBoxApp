import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/utils/sensitive.dart';

abstract class MasterKeyService {
  Future<bool> hasMasterPassword();

  /// Создаёт vault: мнемоника → VaultKey → шифруется паролем.
  /// Возвращает мнемонику для показа пользователю.
  Future<Sensitive<String>> createMasterPassword(String password);

  Future<VaultKey> unlockWithPassword(String password);

  /// Оставшееся время блокировки подбора мастер-пароля; null — не заблокирован.
  /// Read-only, для таймера на LoginScreen.
  Future<Duration?> passwordLockoutRemaining();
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

  /// Recovery-сброс с ротацией ключа.
  /// verifiedKey — старый ключ (уже проверен через verifyKey).
  /// newKey — новый ключ (из новой мнемоники), для него устанавливается verifier.
  /// encryptedMnemonic — новая мнемоника, зашифрованная newKey.
  Future<void> resetMasterPasswordWithRotation({
    required VaultKey verifiedKey,
    required VaultKey newKey,
    required String newPassword,
    required String encryptedMnemonic,
  });

  Future<void> commitPasswordChange();
  Future<void> discardPasswordChange();
  Future<bool> verifyKey(VaultKey key);
  void lock();
}
