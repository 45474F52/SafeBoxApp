import 'package:freezed_annotation/freezed_annotation.dart';

part 'emergency_access_config.freezed.dart';

@freezed
abstract class EmergencyAccessConfig with _$EmergencyAccessConfig {
  const factory EmergencyAccessConfig({
    @Assert('inactivityDays >= 7 && inactivityDays <= 90')
    required int inactivityDays,
    @Assert('totalShares >= 3 && totalShares <= 9') required int totalShares,
    @Assert('threshold >= 2 && threshold <= totalShares')
    required int threshold,
    required DateTime lastActivity,
    required bool isEnabled,
    @Default(false) bool needsReenrollment,
    // Dead Man's Switch: явное подтверждение «я жив».
    @Default(false) bool checkInEnabled,
    DateTime? lastCheckInAt,
  }) = _EmergencyAccessConfig;
}
