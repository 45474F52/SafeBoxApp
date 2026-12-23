import 'package:safebox/domain/autofill/autofill_remote_result.dart';

/// Снимок последнего cross-device lookup для диагностики в настройках.
final class CrossDeviceAutofillStatus {
  const CrossDeviceAutofillStatus({
    required this.reason,
    required this.host,
    required this.at,
    this.peerAlias,
    this.found = false,
  });

  final CrossDeviceAutofillReason reason;
  final String host;
  final DateTime at;
  final String? peerAlias;
  final bool found;
}
