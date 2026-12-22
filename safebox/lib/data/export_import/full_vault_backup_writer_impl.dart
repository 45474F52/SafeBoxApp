import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';
import 'package:safebox/domain/export_import/full_vault_backup_writer.dart';

final class FullVaultBackupWriterImpl implements FullVaultBackupWriter {
  const FullVaultBackupWriterImpl();

  static const int _saltLength = 16;
  static const int _ivLength = 12;
  static const int _iterations = 100000;
  static const int _keyLength = 32;
  static const int _tagLengthBits = 128;

  @override
  Future<Uint8List> encrypt({
    required Uint8List plaintext,
    required String password,
  }) async {
    final random = Random.secure();
    final salt = Uint8List.fromList(
      List<int>.generate(_saltLength, (_) => random.nextInt(256)),
    );
    final iv = Uint8List.fromList(
      List<int>.generate(_ivLength, (_) => random.nextInt(256)),
    );

    final key = _deriveKey(password, salt);

    final cipher = GCMBlockCipher(AESEngine());
    final params = AEADParameters(
      KeyParameter(key),
      _tagLengthBits,
      iv,
      Uint8List(0),
    );
    cipher.init(true, params);

    final ciphertext = Uint8List(cipher.getOutputSize(plaintext.length));
    final len = cipher.processBytes(
      plaintext,
      0,
      plaintext.length,
      ciphertext,
      0,
    );
    cipher.doFinal(ciphertext, len);

    final result = Uint8List(salt.length + iv.length + ciphertext.length);
    result.setAll(0, salt);
    result.setAll(salt.length, iv);
    result.setAll(salt.length + iv.length, ciphertext);

    return result;
  }

  Uint8List _deriveKey(String password, Uint8List salt) {
    final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64));
    derivator.init(Pbkdf2Parameters(salt, _iterations, _keyLength));
    return derivator.process(Uint8List.fromList(password.codeUnits));
  }
}
