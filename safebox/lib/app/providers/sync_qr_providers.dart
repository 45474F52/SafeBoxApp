import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/sync/pairing_service.dart';

/// QR-payload текущего устройства. «Обновить код» = ref.invalidate.
final syncQrPayloadProvider = FutureProvider.autoDispose<String>(
  (ref) => ref.watch(pairingServiceProvider).generateQrPayload(),
);
