import 'package:safebox/core/crypto/vault_key.dart';

abstract class VaultCipher {
  Future<String> encrypt(
    String plaintext, {
    required VaultKey key,
    required String purpose,
  });

  Future<String> decrypt(
    String raw, {
    required VaultKey key,
    required String purpose,
  });
}
