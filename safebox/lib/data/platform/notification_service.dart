import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:window_manager/window_manager.dart';

/// Резолвер l10n-ключей без BuildContext. null → ключ неизвестен.
typedef NotificationL10n =
    String? Function(String key, Map<String, Object> args);

/// Android: строки уже локализованы в Dart, native только показывает.
typedef AndroidNotificationSender =
    Future<void> Function({
      required int id,
      required String title,
      required String body,
      required bool openApp,
      required bool highPriority,
    });

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);

final class NotificationService {
  NotificationService({AndroidNotificationSender? androidSender})
    : _androidSender = androidSender;

  static const _syncNotificationId = 4200;

  final AndroidNotificationSender? _androidSender;

  NotificationL10n? _l10n;
  void Function()? _onOpenSyncReport;
  bool _ready = false;
  LocalNotification? _last;
  final Map<int, LocalNotification> _autofill = {};
  int _seq = 0;
  Window? _window;

  bool get _desktop => Platform.isWindows || Platform.isLinux;

  bool get _android => Platform.isAndroid && _androidSender != null;

  Future<void> setup({
    required NotificationL10n l10n,
    required void Function() onOpenSyncReport,
  }) async {
    if (_ready) return;
    _l10n = l10n;
    _onOpenSyncReport = onOpenSyncReport;
    if (_android) {
      _ready = true;
      return;
    }
    if (!_desktop) return;
    try {
      await localNotifier.setup(
        appName: l10n('appName', const {}) ?? 'SafeBox',
        shortcutPolicy: ShortcutPolicy.requireCreate,
      );
      _ready = true;
    } catch (e) {
      AppLogger.warning('Notification setup failed (${e.runtimeType})');
    }
  }

  Future<void> showSyncComplete({
    int imported = 0,
    int updated = 0,
    int deleted = 0,
    String? peerAlias,
  }) async {
    final title = peerAlias == null
        ? _text('syncNotificationCompleteTitle')
        : _text('syncNotificationCompleteTitlePeer', {'peer': peerAlias});
    final body = _text('syncNotificationCompleteBody', {
      'imported': imported,
      'updated': updated,
      'deleted': deleted,
    });
    await _show(title: title, body: body);
  }

  Future<void> showSyncError(String messageKey) async {
    await _show(
      title: _text('syncNotificationErrorTitle'),
      body: _text(messageKey) ?? _text('syncErrorUnknown'),
    );
  }

  /// Autofill-статусы. Один id = одно обновляемое уведомление.
  /// Строки приходят уже локализованными (ARB), ключей здесь нет.
  Future<void> showAutofill({
    required int id,
    required String title,
    required String body,
    bool openApp = false,
    bool highPriority = false,
  }) async {
    if (!_ready || title.isEmpty || body.isEmpty) return;
    if (_android) {
      await _sendAndroid(
        id: id,
        title: title,
        body: body,
        openApp: openApp,
        highPriority: highPriority,
      );
      return;
    }
    if (!_desktop) return;
    try {
      final window = _resolveWindow();
      if (!highPriority && window != null && window.isFocused) return;
      await _autofill.remove(id)?.close();
      final notification = LocalNotification(
        identifier: 'autofill-$pid-$id',
        title: title,
        body: body,
      );
      notification.onClick = _restoreWindow;
      _autofill[id] = notification;
      await notification.show();
    } catch (e) {
      AppLogger.warning('Notification show failed (${e.runtimeType})');
    }
  }

  String? _text(String key, [Map<String, Object> args = const {}]) =>
      _l10n?.call(key, args);

  Future<void> _show({String? title, String? body}) async {
    if (!_ready || title == null || body == null) return;
    if (_android) {
      await _sendAndroid(
        id: _syncNotificationId,
        title: title,
        body: body,
        openApp: true,
        highPriority: false,
      );
      return;
    }
    if (!_desktop) return;
    try {
      final window = _resolveWindow();
      if (window != null && window.isFocused) return;
      await _last?.close();
      final notification = LocalNotification(
        identifier: 'sync-$pid-${++_seq}',
        title: title,
        body: body,
      );
      notification.onClick = _restoreAndOpen;
      _last = notification;
      await notification.show();
    } catch (e) {
      AppLogger.warning('Notification show failed (${e.runtimeType})');
    }
  }

  Future<void> _sendAndroid({
    required int id,
    required String title,
    required String body,
    required bool openApp,
    required bool highPriority,
  }) async {
    final sender = _androidSender;
    if (sender == null) return;
    try {
      await sender(
        id: id,
        title: title,
        body: body,
        openApp: openApp,
        highPriority: highPriority,
      );
    } catch (e) {
      AppLogger.warning('Android notification failed (${e.runtimeType})');
    }
  }

  void _restoreAndOpen() {
    try {
      _restoreWindow();
      _onOpenSyncReport?.call();
    } catch (e) {
      AppLogger.warning('Notification click failed (${e.runtimeType})');
    }
  }

  void _restoreWindow() {
    final window = _resolveWindow();
    if (window == null) return;
    if (window.isMinimized) window.restore();
    window.show();
    window.focus();
  }

  Window? _resolveWindow() {
    if (_window != null) return _window;
    final current = WindowManager.instance.getCurrent();
    if (current != null) return _window = current;
    final all = WindowManager.instance.getAll();
    return _window = all.isEmpty ? null : all.first;
  }
}
