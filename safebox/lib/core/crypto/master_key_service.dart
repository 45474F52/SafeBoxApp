import 'package:safebox/core/crypto/vault_key.dart';

abstract class MasterKeyService {
  Future<bool> hasMasterPassword();
  Future<void> createMasterPassword(String password);
  Future<VaultKey> unlockWithPassword(String password);
  void lock();
}
