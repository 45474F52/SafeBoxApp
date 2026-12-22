import 'package:safebox/core/error/share_exception.dart';

/// Транспортный DTO шеринга. QR = base64(JSON этого payload).
/// Ключ расшифровки лежит ВНУТРИ QR — осознанный компромисс:
/// защита = короткий TTL + одноразовый nonce.
final class SharePayload {
  const SharePayload({
    required this.entityType,
    required this.data,
    required this.key,
    required this.expiresAt,
    required this.nonce,
  });

  static const int version = 1;

  /// password | card | note | identity | otp
  final String entityType;

  /// Строка VaultEnvelope (AES-GCM). IV внутри конверта.
  final String data;

  /// base64, 32 байта.
  final String key;

  /// UTC.
  final DateTime expiresAt;

  /// base64, 16 байт. Одноразовый идентификатор кода.
  final String nonce;

  Map<String, dynamic> toJson() => {
    'v': version,
    'entityType': entityType,
    'data': data,
    'key': key,
    'exp': expiresAt.toUtc().millisecondsSinceEpoch ~/ 1000,
    'nonce': nonce,
  };

  factory SharePayload.fromJson(Map<String, dynamic> json) {
    final v = json['v'];
    final type = json['entityType'];
    final data = json['data'];
    final key = json['key'];
    final exp = json['exp'];
    final nonce = json['nonce'];

    if (v != version ||
        type is! String ||
        data is! String ||
        key is! String ||
        exp is! int ||
        nonce is! String) {
      throw const ShareFormatException();
    }

    return SharePayload(
      entityType: type,
      data: data,
      key: key,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true),
      nonce: nonce,
    );
  }

  @override
  String toString() =>
      'SharePayload(v: $version, entityType: $entityType, expiresAt: $expiresAt)';
}
