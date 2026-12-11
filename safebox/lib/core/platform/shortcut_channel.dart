import 'dart:async';

import 'package:flutter/services.dart';

/// Допустимые пути deep-link `safebox://<path>`.
abstract final class ShortcutPath {
  static const newPassword = 'new-password';
  static const scanQr = 'scan-qr';
  static const sync = 'sync';

  static const all = <String>{scanQr, newPassword, sync};
}

/// MethodChannel 'com.aes.safebox/shortcuts'.
/// Push (onShortcut) + pull (getPendingShortcut) для cold start.
final class ShortcutChannel {
  static const _channel = MethodChannel('com.aes.safebox/shortcuts');

  final _controller = StreamController<String>.broadcast();
  Stream<String> get stream => _controller.stream;

  bool _started = false;
  bool _disposed = false;

  Future<void> start() async {
    if (_started || _disposed) return;
    _started = true;

    _channel.setMethodCallHandler(_onCall);
    try {
      final pending = await _channel.invokeMethod<String>('getPendingShortcut');
      if (pending != null) _emit(pending);
      await _channel.invokeMethod<void>('ready');
    } on MissingPluginException {
      // платформа без реализации — шорткаты выключены
    } on PlatformException {
      // нативная сторона недоступна — молча деградируем
    }
  }

  Future<void> _onCall(MethodCall call) async {
    if (call.method != 'onShortcut') return;
    final args = call.arguments;
    if (args is String) _emit(args);
  }

  void _emit(String path) {
    if (_disposed || _controller.isClosed) return;
    if (!ShortcutPath.all.contains(path)) return;
    _controller.add(path);
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _channel.setMethodCallHandler(null);
    await _controller.close();
  }
}
