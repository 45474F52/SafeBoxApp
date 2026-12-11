import 'dart:convert';

import 'package:safebox/data/sync/pairing/qr_pairing_payload.dart';
import 'package:safebox/data/share/share_payload.dart';
import 'package:safebox/domain/scanner/qr_payload.dart';
import 'package:safebox/domain/scanner/qr_payload_classifier.dart';

/// Порядок проверок = приоритет формата. Парсеры — источник истины,
/// здесь нет дублирования схем и нет логирования сырья.
final class QrPayloadClassifierImpl implements QrPayloadClassifier {
  const QrPayloadClassifierImpl();

  static final _otpAuth = RegExp(
    r'^otpauth://(?:totp|hotp)/',
    caseSensitive: false,
  );

  @override
  QrPayload classify(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return QrUnknown(value);
    if (_otpAuth.hasMatch(value)) return QrOtpAuth(value);
    if (QrPairingPayload.tryParse(value) != null) return QrSyncPairing(value);
    if (_isSharePayload(value)) return QrShareImport(value);
    return QrUnknown(value);
  }

  bool _isSharePayload(String raw) {
    // Share-формат — JSON-объект. Быстрая отсечка до тяжёлого парсинга.
    if (!raw.startsWith('{')) return false;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return false;
      SharePayload.fromJson(decoded);
      return true;
    } catch (_) {
      // FormatException (плохой JSON) или ShareFormatException (невалидные поля)
      // означают, что это не share-payload.
      return false;
    }
  }
}
