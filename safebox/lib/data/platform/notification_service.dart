import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:window_manager/window_manager.dart';

/// Резолвер l10n-ключей без BuildContext. null → ключ неизвестен.
typedef NotificationL10n =
    String? Function(String key, Map<String, Object> args);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);

final class NotificationService {
  NotificationL10n? _l10n;
  void Function()? _onOpenSyncReport;
  bool _ready = false;
  LocalNotification? _last;
  int _seq = 0;

  Window? _window;

  bool get _supported => Platform.isWindows || Platform.isLinux;

  Future<void> setup({
    required NotificationL10n l10n,
    required void Function() onOpenSyncReport,
  }) async {
    if (_ready || !_supported) return;
    _l10n = l10n;
    _onOpenSyncReport = onOpenSyncReport;
    try {
      await localNotifier.setup(
        appName: l10n('appName', const {}) ?? 'SafeBox',
        shortcutPolicy:
            ShortcutPolicy.requireCreate, // Windows: ярлык для toast
      );
      _ready = true;
    } catch (e) {
      AppLogger.warning('Notification setup failed: $e');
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

  String? _text(String key, [Map<String, Object> args = const {}]) =>
      _l10n?.call(key, args);

  Future<void> _show({String? title, String? body}) async {
    if (!_ready || title == null || body == null) return;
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
      AppLogger.warning('Notification show failed: $e');
    }
  }

  void _restoreAndOpen() {
    try {
      final window = _resolveWindow();
      if (window == null) return;
      if (window.isMinimized) window.restore();
      window.show();
      window.focus();
      _onOpenSyncReport?.call();
    } catch (e) {
      AppLogger.warning('Notification click failed: $e');
    }
  }

  Window? _resolveWindow() {
    if (_window != null) return _window;
    final current = WindowManager.instance.getCurrent();
    if (current != null) return _window = current;
    final all = WindowManager.instance.getAll();
    return _window = all.isEmpty ? null : all.first;
  }
}
