import 'dart:convert';
import 'dart:typed_data';

import 'package:safebox/core/crypto/crypto_purpose.dart';
import 'package:safebox/core/crypto/random_service.dart';
import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/share_exception.dart';
import 'package:safebox/data/share/share_payload.dart';

final class ShareResult {
  const ShareResult({
    required this.qrData,
    required this.decryptionKey,
    required this.expiresAt,
  });

  /// Зашифрованный payload (строка VaultEnvelope), кладётся в QR как есть.
  final String qrData;

  /// base64, 32 байта. В QR НЕ попадает.
  final String decryptionKey;

  final DateTime expiresAt;

  @override
  String toString() => 'ShareResult(expiresAt: $expiresAt)';
}

final class ShareService {
  ShareService({required VaultCipher cipher, required RandomService random})
    : _cipher = cipher,
      _random = random;

  /// QR v40, ECC L, byte mode — физический максимум.
  static const _maxQrChars = 2953;

  final VaultCipher _cipher;
  final RandomService _random;

  Future<ShareResult> generateShareQr({
    required String entityType,
    required Map<String, dynamic> data,
    Duration validFor = const Duration(minutes: 5),
  }) async {
    final expiresAt = DateTime.now().toUtc().add(validFor);
    final payload = SharePayload(
      entityType: entityType,
      data: data,
      expiresAt: expiresAt,
    );

    final keyBytes = _randomBytes(32);
    final keyB64 = base64.encode(keyBytes);
    final key = VaultKey(keyBytes); // конструктор копирует байты
    keyBytes.fillRange(0, keyBytes.length, 0);

    try {
      final qrData = await _cipher.encrypt(
        jsonEncode(payload.toJson()),
        key: key,
        purpose: CryptoPurpose.share,
      );
      if (qrData.length > _maxQrChars) throw const ShareTooLargeException();
      return ShareResult(
        qrData: qrData,
        decryptionKey: keyB64,
        expiresAt: expiresAt,
      );
    } finally {
      key.zeroize();
    }
  }

  Future<Map<String, dynamic>> decryptShare({
    required String qrData,
    required String decryptionKey,
  }) async {
    final Uint8List keyBytes;
    try {
      keyBytes = base64.decode(decryptionKey.trim());
    } on FormatException {
      throw const ShareFormatException();
    }
    if (keyBytes.length != 32) throw const ShareFormatException();

    final key = VaultKey(keyBytes);
    keyBytes.fillRange(0, keyBytes.length, 0);

    try {
      // Неверный ключ -> VaultException из cipher (пробрасываем как есть).
      final plaintext = await _cipher.decrypt(
        qrData.trim(),
        key: key,
        purpose: CryptoPurpose.share,
      );

      final Object? decoded;
      try {
        decoded = jsonDecode(plaintext);
      } on FormatException {
        throw const ShareFormatException();
      }
      if (decoded is! Map<String, dynamic>) throw const ShareFormatException();

      final payload = SharePayload.fromJson(decoded);
      if (!payload.expiresAt.isAfter(DateTime.now().toUtc())) {
        throw const ShareExpiredException();
      }
      return decoded;
    } finally {
      key.zeroize();
    }
  }

  Uint8List _randomBytes(int length) {
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = _random.nextInt(256);
    }
    return bytes;
  }
}
