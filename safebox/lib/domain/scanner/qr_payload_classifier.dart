import 'package:safebox/domain/scanner/qr_payload.dart';

abstract class QrPayloadClassifier {
  QrPayload classify(String raw);
}
