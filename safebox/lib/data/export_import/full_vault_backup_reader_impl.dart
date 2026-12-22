import 'dart:typed_data';

import 'package:pointycastle/export.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/domain/export_import/full_vault_backup_reader.dart';

final class FullVaultBackupReaderImpl implements FullVaultBackupReader {
  const FullVaultBackupReaderImpl();

  static const int _saltLength = 16;
  static const int _ivLength = 12;
  static const int _iterations = 100000;
  static const int _keyLength = 32;
  static const int _tagLengthBits = 128;

  @override
  Future<Uint8List> decrypt({
    required Uint8List ciphertext,
    required String password,
  }) async {
    if (ciphertext.length < _saltLength + _ivLength + (_tagLengthBits ~/ 8)) {
      throw VaultException('invalid backup format');
    }
    final salt = ciphertext.sublist(0, _saltLength);
    final iv = ciphertext.sublist(_saltLength, _saltLength + _ivLength);
    final encrypted = ciphertext.sublist(_saltLength + _ivLength);

    final key = _deriveKey(password, salt);

    final cipher = GCMBlockCipher(AESEngine());
    final params = AEADParameters(
      KeyParameter(key),
      _tagLengthBits,
      iv,
      Uint8List(0),
    );
    cipher.init(false, params);

    try {
      final plaintext = Uint8List(cipher.getOutputSize(encrypted.length));
      final len = cipher.processBytes(
        encrypted,
        0,
        encrypted.length,
        plaintext,
        0,
      );
      cipher.doFinal(plaintext, len);
      return plaintext;
    } catch (_) {
      throw VaultException('invalid password or corrupted backup');
    }
  }

  Uint8List _deriveKey(String password, Uint8List salt) {
    final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64));
    derivator.init(Pbkdf2Parameters(salt, _iterations, _keyLength));
    return derivator.process(Uint8List.fromList(password.codeUnits));
  }
}
