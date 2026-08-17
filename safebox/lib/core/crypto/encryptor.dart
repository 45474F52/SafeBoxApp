import 'dart:convert';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:safebox/core/crypto/aes_gcm_cipher.dart';
import 'package:safebox/core/crypto/vault_envelope.dart';
import 'package:safebox/core/errors/vault_error.dart';

final class DecryptResult {
  const DecryptResult({
    required this.plaintext,
    required this.legacyFormat,
  });

  final String plaintext;
  final bool legacyFormat;
}

final class Encryptor {
  Encryptor(
    encrypt.Key key, {
    required String purpose,
    String? generationId,
  })  : _cipher = AesGcmCipher(key.bytes),
        _aad = Uint8List.fromList(
          utf8.encode(
            generationId == null
                ? 'safebox-v1|$purpose'
                : 'safebox-v1|$purpose|$generationId',
          ),
        ),
        _fallbackAad = Uint8List.fromList(
          utf8.encode('safebox-v1|$purpose'),
        );

  final AesGcmCipher _cipher;
  final Uint8List _aad;
  final Uint8List _fallbackAad;

  static const _legacyIvBase64Length = 24; // 16 байт IV в base64

  String encryptString(String plaintext) {
    final sealed = _cipher.seal(
      Uint8List.fromList(utf8.encode(plaintext)),
      associatedData: _aad,
    );

    return VaultEnvelope(
      version: VaultEnvelope.currentVersion,
      iv: sealed.iv,
      ciphertext: sealed.cipherText,
    ).encode();
  }

  DecryptResult decryptString(String raw) {
    if (raw.isEmpty) {
      return const DecryptResult(plaintext: '', legacyFormat: false);
    }

    // 1. v1 с актуальным AAD (generation id).
    if (VaultEnvelope.looksLikeV1(raw)) {
      try {
        final envelope = VaultEnvelope.decode(raw);

        final plain = _cipher.open(
          SealedPayload(iv: envelope.iv, cipherText: envelope.ciphertext),
          associatedData: _aad,
        );

        return DecryptResult(plaintext: utf8.decode(plain), legacyFormat: false);
      } catch (_) {}

      // 2. v1, но записан до введения generation id.
      try {
        final envelope = VaultEnvelope.decode(raw);

        final plain = _cipher.open(
          SealedPayload(iv: envelope.iv, cipherText: envelope.ciphertext),
          associatedData: _fallbackAad,
        );

        return DecryptResult(plaintext: utf8.decode(plain), legacyFormat: true);
      } catch (_) {}
    }

    // 3. Legacy v0 (IV16, без AAD)
    if (raw.length > _legacyIvBase64Length) {
      try {
        final iv = base64Decode(raw.substring(0, _legacyIvBase64Length));
        final ciphertext = base64Decode(raw.substring(_legacyIvBase64Length));

        final plain = _cipher.open(
          SealedPayload(iv: iv, cipherText: ciphertext),
          associatedData: Uint8List(0),
        );

        return DecryptResult(plaintext: utf8.decode(plain), legacyFormat: true);
      } catch (_) {}
    }

    throw const VaultDecryptionException(
      'Unable to decrypt payload: unknown or tampered format',
    );
  }
}