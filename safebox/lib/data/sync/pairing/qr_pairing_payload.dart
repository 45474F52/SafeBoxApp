import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hashing;
import 'package:safebox/data/mappers/dto_utils.dart';
import 'package:safebox/data/sync/transport/sync_protocol.dart';
import 'package:safebox/domain/entities/device_icon.dart';

/// QR-payload сопряжения: endpoint + публичный ключ identity.
final class QrPairingPayload {
  const QrPairingPayload({
    required this.ip,
    required this.port,
    required this.publicKey,
    required this.fingerprint,
    required this.alias,
    required this.deviceIcon,
  });

  /// Реальный payload ~0.5 КБ.
  static const maxQrDataLength = 4096;

  static final _ipv4Pattern = RegExp(
    r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$',
  );

  final String ip;
  final int port;
  final String publicKey;
  final String fingerprint;
  final String alias;
  final DeviceIcon deviceIcon;

  Map<String, dynamic> toJson() => {
    'ip': ip,
    'port': port,
    'publicKey': publicKey,
    'fingerprint': fingerprint,
    'alias': alias,
    'deviceIcon': deviceIcon.name,
  };

  /// JSON → base64: компактнее и без сырого JSON в QR.
  String toQrString() => base64Encode(utf8.encode(jsonEncode(toJson())));

  /// Безопасный разбор: null при любом мусоре или подмене полей.
  static QrPairingPayload? tryParse(String qrData) {
    if (qrData.isEmpty || qrData.length > maxQrDataLength) return null;
    try {
      final json = jsonDecode(
        utf8.decode(base64Decode(base64.normalize(qrData))),
      );
      if (json is! Map<String, dynamic>) return null;
      return fromJson(json);
    } catch (_) {
      return null;
    }
  }

  /// Валидация полей. fingerprint обязан быть sha256(publicKey) —
  /// самопроверка QR против подмены ключа.
  static QrPairingPayload? fromJson(Map<String, dynamic> json) {
    final ip = json['ip'];
    final port = json['port'];
    final publicKey = json['publicKey'];
    final fingerprint = json['fingerprint'];
    final alias = json['alias'];
    if (ip is! String ||
        port is! int ||
        publicKey is! String ||
        fingerprint is! String ||
        alias is! String) {
      return null;
    }
    if (!_isValidIpv4(ip) || !SyncProtocol.isValidPort(port)) return null;
    if (!SyncProtocol.isValidFingerprint(fingerprint)) return null;
    final Uint8List keyBytes;
    try {
      keyBytes = base64Decode(publicKey);
    } on FormatException {
      return null;
    }
    // Структурная проверка P-256 uncompressed. Полная валидация точки
    // (invalid-curve) — в SyncCrypto.openSession, крипто-ядро не трогаем.
    if (keyBytes.length != 65 || keyBytes.first != 0x04) return null;
    if (hashing.sha256.convert(keyBytes).toString() != fingerprint) return null;
    final rawIcon = json['deviceIcon'];
    return QrPairingPayload(
      ip: ip,
      port: port,
      publicKey: publicKey,
      fingerprint: fingerprint,
      alias: SyncProtocol.sanitizeAlias(alias),
      deviceIcon: DtoUtils.enumOr(
        DeviceIcon.values,
        rawIcon is String ? rawIcon : null,
        DeviceIcon.auto,
      ),
    );
  }

  static bool _isValidIpv4(String value) {
    final match = _ipv4Pattern.firstMatch(value);
    if (match == null) return false;
    for (var i = 1; i <= 4; i++) {
      if (int.parse(match.group(i)!) > 255) return false;
    }
    return true;
  }

  @override
  String toString() =>
      'QrPairingPayload(alias: $alias, $ip:$port, fingerprint: $fingerprint)';
}
