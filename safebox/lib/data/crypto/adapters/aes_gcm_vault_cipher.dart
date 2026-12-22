import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';
import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/core/crypto/vault_envelope.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';

final class AesGcmVaultCipher implements VaultCipher {
  static const _isolateThresholdChars = 64 * 1024;

  @override
  Future<String> encrypt(
    String plaintext, {
    required VaultKey key,
    required String purpose,
  }) async {
    final keyBytes = key.bytes;
    if (keyBytes.length != 32) {
      throw const VaultException('Invalid key length');
    }
    if (plaintext.length < _isolateThresholdChars) {
      return _encryptSync(plaintext, keyBytes, purpose);
    }
    return Isolate.run(() => _encryptSync(plaintext, keyBytes, purpose));
  }

  @override
  Future<String> decrypt(
    String raw, {
    required VaultKey key,
    required String purpose,
  }) async {
    final keyBytes = key.bytes;
    try {
      if (raw.length < _isolateThresholdChars) {
        return _decryptSync(raw, keyBytes, purpose);
      }
      return await Isolate.run(() => _decryptSync(raw, keyBytes, purpose));
    } catch (e) {
      AppLogger.error(
        'AesGcmVaultCipher: decryption failed (${e.runtimeType})',
      );
      throw const VaultException('decryption failed');
    }
  }

  @override
  Future<List<String>> encryptBatch(
    List<Uint8List> plaintexts, {
    required VaultKey key,
    required String purpose,
  }) async {
    if (plaintexts.isEmpty) return const [];
    final keyBytes = key.bytes;
    if (keyBytes.length != 32) {
      throw const VaultException('Invalid key length');
    }
    final total = plaintexts.fold<int>(0, (a, b) => a + b.length);
    if (total < _isolateThresholdChars) {
      return [
        for (final block in plaintexts)
          _encryptBytesSync(block, keyBytes, purpose),
      ];
    }
    return Isolate.run(
      () => [
        for (final block in plaintexts)
          _encryptBytesSync(block, keyBytes, purpose),
      ],
    );
  }

  @override
  Future<List<Uint8List>> decryptBatch(
    List<String> payloads, {
    required VaultKey key,
    required String purpose,
  }) async {
    if (payloads.isEmpty) return const [];
    final keyBytes = key.bytes;
    try {
      final total = payloads.fold<int>(0, (a, s) => a + s.length);
      if (total < _isolateThresholdChars) {
        return [
          for (final raw in payloads) _decryptBytesSync(raw, keyBytes, purpose),
        ];
      }
      return await Isolate.run(
        () => [
          for (final raw in payloads) _decryptBytesSync(raw, keyBytes, purpose),
        ],
      );
    } catch (e) {
      AppLogger.error(
        'AesGcmVaultCipher: batch decryption failed (${e.runtimeType})',
      );
      throw const VaultException('decryption failed');
    }
  }

  static String _encryptSync(
    String plaintext,
    Uint8List keyBytes,
    String purpose,
  ) => _encryptBytesSync(
    Uint8List.fromList(utf8.encode(plaintext)),
    keyBytes,
    purpose,
  );

  static String _encryptBytesSync(
    Uint8List plain,
    Uint8List keyBytes,
    String purpose,
  ) {
    final iv = _generateIv();
    final gcm = GCMBlockCipher(AESEngine())
      ..init(
        true,
        AEADParameters(
          KeyParameter(keyBytes),
          128,
          iv,
          Uint8List.fromList(utf8.encode(purpose)),
        ),
      );
    final ct = gcm.process(plain);
    return VaultEnvelope(version: 1, iv: iv, ciphertext: ct).encode();
  }

  static String _decryptSync(String raw, Uint8List keyBytes, String purpose) =>
      utf8.decode(_decryptBytesSync(raw, keyBytes, purpose));

  static Uint8List _decryptBytesSync(
    String raw,
    Uint8List keyBytes,
    String purpose,
  ) {
    final envelope = VaultEnvelope.decode(raw);
    final gcm = GCMBlockCipher(AESEngine())
      ..init(
        false,
        AEADParameters(
          KeyParameter(keyBytes),
          128,
          envelope.iv,
          Uint8List.fromList(utf8.encode(purpose)),
        ),
      );
    return gcm.process(envelope.ciphertext);
  }

  static Uint8List _generateIv() {
    final iv = Uint8List(12);
    final random = Random.secure();
    for (int i = 0; i < iv.length; i++) {
      iv[i] = random.nextInt(256);
    }
    return iv;
  }
}
