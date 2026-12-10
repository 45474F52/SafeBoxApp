import 'dart:typed_data';

import 'package:safebox/core/utils/qr_image_decoder_port.dart';
import 'package:safebox/data/sync/qr_image_decoder.dart';

/// Тонкая обёртка над [QrImageDecoder] для проброса через DI.
final class QrImageDecoderAdapter implements QrImageDecoderPort {
  const QrImageDecoderAdapter();

  @override
  Future<String?> decode(Uint8List bytes) => QrImageDecoder.decode(bytes);
}
