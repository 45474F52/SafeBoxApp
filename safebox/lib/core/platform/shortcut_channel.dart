import 'dart:async';

import 'package:flutter/services.dart';

/// Допустимые пути deep-link `safebox://<path>`.
abstract final class ShortcutPath {
  static const newPassword = 'new-password';
  static const scanQr = 'scan-qr';
  static const sync = 'sync';
  static const otp = 'otp';

  static const all = <String>{scanQr, newPassword, sync, otp};
}

/// MethodChannel 'com.aes.safebox/shortcuts'.
/// Push (onShortcut/onOtpAuthLink) + pull (getPending*) для cold start.
final class ShortcutChannel {
  static const _channel = MethodChannel('com.aes.safebox/shortcuts');
  static const _maxOtpAuthLength = 4096;

  final _controller = StreamController<String>.broadcast();
  Stream<String> get stream => _controller.stream;

  final _otpAuthController = StreamController<String>.broadcast();

  /// Входящие otpauth://totp|hotp ссылки. URI не логируется.
  Stream<String> get otpAuthStream => _otpAuthController.stream;

  bool _started = false;
  bool _disposed = false;

  Future<void> start() async {
    if (_started || _disposed) return;
    _started = true;

    _channel.setMethodCallHandler(_onCall);
    try {
      final pending = await _channel.invokeMethod<String>('getPendingShortcut');
      if (pending != null) _emit(pending);
      final pendingOtp = await _channel.invokeMethod<String>(
        'getPendingOtpAuth',
      );
      if (pendingOtp != null) _emitOtpAuth(pendingOtp);
      await _channel.invokeMethod<void>('ready');
    } on MissingPluginException {
      // платформа без реализации — шорткаты выключены
    } on PlatformException {
      // нативная сторона недоступна — молча деградируем
    }
  }

  Future<void> _onCall(MethodCall call) async {
    final args = call.arguments;
    switch (call.method) {
      case 'onShortcut':
        if (args is String) _emit(args);
      case 'onOtpAuthLink':
        if (args is String) _emitOtpAuth(args);
    }
  }

  void _emit(String path) {
    if (_disposed || _controller.isClosed) return;
    if (!ShortcutPath.all.contains(path)) return;
    _controller.add(path);
  }

  void _emitOtpAuth(String uri) {
    if (_disposed || _otpAuthController.isClosed) return;
    if (uri.isEmpty || uri.length > _maxOtpAuthLength) return;
    final parsed = Uri.tryParse(uri);
    if (parsed == null) return;
    if (parsed.scheme.toLowerCase() != 'otpauth') return;
    final host = parsed.host.toLowerCase();
    if (host != 'totp' && host != 'hotp') return;
    _otpAuthController.add(uri);
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _channel.setMethodCallHandler(null);
    await _controller.close();
    await _otpAuthController.close();
  }
}
