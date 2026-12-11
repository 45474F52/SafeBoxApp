import 'dart:io';

import 'package:flutter/services.dart';
import 'package:safebox/core/logging/app_logger.dart';

/// Android Wi-Fi драйвер фильтрует multicast без WifiManager.MulticastLock.
/// На desktop — no-op. Ошибки канала не роняют discovery (degraded mode).
final class MulticastLock {
  MulticastLock({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('safebox/sync_multicast');

  final MethodChannel _channel;
  bool _held = false;

  Future<void> acquire() async {
    if (!Platform.isAndroid || _held) return;
    try {
      await _channel.invokeMethod<bool>('acquire');
      _held = true;
    } on PlatformException catch (e) {
      // Без лока работаем через broadcast-fallback (degraded).
      AppLogger.warning('MulticastLock acquire failed (${e.code})');
    } on MissingPluginException {
      AppLogger.warning('MulticastLock: native handler missing');
    }
  }

  Future<void> release() async {
    if (!_held) return;
    _held = false;
    try {
      await _channel.invokeMethod<bool>('release');
    } on PlatformException {
      // best effort
    } on MissingPluginException {
      // best effort
    }
  }
}
