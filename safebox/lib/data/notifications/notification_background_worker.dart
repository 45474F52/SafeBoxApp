import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/platform/notification_l10n.dart';
import 'package:safebox/data/notifications/settings_notification_checks.dart';
import 'package:safebox/data/platform/notification_service.dart';
import 'package:safebox/data/repositories/emergency_access_repository_impl.dart';
import 'package:safebox/data/repositories/notification_state_repository_impl.dart';
import 'package:safebox/data/repositories/settings_repository_impl.dart';
import 'package:safebox/data/services/audit_logger.dart';
import 'package:safebox/data/storage/plain_json_storage.dart';
import 'package:safebox/domain/notifications/notification_preferences.dart';
import 'package:workmanager/workmanager.dart';

const _uniqueName = 'safebox.notifications.periodic';
const _taskName = 'safebox_notification_checks';

/// Точка входа WorkManager-изолята. Vault залочен → только reminders-проверки
/// (мастер-пароль, cloud backup, Digital Legacy) по plain JSON.
@pragma('vm:entry-point')
void notificationCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    try {
      final settings = SettingsRepositoryImpl(
        storage: PlainJsonStorage(fileName: 'app_settings.json'),
      );
      final current = await settings.get();
      if (!current.backgroundChecksEnabled) return true;

      final base = await getApplicationSupportDirectory();
      final instance = Platform.environment['SAFEBOX_INSTANCE'] ?? '';
      final dir = instance.isEmpty
          ? base
          : Directory('${base.path}${Platform.pathSeparator}$instance');

      final state = NotificationStateRepositoryImpl(
        storage: PlainJsonStorage(fileName: 'notification_state.json'),
      );
      final emergency = EmergencyAccessRepositoryImpl(
        configPath: '${dir.path}${Platform.pathSeparator}emergency_access.json',
        audit: AuditLoggerImpl(appSupportDir: dir),
      );

      final locale = current.locale == null
          ? PlatformDispatcher.instance.locale
          : Locale(current.locale!);
      final notifications = NotificationService();
      await notifications.setup(
        l10n: (key, args) => resolveNotificationL10n(locale, key, args),
        onOpenSyncReport: () {},
        settings: settings,
        isAppInBackground: () => true,
      );

      await SettingsNotificationChecks(
        settings: settings,
        state: state,
        emergency: emergency,
        notifications: notifications,
      ).runDue();
      return true;
    } catch (e) {
      AppLogger.warning(
        'Background notification task failed (${e.runtimeType})',
      );
      return false;
    }
  });
}

abstract final class NotificationBackgroundWorker {
  static Future<void> initialize() async {
    if (!Platform.isAndroid) return;
    try {
      await Workmanager().initialize(notificationCallbackDispatcher);
    } catch (e) {
      AppLogger.warning('Workmanager init failed (${e.runtimeType})');
    }
  }

  static Future<void> sync({required bool enabled}) async {
    if (!Platform.isAndroid) return;
    try {
      if (enabled) {
        await Workmanager().registerPeriodicTask(
          _uniqueName,
          _taskName,
          frequency: const Duration(hours: 1),
          constraints: Constraints(networkType: NetworkType.notRequired),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        );
      } else {
        await Workmanager().cancelByUniqueName(_uniqueName);
      }
    } catch (e) {
      AppLogger.warning('Workmanager sync failed (${e.runtimeType})');
    }
  }
}
