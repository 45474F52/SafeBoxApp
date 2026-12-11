import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/scanner/qr_payload.dart';

abstract class QrPayloadClassifier {
  QrPayload classify(String raw);
}

final qrPayloadClassifierProvider = Provider<QrPayloadClassifier>(
  (ref) =>
      throw UnimplementedError('bind QrPayloadClassifierImpl in app/providers'),
);
