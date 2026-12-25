import 'dart:async';

import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/notifications/notification_background_worker.dart';
import 'package:safebox/data/notifications/settings_notification_checks.dart';
import 'package:safebox/data/notifications/vault_notification_checks.dart';
import 'package:safebox/domain/notifications/notification_preferences.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';

/// Оркестратор UI-изолята: тик 15 мин + catch-up при unlock/resume + ручной запуск.
/// Фоновые reminders-проверки на Android дублируются WorkManager'ом.
final class NotificationScheduler {
  NotificationScheduler({
    required SettingsRepository settings,
    required SettingsNotificationChecks settingsChecks,
    required VaultNotificationChecks Function() vaultChecks,
    required bool Function() isUnlocked,
  }) : _settings = settings,
       _settingsChecks = settingsChecks,
       _vaultChecks = vaultChecks,
       _isUnlocked = isUnlocked;

  static const tick = Duration(minutes: 15);

  final SettingsRepository _settings;
  final SettingsNotificationChecks _settingsChecks;
  final VaultNotificationChecks Function() _vaultChecks;
  final bool Function() _isUnlocked;

  Timer? _timer;
  bool _busy = false;

  void start() {
    _timer ??= Timer.periodic(tick, (_) => unawaited(runDue()));
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> runDue({bool force = false}) async {
    if (_busy) return;
    _busy = true;
    try {
      await _settingsChecks.runDue(force: force);
      if (_isUnlocked()) {
        final checks = _vaultChecks();
        await checks.runHibp(force: force);
        await checks.runWeakReused(force: force);
      }
    } catch (e) {
      AppLogger.warning('Notification tick failed (${e.runtimeType})');
    } finally {
      _busy = false;
    }
  }

  Future<void> runHibpNow() async {
    if (!_isUnlocked()) return;
    await _vaultChecks().runHibp(force: true);
  }

  Future<void> runWeakReusedNow() async {
    if (!_isUnlocked()) return;
    await _vaultChecks().runWeakReused(force: true);
  }

  Future<void> runRemindersNow() => _settingsChecks.runDue(force: true);

  /// Вызывается при изменении настроек: перерегистрация фонового воркера.
  Future<void> applySettings() async {
    try {
      final settings = await _settings.get();
      await NotificationBackgroundWorker.sync(
        enabled: settings.backgroundChecksEnabled,
      );
    } catch (e) {
      AppLogger.warning('Notification reschedule failed (${e.runtimeType})');
    }
  }
}
