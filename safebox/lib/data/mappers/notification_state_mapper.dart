import 'package:safebox/domain/notifications/notification_state.dart';

abstract final class NotificationStateMapper {
  static Map<String, dynamic> toJson(NotificationState state) => {
    'lastRun': {
      for (final entry in state.lastRun.entries)
        entry.key: entry.value.toUtc().toIso8601String(),
    },
    'markers': state.markers,
  };

  static NotificationState fromJson(Map<String, dynamic> json) {
    final rawRun = json['lastRun'];
    final rawMarkers = json['markers'];
    final run = <String, DateTime>{};
    if (rawRun is Map<String, dynamic>) {
      for (final entry in rawRun.entries) {
        final value = entry.value;
        if (value is! String) continue;
        final parsed = DateTime.tryParse(value);
        if (parsed != null) run[entry.key] = parsed.toUtc();
      }
    }
    final markers = <String, String>{};
    if (rawMarkers is Map<String, dynamic>) {
      for (final entry in rawMarkers.entries) {
        final value = entry.value;
        if (value is String) markers[entry.key] = value;
      }
    }
    return NotificationState(lastRun: run, markers: markers);
  }
}
