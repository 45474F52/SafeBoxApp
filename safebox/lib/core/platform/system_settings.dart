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

  /// Включён ли SafeBoxAccessibilityService в системных настройках.
  static Future<bool> isAccessibilityServiceEnabled() async {
    try {
      return await _channel.invokeMethod<bool>(
            'isAccessibilityServiceEnabled',
          ) ??
          false;
    } catch (e) {
      AppLogger.warning('Accessibility status check failed (${e.runtimeType})');
      return false;
    }
  }

  /// Системные настройки специальных возможностей.
  static Future<void> openAccessibilitySettings() async {
    try {
      await _channel.invokeMethod<void>('openAccessibilitySettings');
    } catch (e) {
      AppLogger.warning(
        'Open accessibility settings failed (${e.runtimeType})',
      );
    }
  }

  /// Флаг «использовать accessibility-автозаполнение» (native prefs).
  static Future<bool> accessibilityAutofillEnabled() async {
    try {
      return await _channel.invokeMethod<bool>(
            'getAccessibilityAutofillEnabled',
          ) ??
          false;
    } catch (e) {
      AppLogger.warning('Accessibility flag read failed (${e.runtimeType})');
      return false;
    }
  }

  /// true при успехе; false — канал недоступен/ошибка.
  static Future<bool> setAccessibilityAutofillEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setAccessibilityAutofillEnabled', {
        'enabled': enabled,
      });
      return true;
    } catch (e) {
      AppLogger.warning('Accessibility flag write failed (${e.runtimeType})');
      return false;
    }
  }
}
