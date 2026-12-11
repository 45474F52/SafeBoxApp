import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/scanner/qr_payload.dart';
import 'package:safebox/domain/scanner/qr_payload_classifier.dart';
import 'package:safebox/features/scanner/application/smart_scan_state.dart';

final smartScanControllerProvider =
    NotifierProvider.autoDispose<SmartScanController, SmartScanState>(
      SmartScanController.new,
    );

class SmartScanController extends Notifier<SmartScanState> {
  static const _cooldown = Duration(seconds: 2);

  String? _lastRaw;
  DateTime? _lastAt;

  @override
  SmartScanState build() => const SmartScanState.scanning();

  void onRaw(String? raw) {
    if (state is SmartScanDetected) return; // один результат на сессию скана
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return;

    final now = DateTime.now();
    final last = _lastAt;
    if (value == _lastRaw && last != null && now.difference(last) < _cooldown) {
      return; // анти-спам нераспознанным кодом
    }
    _lastRaw = value;
    _lastAt = now;

    final payload = ref.read(qrPayloadClassifierProvider).classify(value);
    state = payload is QrUnknown
        ? const SmartScanState.unrecognized()
        : SmartScanState.detected(payload);
  }

  void resume() {
    if (state is SmartScanDetected) return;
    state = const SmartScanState.scanning();
  }
}
