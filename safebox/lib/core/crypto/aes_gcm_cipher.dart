import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

final class SealedPayload {
  const SealedPayload({
    required this.iv,
    required this.cipherText,
  });

  final Uint8List iv;
  final Uint8List cipherText;

  String get ivBase64 => base64Encode(iv);
  String get cipherTextBase64 => base64Encode(cipherText);

  factory SealedPayload.fromBase64({
    required String iv,
    required String cipherText,
  }) {
    return SealedPayload(
      iv: base64Decode(iv),
      cipherText: base64Decode(cipherText),
    );
  }
}

final class AesGcmCipher {
  AesGcmCipher(Uint8List keyBytes) : _key = KeyParameter(keyBytes) {
    if (keyBytes.length != 32) {
      throw ArgumentError('AES-256 key must be exactly 32 bytes');
    }
  }

  final KeyParameter _key;

  static Uint8List generateKey() {
    final random = Random.secure();

    return Uint8List.fromList(
      List.generate(32, (_) => random.nextInt(256)),
    );
  }

  static Uint8List generateIv() {
    final random = Random.secure();

    return Uint8List.fromList(
      List.generate(12, (_) => random.nextInt(256)),
    );
  }

  SealedPayload seal(
    Uint8List plainText, {
      Uint8List? associatedData,
    }) {
      final iv = generateIv();

      final cipher = GCMBlockCipher(AESEngine())
        ..init(
          true,
          AEADParameters(
            _key,
            128,
            iv,
            associatedData ?? Uint8List(0),
          ),
        );

      final cipherText = cipher.process(plainText);

      return SealedPayload(iv: iv, cipherText: cipherText);
    }

  Uint8List open(
    SealedPayload payload, {
      Uint8List? associatedData,
    }) {
      final cipher = GCMBlockCipher(AESEngine())
        ..init(
          false,
          AEADParameters(
            _key,
            128,
            payload.iv,
            associatedData ?? Uint8List(0),
          ),
        );

      try {
        return cipher.process(payload.cipherText);
      } catch (_) {
        throw StateError(
          'AES-GCM decryption failed: data was tampered or key is wrong',
        );
      }
    }
}