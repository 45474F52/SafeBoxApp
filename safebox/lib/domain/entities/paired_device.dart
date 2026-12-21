import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/device_icon.dart';

part 'paired_device.freezed.dart';

/// Доверенное устройство. Секретов нет: только публичный ключ и отпечаток.
@freezed
abstract class PairedDevice with _$PairedDevice {
  const factory PairedDevice({
    required String fingerprint,
    @Default(DeviceIcon.auto) DeviceIcon deviceIcon,
    required String alias,
    required String publicKeyBase64,
    required DateTime pairedAt,
    DateTime? lastSeenAt,
  }) = _PairedDevice;
}
