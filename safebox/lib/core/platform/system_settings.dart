import 'package:flutter/services.dart';
import 'package:safebox/core/logging/app_logger.dart';

/// Открытие системных настроек приложения. Только Android.
abstract final class SystemSettings {
  static const _channel = MethodChannel('safebox/system_settings');

  /// Настройки уведомлений SafeBox в системе (Apps → SafeBox → Notifications).
  static Future<void> openNotificationSettings() async {
    try {
      await _channel.invokeMethod<void>('openNotificationSettings');
    } catch (e) {
      AppLogger.warning('Open notification settings failed (${e.runtimeType})');
    }
  }
}
