import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/utils/sensitive.dart';

abstract class RecoveryCrypto {
  Future<Sensitive<String>> generateMnemonic();

  Future<bool> validateMnemonic(Sensitive<String> mnemonic);

  Future<VaultKey> deriveKeyFromMnemonic(Sensitive<String> mnemonic);

  Future<List<Sensitive<String>>> splitKey(
    VaultKey key, {
    required int total,
    required int threshold,
  });

  Future<VaultKey> combineShares(List<Sensitive<String>> shares);
}
