import 'dart:async';

import 'package:flutter/services.dart';
import 'package:safebox/app/settings/app_settings.dart';
import 'package:safebox/core/logging/app_logger.dart';

abstract final class ScreenshotService {
  static const MethodChannel _channel = MethodChannel('sb_screenshot_security');
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    AppSettings.allowScreenshots.addListener(_onSettingChanged);
    
    await _applyCurrentSetting();
    
    _isInitialized = true;
  }

  static void _onSettingChanged() {
    unawaited(_applyCurrentSetting());
  }

  static Future<void> _applyCurrentSetting() async {
    final isAllowed = AppSettings.allowScreenshots.cached;
    await setSecureScreen(!isAllowed);
  }

  static Future<void> setSecureScreen(bool secure) async {
    try {
      await _channel.invokeMethod('sb_setSecureScreen', {'sb_secure': secure});
    } catch (e) {
      AppLogger.error('Screenshot security error: $e');
    }
  }

  static Future<bool> isSecureScreen() async {
    try {
      final result = await _channel.invokeMethod('sb_getSecureScreen');
      return result as bool? ?? false;
    } catch (e) {
      return false;
    }
  }

  static void dispose() {
    AppSettings.allowScreenshots.removeListener(_onSettingChanged);
  }
}