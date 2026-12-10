import 'dart:typed_data';

import 'package:riverpod/riverpod.dart';

/// Порт декодирования QR-кода из изображения.
/// Реализация — адаптер над `data/sync/qr_image_decoder.dart`.
abstract interface class QrImageDecoderPort {
  /// null: не изображение, QR не найден или не читается.
  Future<String?> decode(Uint8List bytes);
}

final qrImageDecoderPortProvider = Provider<QrImageDecoderPort>(
  (ref) => throw UnimplementedError(
    'QrImageDecoderPort: нужен override в app/providers',
  ),
);
