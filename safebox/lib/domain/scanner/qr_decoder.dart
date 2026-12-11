import 'dart:typed_data';

import 'package:riverpod/riverpod.dart';

/// Декодирование QR из изображения (desktop-ветка сканера).
abstract class QrDecoder {
  Future<String?> decode(Uint8List bytes);
}

final qrDecoderProvider = Provider<QrDecoder>(
  (ref) => throw UnimplementedError('bind QrDecoderImpl in app/providers'),
);
