import 'dart:typed_data';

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

  Future<List<String>> encryptBatch(
    List<Uint8List> plaintexts, {
    required VaultKey key,
    required String purpose,
  });

  Future<List<Uint8List>> decryptBatch(
    List<String> payloads, {
    required VaultKey key,
    required String purpose,
  });
}
