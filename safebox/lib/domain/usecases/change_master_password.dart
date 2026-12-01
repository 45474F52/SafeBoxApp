import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/domain/repositories/vault_repository.dart';

/// unlock(current) → rotateTo(next) → reencryptAll → атомарная замена.
/// Реализация — отдельная сессия.
final class ChangeMasterPassword {
  const ChangeMasterPassword({required this.masterKeys, required this.vault});

  final MasterKeyService masterKeys;
  final VaultRepository vault;

  Future<void> call({required String current, required String next}) =>
      throw UnimplementedError('ChangeMasterPassword: отдельная сессия');
}
