import 'package:flutter_screenshot_blocker/flutter_screenshot_blocker.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/platform/screenshot_protection.dart';
import 'package:safebox/core/utils/platform_extensions.dart';

final class ScreenshotProtectionImpl implements ScreenshotProtection {
  @override
  Future<bool> setEnabled(bool enabled) async {
    if (!PlatformExtensions.isMobile) return true;
    try {
      return enabled
          ? await FlutterScreenshotBlocker.enableScreenshotBlocking()
          : await FlutterScreenshotBlocker.disableScreenshotBlocking();
    } catch (e) {
      AppLogger.error('Screenshot protection failed (${e.runtimeType})');
      return false;
    }
  }
}
