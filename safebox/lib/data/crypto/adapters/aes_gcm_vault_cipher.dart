import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';
import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/core/crypto/vault_envelope.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';

final class AesGcmVaultCipher implements VaultCipher {
  @override
  Future<String> encrypt(
    String plaintext, {
    required VaultKey key,
    required String purpose,
  }) async {
    if (key.bytes.length != 32) {
      throw const VaultException('Invalid key length');
    }

    final iv = _generateIv();
    final gcm = GCMBlockCipher(AESEngine())
      ..init(
        true,
        AEADParameters(
          KeyParameter(key.bytes),
          128,
          iv,
          Uint8List.fromList(utf8.encode(purpose)),
        ),
      );

    final ct = gcm.process(Uint8List.fromList(utf8.encode(plaintext)));
    return VaultEnvelope(version: 1, iv: iv, ciphertext: ct).encode();
  }

  @override
  Future<String> decrypt(
    String raw, {
    required VaultKey key,
    required String purpose,
  }) async {
    try {
      final envelope = VaultEnvelope.decode(raw);
      final gcm = GCMBlockCipher(AESEngine())
        ..init(
          false,
          AEADParameters(
            KeyParameter(key.bytes),
            128,
            envelope.iv,
            Uint8List.fromList(utf8.encode(purpose)),
          ),
        );

      final pt = gcm.process(envelope.ciphertext);
      return utf8.decode(pt);
    } catch (e) {
      AppLogger.error(
        'AesGcmVaultCipher: decryption failed (${e.runtimeType})',
      );
      throw const VaultException('decryption failed');
    }
  }

  Uint8List _generateIv() {
    final iv = Uint8List(12);
    final random = Random.secure();
    for (int i = 0; i < iv.length; i++) {
      iv[i] = random.nextInt(256);
    }
    return iv;
  }
}
