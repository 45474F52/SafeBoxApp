import 'package:riverpod/riverpod.dart';
import 'package:safebox/core/crypto/vault_key.dart';

/// Оркестрация vault. Единственный контракт, знающий VaultKey.
/// О VaultCipher, файлах и JSON не знает — это детали data-имплементации.
abstract interface class VaultRepository {
  /// Расшифровать все purpose и прогреть кэши репозиториев (после unlock).
  /// All-or-nothing: при corrupt/decryption-ошибке — VaultException.
  Future<void> loadAllPurposes();

  /// Перешифровка всех purpose: decrypt(oldKey) → encrypt(newKey).
  /// Атомарная замена файлов только при полном успехе;
  /// при сбое на любом шаге старые файлы и .bak нетронуты.
  Future<void> reencryptAll({
    required VaultKey oldKey,
    required VaultKey newKey,
  });

  /// Стереть кэши и plaintext в памяти (lock/exit). Файлы не трогает.
  Future<void> clearAll();

  /// Безвозвратно удалить файлы vault и кэши (use-case ResetAllData).
  Future<void> destroyAll();
}

final vaultRepositoryProvider = Provider<VaultRepository>(
  (ref) => throw UnimplementedError(
    'VaultRepository: нужен override в app/providers',
  ),
);
