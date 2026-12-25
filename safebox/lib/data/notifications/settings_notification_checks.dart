import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/platform/notification_service.dart';
import 'package:safebox/domain/notifications/notification_state.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';
import 'package:safebox/domain/repositories/notification_state_repository.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox/domain/security/master_password_strength.dart';

/// Проверки, не требующие ключа vault: мастер-пароль, cloud backup,
/// Digital Legacy. Работают и в UI-изоляте, и в WorkManager-изоляте.
final class SettingsNotificationChecks {
  SettingsNotificationChecks({
    required SettingsRepository settings,
    required NotificationStateRepository state,
    required EmergencyAccessRepository emergency,
    required NotificationService notifications,
    DateTime Function()? now,
  }) : _settings = settings,
       _state = state,
       _emergency = emergency,
       _notifications = notifications,
       _now = now ?? DateTime.now;

  static const int legacyWarningDays = 3;
  static const int _weakRepeatDays = 7;
  static const int _ageRepeatDays = 30;
  static const int _backupRepeatDays = 7;

  final SettingsRepository _settings;
  final NotificationStateRepository _state;
  final EmergencyAccessRepository _emergency;
  final NotificationService _notifications;
  final DateTime Function() _now;

  Future<void> runDue({bool force = false}) async {
    await _guard(() => checkMasterPassword(force: force), 'master password');
    await _guard(() => checkCloudBackup(force: force), 'cloud backup');
    await _guard(checkLegacy, 'digital legacy');
  }

  Future<void> checkMasterPassword({bool force = false}) async {
    final settings = await _settings.get();
    final state = await _state.get();
    final now = _now().toUtc();

    var baseline = state.at(NotificationStateKeys.masterPasswordBaseline);
    final changed = settings.lastMasterPasswordChange?.toUtc();
    if (changed == null && baseline == null) {
      // Старые пользователи: молча ставим точку отсчёта.
      await _state.markRun(
        NotificationStateKeys.masterPasswordBaseline,
        at: now,
      );
      baseline = now;
    }
    final since = changed ?? baseline;
    if (since == null) return;

    final age = now.difference(since).inDays;
    final isWeak =
        settings.masterPasswordStrength == MasterPasswordStrength.weak;

    // Приоритет давности: если и слабый, и старый — только 'age'.
    final String reason;
    if (age >= settings.masterPasswordReminderDays) {
      reason = 'age';
    } else if (isWeak) {
      reason = 'weak';
    } else {
      return;
    }

    final shownAt = state.at(NotificationStateKeys.masterPasswordReminder);
    final lastReason = state.marker(NotificationStateKeys.masterPasswordReason);
    final gate = reason == 'weak' ? _weakRepeatDays : _ageRepeatDays;
    if (!force &&
        shownAt != null &&
        lastReason == reason &&
        now.difference(shownAt).inDays < gate) {
      return;
    }

    if (!await _notifications.showMasterPasswordReminder(reason, days: age)) {
      return;
    }
    await _state.markRun(NotificationStateKeys.masterPasswordReminder, at: now);
    await _state.setMarker(NotificationStateKeys.masterPasswordReason, reason);
  }

  Future<void> checkCloudBackup({bool force = false}) async {
    final settings = await _settings.get();
    final folder = settings.cloudBackupFolderPath;
    if (folder == null || folder.isEmpty) return;

    final state = await _state.get();
    final now = _now().toUtc();
    var baseline = state.at(NotificationStateKeys.cloudBackupBaseline);
    final last = settings.lastCloudBackupAt?.toUtc();
    if (last == null && baseline == null) {
      await _state.markRun(NotificationStateKeys.cloudBackupBaseline, at: now);
      baseline = now;
    }
    final since = last ?? baseline;
    if (since == null) return;

    final days = now.difference(since).inDays;
    if (days < settings.cloudBackupReminderDays) return;

    final shownAt = state.at(NotificationStateKeys.cloudBackupReminder);
    if (!force &&
        shownAt != null &&
        now.difference(shownAt).inDays < _backupRepeatDays) {
      return;
    }
    if (await _notifications.showCloudBackupReminder(days)) {
      await _state.markRun(NotificationStateKeys.cloudBackupReminder, at: now);
    }
  }

  /// Один показ на цикл неактивности (дедуп по lastActivity).
  Future<void> checkLegacy() async {
    final config = await _emergency.getConfig();
    if (config == null || !config.isEnabled) return;

    final state = await _state.get();
    final now = _now().toUtc();
    final lastActivity = config.lastActivity.toUtc();
    final inactiveDays = now.difference(lastActivity).inDays;
    final daysLeft = config.inactivityDays - inactiveDays;

    if (daysLeft <= 0) {
      final shown = state.at(NotificationStateKeys.legacyActivation);
      if (shown != null && shown.isAfter(lastActivity)) return;
      if (await _notifications.showLegacyActivation(inactiveDays)) {
        await _state.markRun(NotificationStateKeys.legacyActivation, at: now);
      }
      return;
    }

    if (daysLeft > legacyWarningDays) return;
    final shown = state.at(NotificationStateKeys.legacyWarning);
    if (shown != null && shown.isAfter(lastActivity)) return;
    if (await _notifications.showLegacyInactivityWarning(
      inactiveDays,
      daysLeft,
    )) {
      await _state.markRun(NotificationStateKeys.legacyWarning, at: now);
    }
  }

  Future<void> _guard(Future<void> Function() op, String label) async {
    try {
      await op();
    } catch (e) {
      AppLogger.warning('Notification check failed: $label (${e.runtimeType})');
    }
  }
}
