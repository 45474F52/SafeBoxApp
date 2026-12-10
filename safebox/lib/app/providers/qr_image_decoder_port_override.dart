import 'package:safebox/core/utils/qr_image_decoder_port.dart';
import 'package:safebox/data/utils/qr_image_decoder_adapter.dart';

final qrImageDecoderPortOverride = qrImageDecoderPortProvider.overrideWithValue(
  const QrImageDecoderAdapter(),
);
