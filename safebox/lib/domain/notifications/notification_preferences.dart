import 'package:safebox/domain/entities/app_settings.dart';

enum NotificationCategory { security, sync, reminders }

enum NotificationType {
  hibpLeak,
  weakReused,
  masterPasswordReminder,
  pairingRequest,
  legacyInactivityWarning,
  legacyActivation,
  syncCompleted,
  cloudBackupReminder;

  NotificationCategory get category => switch (this) {
    hibpLeak || weakReused => NotificationCategory.security,
    pairingRequest || syncCompleted => NotificationCategory.sync,
    masterPasswordReminder ||
    legacyInactivityWarning ||
    legacyActivation ||
    cloudBackupReminder => NotificationCategory.reminders,
  };

  /// Игнорируют тихие часы.
  bool get isCritical =>
      this == legacyInactivityWarning || this == legacyActivation;

  /// Показываются только когда приложение в фоне.
  bool get backgroundOnly => this == pairingRequest || this == syncCompleted;
}

/// Единая точка иерархии: глобальный → категория → тип + тихие часы.
extension NotificationPreferencesX on AppSettings {
  bool categoryEnabled(NotificationCategory category) => switch (category) {
    NotificationCategory.security => securityNotificationsEnabled,
    NotificationCategory.sync => syncNotificationsEnabled,
    NotificationCategory.reminders => remindersNotificationsEnabled,
  };

  bool typeEnabled(NotificationType type) => switch (type) {
    NotificationType.hibpLeak => hibpLeakAlertEnabled,
    NotificationType.weakReused => weakReusedAlertEnabled,
    NotificationType.masterPasswordReminder => masterPasswordReminderEnabled,
    NotificationType.pairingRequest => pairingRequestAlertEnabled,
    NotificationType.legacyInactivityWarning => legacyInactivityWarningEnabled,
    NotificationType.legacyActivation => legacyActivationAlertEnabled,
    NotificationType.syncCompleted => syncCompletedAlertEnabled,
    NotificationType.cloudBackupReminder => cloudBackupReminderEnabled,
  };

  bool notificationAllowed(NotificationType type) =>
      notificationsEnabled &&
      categoryEnabled(type.category) &&
      typeEnabled(type);

  /// Нужен ли фоновый планировщик (WorkManager): только reminders-проверки.
  bool get backgroundChecksEnabled =>
      notificationsEnabled &&
      remindersNotificationsEnabled &&
      (masterPasswordReminderEnabled ||
          legacyInactivityWarningEnabled ||
          legacyActivationAlertEnabled ||
          cloudBackupReminderEnabled);

  /// [localNow] — локальное время (тихие часы задаются в локальной зоне).
  bool inQuietHours(DateTime localNow) {
    if (!quietHoursEnabled) return false;
    final start = quietHoursStartMinutes ?? 1380;
    final end = quietHoursEndMinutes ?? 480;
    if (start == end) return false;
    final minutes = localNow.hour * 60 + localNow.minute;
    return start < end
        ? (minutes >= start && minutes < end)
        : (minutes >= start || minutes < end);
  }
}
