import 'dart:io';

import 'package:flutter/services.dart';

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
    } on PlatformException {
      // Без лока работаем через broadcast-fallback.
    } on MissingPluginException {
      // Платформа без реализации.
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
