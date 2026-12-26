import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/notification_providers.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/platform/notification_service.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/notifications/notification_preferences.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

enum NotificationsCheck { none, hibp, weakReused, reminders }

final class NotificationsState {
  const NotificationsState({
    this.running = NotificationsCheck.none,
    this.messageKey,
    this.isError = false,
  });

  final NotificationsCheck running;
  final String? messageKey;
  final bool isError;

  bool get isBusy => running != NotificationsCheck.none;

  NotificationsState copyWith({
    NotificationsCheck? running,
    String? messageKey,
    bool? isError,
    bool clearMessage = false,
  }) => NotificationsState(
    running: running ?? this.running,
    messageKey: clearMessage ? null : (messageKey ?? this.messageKey),
    isError: isError ?? this.isError,
  );
}

/// keepAlive: настройки уведомлений — plain JSON, не зависят от ключа сессии.
final notificationsControllerProvider =
    NotifierProvider<NotificationsController, NotificationsState>(
      NotificationsController.new,
    );

final class NotificationsController extends Notifier<NotificationsState> {
  @override
  NotificationsState build() => const NotificationsState();

  void dismissMessage() {
    if (state.messageKey == null) return;
    state = state.copyWith(clearMessage: true);
  }

  /// Включение: сначала системное разрешение (Android 13+), потом сохранение.
  /// Отказ → Switch остаётся выключенным + сообщение с кнопкой открытия
  /// системных настроек (показывается в UI по messageKey).
  Future<bool> setEnabled(bool value) async {
    if (value && Platform.isAndroid) {
      final granted = await _requestPermission();
      if (!ref.mounted) return false;
      if (!granted) {
        state = state.copyWith(
          messageKey: 'notificationsPermissionDenied',
          isError: true,
        );
        return false;
      }
    }
    final ok = await _save((s) => s.copyWith(notificationsEnabled: value));
    if (!ok && ref.mounted) {
      state = state.copyWith(messageKey: 'settingsSaveFailed', isError: true);
    }
    return ok;
  }

  /// Категория тоже проверяет разрешение: пользователь мог отозвать его
  /// в системе уже после включения глобального Switch.
  /// Сообщения — через state.messageKey (без saveSetting в UI, чтобы не было
  /// двойных SnackBar).
  Future<bool> setCategory(NotificationCategory category, bool value) async {
    if (value && Platform.isAndroid) {
      final granted = await _requestPermission();
      if (!ref.mounted) return false;
      if (!granted) {
        state = state.copyWith(
          messageKey: 'notificationsPermissionDenied',
          isError: true,
        );
        return false;
      }
    }
    final ok = await _save(
      (s) => switch (category) {
        NotificationCategory.security => s.copyWith(
          securityNotificationsEnabled: value,
        ),
        NotificationCategory.sync => s.copyWith(
          syncNotificationsEnabled: value,
        ),
        NotificationCategory.reminders => s.copyWith(
          remindersNotificationsEnabled: value,
        ),
      },
    );
    if (!ok && ref.mounted) {
      state = state.copyWith(messageKey: 'settingsSaveFailed', isError: true);
    }
    return ok;
  }

  /// Системный диалог уводит приложение в фон — авто-lock не должен стрелять
  /// (тот же паттерн, что в enableBiometrics).
  Future<bool> _requestPermission() async {
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      return await ref.read(notificationServiceProvider).requestPermission();
    } finally {
      busy.end();
    }
  }

  Future<bool> setType(NotificationType type, bool value) => _save(
    (s) => switch (type) {
      NotificationType.hibpLeak => s.copyWith(hibpLeakAlertEnabled: value),
      NotificationType.weakReused => s.copyWith(weakReusedAlertEnabled: value),
      NotificationType.masterPasswordReminder => s.copyWith(
        masterPasswordReminderEnabled: value,
      ),
      NotificationType.pairingRequest => s.copyWith(
        pairingRequestAlertEnabled: value,
      ),
      NotificationType.legacyInactivityWarning => s.copyWith(
        legacyInactivityWarningEnabled: value,
      ),
      NotificationType.legacyActivation => s.copyWith(
        legacyActivationAlertEnabled: value,
      ),
      NotificationType.syncCompleted => s.copyWith(
        syncCompletedAlertEnabled: value,
      ),
      NotificationType.cloudBackupReminder => s.copyWith(
        cloudBackupReminderEnabled: value,
      ),
    },
  );

  Future<bool> setHibpIntervalHours(int hours) =>
      _save((s) => s.copyWith(hibpCheckIntervalHours: hours));

  Future<bool> setWeakReusedIntervalHours(int hours) =>
      _save((s) => s.copyWith(weakReusedReminderIntervalHours: hours));

  Future<bool> setMasterReminderDays(int days) =>
      _save((s) => s.copyWith(masterPasswordReminderDays: days));

  Future<bool> setCloudBackupReminderDays(int days) =>
      _save((s) => s.copyWith(cloudBackupReminderDays: days));

  Future<bool> setQuietHoursEnabled(bool value) =>
      _save((s) => s.copyWith(quietHoursEnabled: value));

  Future<bool> setQuietHoursStart(int minutes) =>
      _save((s) => s.copyWith(quietHoursStartMinutes: minutes));

  Future<bool> setQuietHoursEnd(int minutes) =>
      _save((s) => s.copyWith(quietHoursEndMinutes: minutes));

  Future<void> runHibp() => _run(
    NotificationsCheck.hibp,
    () => ref.read(notificationSchedulerProvider).runHibpNow(),
    requiresUnlock: true,
  );

  Future<void> runWeakReused() => _run(
    NotificationsCheck.weakReused,
    () => ref.read(notificationSchedulerProvider).runWeakReusedNow(),
    requiresUnlock: true,
  );

  Future<void> runReminders() => _run(
    NotificationsCheck.reminders,
    () => ref.read(notificationSchedulerProvider).runRemindersNow(),
  );

  Future<bool> _save(AppSettings Function(AppSettings) mutate) async {
    final repo = ref.read(settingsRepositoryProvider);
    try {
      final current = await repo.get();
      await repo.save(mutate(current));
      if (!ref.mounted) return true;
      ref.invalidate(settingsControllerProvider);
      // Перерегистрация фонового планировщика под новые настройки.
      await ref.read(notificationSchedulerProvider).applySettings();
      return true;
    } catch (e) {
      AppLogger.error('Notification settings save failed (${e.runtimeType})');
      return false;
    }
  }

  Future<void> _run(
    NotificationsCheck kind,
    Future<void> Function() action, {
    bool requiresUnlock = false,
  }) async {
    if (state.isBusy) return;
    if (requiresUnlock &&
        ref.read(sessionControllerProvider) is! SessionUnlocked) {
      state = const NotificationsState(
        messageKey: 'notificationsUnlockRequired',
        isError: true,
      );
      return;
    }
    state = NotificationsState(running: kind);
    try {
      await action();
      if (!ref.mounted) return;
      state = const NotificationsState(messageKey: 'notificationsCheckDone');
    } catch (e) {
      AppLogger.warning('Manual notification check failed (${e.runtimeType})');
      if (!ref.mounted) return;
      state = const NotificationsState(
        messageKey: 'notificationsCheckFailed',
        isError: true,
      );
    }
  }
}
