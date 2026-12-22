import 'dart:convert';
import 'dart:typed_data';

import 'package:safebox/core/crypto/crypto_purpose.dart';
import 'package:safebox/core/crypto/random_service.dart';
import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/share_exception.dart';
import 'package:safebox/core/share/share_config.dart';
import 'package:safebox/data/share/share_payload.dart';

final class ShareResult {
  const ShareResult({required this.qrData, required this.expiresAt});

  /// base64(JSON SharePayload). Ключ внутри payload.
  final String qrData;

  final DateTime expiresAt;

  @override
  String toString() => 'ShareResult(expiresAt: $expiresAt)';
}

/// Расшифрованный QR: тип сущности + plaintext-поля записи.
typedef DecryptedShare = ({String entityType, Map<String, dynamic> data});

final class ShareService {
  ShareService({required VaultCipher cipher, required RandomService random})
    : _cipher = cipher,
      _random = random;

  /// QR v40, ECC L, byte mode — физический максимум.
  static const _maxQrChars = 2953;

  final VaultCipher _cipher;
  final RandomService _random;

  /// Потреблённые nonce: nonce -> exp (UTC). In-memory, живёт вместе
  /// с контейнером провайдеров (ShareService создаётся один раз в bindings).
  final Map<String, DateTime> _usedNonces = {};

  Future<ShareResult> generateShareQr({
    required String entityType,
    required Map<String, dynamic> data,
    Duration validFor = ShareConfig.qrTtl,
  }) async {
    final expiresAt = DateTime.now().toUtc().add(validFor);
    final keyBytes = _randomBytes(32);
    final keyB64 = base64.encode(keyBytes);
    final nonceB64 = base64.encode(_randomBytes(16));
    final key = VaultKey(keyBytes); // конструктор копирует байты
    keyBytes.fillRange(0, keyBytes.length, 0);

    try {
      final envelope = await _cipher.encrypt(
        jsonEncode(data),
        key: key,
        purpose: CryptoPurpose.share,
      );
      final payload = SharePayload(
        entityType: entityType,
        data: envelope,
        key: keyB64,
        expiresAt: expiresAt,
        nonce: nonceB64,
      );
      final qrData = base64.encode(utf8.encode(jsonEncode(payload.toJson())));
      if (qrData.length > _maxQrChars) throw const ShareTooLargeException();
      return ShareResult(qrData: qrData, expiresAt: expiresAt);
    } finally {
      key.zeroize();
    }
  }

  Future<DecryptedShare> decryptShare({required String qrData}) async {
    final payload = _parse(qrData);
    final now = DateTime.now().toUtc();
    if (!payload.expiresAt.isAfter(now)) throw const ShareExpiredException();
    _pruneUsedNonces(now);
    if (_usedNonces.containsKey(payload.nonce)) {
      throw const ShareReusedException();
    }

    final Uint8List keyBytes;
    try {
      keyBytes = base64.decode(payload.key);
    } on FormatException {
      throw const ShareFormatException();
    }
    if (keyBytes.length != 32) throw const ShareFormatException();

    final key = VaultKey(keyBytes);
    keyBytes.fillRange(0, keyBytes.length, 0);

    try {
      // Битый конверт / подмена данных -> VaultException из cipher.
      final plaintext = await _cipher.decrypt(
        payload.data,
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

      // Одноразовость: nonce потребляется только после успешной расшифровки.
      _usedNonces[payload.nonce] = payload.expiresAt;
      return (entityType: payload.entityType, data: decoded);
    } finally {
      key.zeroize();
    }
  }

  SharePayload _parse(String qrData) {
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(base64.decode(qrData.trim())));
    } on FormatException {
      throw const ShareFormatException();
    }
    if (decoded is! Map<String, dynamic>) throw const ShareFormatException();
    final payload = SharePayload.fromJson(decoded);
    try {
      if (base64.decode(payload.nonce).length != 16) {
        throw const ShareFormatException();
      }
    } on FormatException {
      throw const ShareFormatException();
    }
    return payload;
  }

  void _pruneUsedNonces(DateTime now) {
    _usedNonces.removeWhere((_, exp) => !exp.isAfter(now));
  }

  Uint8List _randomBytes(int length) {
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = _random.nextInt(256);
    }
    return bytes;
  }
}
