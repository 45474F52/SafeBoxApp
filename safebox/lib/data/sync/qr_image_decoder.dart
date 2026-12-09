import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:zxing2/qrcode.dart';

/// Декодирование QR из изображения (импорт на desktop).
abstract final class QrImageDecoder {
  static const _maxSide = 1024;

  /// null: не изображение, QR не найден или не читается.
  static Future<String?> decode(Uint8List bytes) async {
    ui.Image? image;
    try {
      image = await _decodeScaled(bytes);
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null) return null;
      return _readQr(image.width, image.height, data.buffer.asUint8List());
    } catch (_) {
      return null;
    } finally {
      image?.dispose();
    }
  }

  /// Большие фото ужимаем: zxing2 на 50MP работает медленно и нестабильно.
  static Future<ui.Image> _decodeScaled(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    codec.dispose();
    var image = frame.image;
    final longest = image.width > image.height ? image.width : image.height;
    if (longest <= _maxSide) return image;
    final scale = _maxSide / longest;
    final scaled = await ui.instantiateImageCodec(
      bytes,
      targetWidth: (image.width * scale).round(),
      targetHeight: (image.height * scale).round(),
    );
    final scaledFrame = await scaled.getNextFrame();
    scaled.dispose();
    image.dispose();
    return scaledFrame.image;
  }

  static String? _readQr(int width, int height, Uint8List rgba) {
    final pixels = Int32List(width * height);
    for (var i = 0; i < pixels.length; i++) {
      final o = i * 4;
      var r = rgba[o], g = rgba[o + 1], b = rgba[o + 2];
      final a = rgba[o + 3];
      // rawRgba — premultiplied: возвращаем прямые цвета, фон считаем белым.
      if (a == 0) {
        r = g = b = 255;
      } else if (a != 255) {
        r = (r * 255 / a).round();
        g = (g * 255 / a).round();
        b = (b * 255 / a).round();
      }
      pixels[i] = (0xff << 24) | (r << 16) | (g << 8) | b;
    }
    final source = RGBLuminanceSource(width, height, pixels);
    final bitmap = BinaryBitmap(HybridBinarizer(source));
    try {
      return QRCodeReader()
          .decode(bitmap, hints: DecodeHints()..put(DecodeHintType.tryHarder))
          .text;
    } catch (_) {
      return null;
    }
  }
}
