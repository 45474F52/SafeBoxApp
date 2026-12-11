import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/scanner/qr_payload.dart';

part 'smart_scan_state.freezed.dart';

@freezed
sealed class SmartScanState with _$SmartScanState {
  const factory SmartScanState.scanning() = SmartScanScanning;
  const factory SmartScanState.detected(QrPayload payload) = SmartScanDetected;
  const factory SmartScanState.unrecognized() = SmartScanUnrecognized;
}
