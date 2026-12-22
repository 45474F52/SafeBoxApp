import 'dart:typed_data';

abstract interface class FullVaultBackupWriter {
  Future<Uint8List> encrypt({
    required Uint8List plaintext,
    required String password,
  });
}
