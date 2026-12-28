import 'dart:io';

import 'package:flutter/services.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/platform/screenshot_protection.dart';

/// Android: FLAG_SECURE через MainActivity (канал safebox/screenshot_protection).
/// Windows: SetWindowDisplayAffinity через flutter_window.cpp (тот же канал).
/// Linux: не поддерживается. Прочие платформы — no-op.
final class ScreenshotProtectionImpl implements ScreenshotProtection {
  static const _channel = MethodChannel('safebox/screenshot_protection');

  @override
  Future<ScreenshotProtectionStatus> setEnabled(bool enabled) async {
    if (Platform.isAndroid || Platform.isWindows) {
      try {
        final result = await _channel.invokeMethod<String>('setEnabled', {
          'enabled': enabled,
        });
        return switch (result) {
          'applied' => ScreenshotProtectionStatus.applied,
          'requiresRestart' => ScreenshotProtectionStatus.requiresRestart,
          'unsupported' => ScreenshotProtectionStatus.unsupported,
          _ => ScreenshotProtectionStatus.failed,
        };
      } catch (e) {
        AppLogger.error('Screenshot protection failed (${e.runtimeType})');
        return ScreenshotProtectionStatus.failed;
      }
    }
    if (Platform.isLinux) return ScreenshotProtectionStatus.unsupported;
    return ScreenshotProtectionStatus.applied;
  }
}
