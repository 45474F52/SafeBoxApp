import 'dart:io';

import 'package:flutter/services.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/platform/privacy_cover.dart';

final class PrivacyCoverImpl implements PrivacyCover {
  static const _channel = MethodChannel('safebox/privacy');

  @override
  Future<bool> setEnabled(bool enabled) async {
    if (!Platform.isAndroid) return true;
    try {
      await _channel.invokeMethod<void>('setEnabled', {'enabled': enabled});
      return true;
    } on MissingPluginException {
      return true;
    } on PlatformException catch (e) {
      AppLogger.warning('Privacy cover setEnabled failed (${e.code})');
      return false;
    }
  }
}
