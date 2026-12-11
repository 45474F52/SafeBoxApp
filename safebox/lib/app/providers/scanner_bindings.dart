import 'package:flutter_riverpod/misc.dart';
import 'package:safebox/data/scanner/qr_decoder_impl.dart';
import 'package:safebox/data/scanner/qr_payload_classifier_impl.dart';
import 'package:safebox/domain/scanner/qr_decoder.dart';
import 'package:safebox/domain/scanner/qr_payload_classifier.dart';

final scannerOverrides = <Override>[
  qrPayloadClassifierProvider.overrideWithValue(
    const QrPayloadClassifierImpl(),
  ),
  qrDecoderProvider.overrideWithValue(const QrDecoderImpl()),
];
