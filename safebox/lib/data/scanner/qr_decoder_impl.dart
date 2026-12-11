import 'dart:typed_data';

import 'package:safebox/data/sync/qr_image_decoder.dart';
import 'package:safebox/domain/scanner/qr_decoder.dart';

final class QrDecoderImpl implements QrDecoder {
  const QrDecoderImpl();

  @override
  Future<String?> decode(Uint8List bytes) => QrImageDecoder.decode(bytes);
}
