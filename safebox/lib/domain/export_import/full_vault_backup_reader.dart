import 'dart:typed_data';

abstract interface class FullVaultBackupReader {
  Future<Uint8List> decrypt({
    required Uint8List ciphertext,
    required String password,
  });
}
