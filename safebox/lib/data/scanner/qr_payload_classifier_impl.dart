import 'package:safebox/core/crypto/vault_envelope.dart';
import 'package:safebox/data/sync/pairing/qr_pairing_payload.dart';
import 'package:safebox/domain/scanner/qr_payload.dart';
import 'package:safebox/domain/scanner/qr_payload_classifier.dart';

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
    if (VaultEnvelope.looksLikeV1(value)) return QrShareImport(value);
    return QrUnknown(value);
  }
}
