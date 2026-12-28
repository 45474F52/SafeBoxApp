import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/otp/otp_link_dispatcher.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/app/router/app_router.dart';
import 'package:safebox/app/scanner/scan_dispatcher.dart';
import 'package:safebox/core/platform/shortcut_channel.dart';
import 'package:safebox/domain/session/session_state.dart';

/// keepAlive: живёт всё время процесса (Android-only, биндится в ShortcutBootstrap).
final shortcutHandlerProvider = Provider<ShortcutHandler>((ref) {
  final handler = ShortcutHandler(
    router: ref.watch(appRouterProvider),
    channel: ShortcutChannel(),
    openScanner: () => ref.read(scanDispatcherProvider).openScanner(),
    isUnlocked: () => ref.read(sessionControllerProvider) is SessionUnlocked,
    onOtpLink: (uri) => ref.read(otpLinkDispatcherProvider).handle(uri),
  );
  ref.listen<SessionState>(sessionControllerProvider, (_, next) {
    if (next is SessionUnlocked) {
      handler.onUnlocked();
      ref.read(otpLinkDispatcherProvider).onUnlocked();
    } else {
      handler.onLocked();
      ref.read(otpLinkDispatcherProvider).onLocked();
    }
  });
  ref.onDispose(handler.dispose);
  return handler;
});

final class ShortcutHandler {
  ShortcutHandler({
    required GoRouter router,
    required ShortcutChannel channel,
    required Future<void> Function() openScanner,
    required bool Function() isUnlocked,
    required void Function(String uri) onOtpLink,
  }) : _router = router,
       _channel = channel,
       _openScanner = openScanner,
       _isUnlocked = isUnlocked,
       _onOtpLink = onOtpLink;

  static const _newPasswordRoute = '/vault/passwords/edit';
  static const _scanRoute = '/vault/scan';
  static const _syncRoute = '/vault/sync';
  static const _otpRoute = '/vault/otp';
  static const _vaultRoute = '/vault/passwords';
  static const _loginRoute = '/login';
  static const _splashRoute = '/';

  final GoRouter _router;
  final ShortcutChannel _channel;
  final Future<void> Function() _openScanner;
  final bool Function() _isUnlocked;
  final void Function(String uri) _onOtpLink;

  StreamSubscription<String>? _sub;
  StreamSubscription<String>? _otpAuthSub;
  String? _pendingRoute;
  bool _disposed = false;

  Future<void> start() async {
    if (_disposed || _sub != null) return;
    _sub = _channel.stream.listen(handle);
    _otpAuthSub = _channel.otpAuthStream.listen((uri) {
      if (!_disposed) _onOtpLink(uri);
    });
    await _channel.start();
  }

  void handle(String path) {
    if (_disposed) return;
    switch (path) {
      case ShortcutPath.newPassword:
        _open(_newPasswordRoute, stacked: false);
      case ShortcutPath.sync:
        _open(_syncRoute, stacked: false);
      case ShortcutPath.scanQr:
        _open(_scanRoute, stacked: true);
      case ShortcutPath.otp:
        _open(_otpRoute, stacked: false);
    }
  }

  /// Вызывается после успешного unlock — доигрываем отложенный шорткат.
  void onUnlocked() {
    final route = _pendingRoute;
    if (route == null) return;
    _pendingRoute = null;
    // Двойной post-frame: первый — после того как redirect применил /vault,
    // второй — гарантированно после построения дерева для новой ветки.
    _afterFrame(() {
      _afterFrame(() {
        _navigate(route, stacked: route == _scanRoute);
      });
    });
  }

  void onLocked() => _pendingRoute = null;

  void _open(String route, {required bool stacked}) {
    if (_isUnlocked()) {
      _afterFrame(() => _navigate(route, stacked: stacked));
      return;
    }
    // Заблокирован: запоминаем цель, показываем логин.
    _pendingRoute = route;
    if (_currentPath != _splashRoute) _router.go(_loginRoute);
  }

  void _navigate(String route, {required bool stacked}) {
    if (_disposed) return;
    if (!_isUnlocked()) {
      _pendingRoute = route;
      return;
    }
    if (route == _scanRoute) {
      // Диспетчер сам подложит vault и обработает результат скана.
      unawaited(
        _openScanner().catchError((Object e, StackTrace st) {
          debugPrint('ShortcutHandler: openScanner failed: $e\n$st');
        }),
      );
      return;
    }
    if (_currentPath == route) return; // анти-дубль при повторном нажатии
    if (stacked) {
      // Сканер вне shell: подкладываем vault, чтобы back возвращался в хранилище.
      if (!_currentPath.startsWith('/vault')) _router.go(_vaultRoute);
      _router.push(route);
    } else {
      // edit — дочерний роут ветки: go строит стек list → edit.
      _router.go(route);
    }
  }

  String get _currentPath => _router.routeInformationProvider.value.uri.path;

  void _afterFrame(void Function() action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) action();
    });
    // addPostFrameCallback не планирует кадр — на простаивающем UI
    // (уже разблокированное приложение) колбэк иначе не вызовется.
    WidgetsBinding.instance.scheduleFrame();
  }

  void dispose() {
    _disposed = true;
    _pendingRoute = null;
    unawaited(_sub?.cancel());
    _sub = null;
    unawaited(_otpAuthSub?.cancel());
    _otpAuthSub = null;
    unawaited(_channel.dispose());
  }
}
