/// Локальное состояние планировщика уведомлений (не настройки).
final class NotificationState {
  const NotificationState({this.lastRun = const {}, this.markers = const {}});

  final Map<String, DateTime> lastRun;
  final Map<String, String> markers;

  DateTime? at(String key) => lastRun[key];

  String? marker(String key) => markers[key];

  NotificationState copyWith({
    Map<String, DateTime>? lastRun,
    Map<String, String>? markers,
  }) => NotificationState(
    lastRun: lastRun ?? this.lastRun,
    markers: markers ?? this.markers,
  );
}

abstract final class NotificationStateKeys {
  static const hibpCheck = 'hibpCheck';
  static const weakReusedCheck = 'weakReusedCheck';
  static const masterPasswordReminder = 'masterPasswordReminder';
  static const masterPasswordBaseline = 'masterPasswordBaseline';
  static const masterPasswordReason = 'masterPasswordReason';
  static const cloudBackupReminder = 'cloudBackupReminder';
  static const cloudBackupBaseline = 'cloudBackupBaseline';
  static const legacyWarning = 'legacyWarning';
  static const legacyActivation = 'legacyActivation';
  static const syncCompleted = 'syncCompleted';
  static const syncSignature = 'syncSignature';
}
