import 'dart:typed_data';

/// Декодирование QR из изображения (desktop-ветка сканера).
abstract class QrDecoder {
  Future<String?> decode(Uint8List bytes);
}
