import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/sync_report.dart';
import 'package:safebox/domain/notifications/notification_preferences.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:window_manager/window_manager.dart';

/// Резолвер l10n-ключей без BuildContext. null → ключ неизвестен.
typedef NotificationL10n =
    String? Function(String key, Map<String, Object> args);

/// Native-отправка (autofill-каналы AutofillBridge). Только Android.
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

/// 8 типов уведомлений + legacy autofill/sync-error.
///
/// Android: flutter_local_notifications, каналы security/sync/reminders.
/// Desktop: local_notifier. Autofill остаётся на native-каналах (не трогаем).
///
/// Гейтинг: глобальный Switch → категория → тип; тихие часы (кроме critical);
/// pairing/sync — только когда приложение в фоне.
///
/// Разрешение POST_NOTIFICATIONS НЕ запрашивается при старте — только
/// [requestPermission] по явному включению уведомлений в настройках.
final class NotificationService {
  NotificationService({AndroidNotificationSender? androidSender})
    : _androidSender = androidSender;

  static const _idSync = 4200;
  static const _idHibp = 4210;
  static const _idWeakReused = 4211;
  static const _idMasterPassword = 4212;
  static const _idPairing = 4213;
  static const _idLegacyWarning = 4214;
  static const _idLegacyActivation = 4215;
  static const _idCloudBackup = 4216;

  static const _androidIcon = 'vpn_key_24px';
  static const _channelSecurity = 'safebox_security';
  static const _channelSync = 'safebox_sync';
  static const _channelReminders = 'safebox_reminders';

  final AndroidNotificationSender? _androidSender;

  NotificationL10n? _l10n;
  SettingsRepository? _settings;
  bool Function()? _isAppInBackground;
  DateTime Function() _now = DateTime.now;
  void Function()? _onOpenSyncReport;

  FlutterLocalNotificationsPlugin? _plugin;
  bool _ready = false;

  final Map<int, LocalNotification> _autofill = {};
  final Map<int, LocalNotification> _typed = {};
  Window? _window;

  bool get _desktop => Platform.isWindows || Platform.isLinux;
  bool get _android => Platform.isAndroid;

  /// Вызывается и из UI-изолята, и из WorkManager-изолята.
  /// Повторный вызов обновляет l10n/зависимости, но не реинициализрует плагины.
  Future<void> setup({
    required NotificationL10n l10n,
    required void Function() onOpenSyncReport,
    SettingsRepository? settings,
    bool Function()? isAppInBackground,
    DateTime Function()? now,
  }) async {
    _l10n = l10n;
    _onOpenSyncReport = onOpenSyncReport;
    _settings = settings;
    _isAppInBackground = isAppInBackground;
    if (now != null) _now = now;
    if (_ready) return;

    if (_android) {
      try {
        final plugin = FlutterLocalNotificationsPlugin();
        await plugin.initialize(
          settings: InitializationSettings(
            android: AndroidInitializationSettings(_androidIcon),
          ),
          onDidReceiveNotificationResponse: (response) {
            if (response.payload == 'sync') _onOpenSyncReport?.call();
          },
        );
        _plugin = plugin;
        _ready = true;
      } catch (e) {
        AppLogger.warning('Notification setup failed (${e.runtimeType})');
      }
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

  /// Запрос системного разрешения (Android 13+ POST_NOTIFICATIONS).
  /// Вызывается ТОЛЬКО при включении Switch в настройках уведомлений.
  /// true — можно показывать; false — отказ (объяснение показываем в UI).
  Future<bool> requestPermission() async {
    if (!_android) return true;
    try {
      final plugin = _plugin ?? FlutterLocalNotificationsPlugin();
      final android = plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) return false;
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    } catch (e) {
      AppLogger.warning(
        'Notification permission request failed (${e.runtimeType})',
      );
      return false;
    }
  }

  // ── 8 типов. Возвращают true, если уведомление реально показано ──

  Future<bool> showHibpLeak(int count) {
    if (count <= 0) return Future.value(false);
    return _emit(
      type: NotificationType.hibpLeak,
      id: _idHibp,
      title: _text('notificationHibpTitle'),
      body: _text('notificationHibpBody', {'count': count}),
    );
  }

  Future<bool> showWeakReused(int weakCount, int reusedCount) {
    if (weakCount <= 0 && reusedCount <= 0) return Future.value(false);
    final String? body;
    if (weakCount > 0 && reusedCount > 0) {
      body = _text('notificationWeakReusedBody', {
        'weak': weakCount,
        'reused': reusedCount,
      });
    } else if (weakCount > 0) {
      body = _text('notificationWeakOnlyBody', {'count': weakCount});
    } else {
      body = _text('notificationReusedOnlyBody', {'count': reusedCount});
    }
    return _emit(
      type: NotificationType.weakReused,
      id: _idWeakReused,
      title: _text('notificationWeakReusedTitle'),
      body: body,
    );
  }

  /// [reasonKey] = 'age' | 'weak'. Если обе причины — вызывающая сторона
  /// обязана передать 'age' (приоритет давности).
  Future<bool> showMasterPasswordReminder(String reasonKey, {int days = 0}) {
    final body = reasonKey == 'age'
        ? _text('notificationMasterPasswordAgeBody', {'days': days})
        : _text('notificationMasterPasswordWeakBody');
    return _emit(
      type: NotificationType.masterPasswordReminder,
      id: _idMasterPassword,
      title: _text('notificationMasterPasswordTitle'),
      body: body,
    );
  }

  Future<bool> showPairingRequest(String deviceAlias) => _emit(
    type: NotificationType.pairingRequest,
    id: _idPairing,
    title: _text('notificationPairingTitle'),
    body: _text('notificationPairingBody', {'device': deviceAlias}),
  );

  Future<bool> showLegacyInactivityWarning(int inactiveDays, int daysLeft) {
    final inactive = _text('notificationLegacyInactivePart', {
      'days': inactiveDays,
    });
    final left = _text('notificationLegacyWarningPart', {'days': daysLeft});
    return _emit(
      type: NotificationType.legacyInactivityWarning,
      id: _idLegacyWarning,
      title: _text('notificationLegacyTitle'),
      body: _join(inactive, left),
    );
  }

  Future<bool> showLegacyActivation(int inactiveDays) {
    final inactive = _text('notificationLegacyInactivePart', {
      'days': inactiveDays,
    });
    return _emit(
      type: NotificationType.legacyActivation,
      id: _idLegacyActivation,
      title: _text('notificationLegacyTitle'),
      body: _join(inactive, _text('notificationLegacyActivatedPart')),
    );
  }

  /// Только реальные изменения; при нулевых — не показываем.
  Future<bool> showSyncCompleted(SyncReport report, {String? peerAlias}) {
    final body = _syncBody(report);
    if (body == null) return Future.value(false);
    final title = peerAlias == null
        ? _text('syncNotificationCompleteTitle')
        : _text('syncNotificationCompleteTitlePeer', {'peer': peerAlias});
    return _emit(
      type: NotificationType.syncCompleted,
      id: _idSync,
      title: title,
      body: body,
      payload: 'sync',
      openSyncReport: true,
    );
  }

  Future<bool> showCloudBackupReminder(int days) => _emit(
    type: NotificationType.cloudBackupReminder,
    id: _idCloudBackup,
    title: _text('notificationCloudBackupTitle'),
    body: _text('notificationCloudBackupBody', {'days': days}),
  );

  /// Legacy-обёртка (старые вызовы с counts).
  Future<bool> showSyncComplete({
    int imported = 0,
    int updated = 0,
    int deleted = 0,
    String? peerAlias,
  }) => showSyncCompleted(
    SyncReport(imported: imported, updated: updated, deleted: deleted),
    peerAlias: peerAlias,
  );

  /// Ошибка обмена: гейтится глобальным Switch + категорией sync.
  Future<bool> showSyncError(String messageKey) async {
    final settings = await _settings?.get();
    if (settings == null ||
        !settings.notificationsEnabled ||
        !settings.syncNotificationsEnabled) {
      return false;
    }
    if (settings.inQuietHours(_now())) return false;
    return _dispatch(
      category: NotificationCategory.sync,
      id: _idSync,
      title: _text('syncNotificationErrorTitle'),
      body: _text(messageKey) ?? _text('syncErrorUnknown'),
      openSyncReport: true,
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

  // ── internals ──

  Future<bool> _emit({
    required NotificationType type,
    required int id,
    required String? title,
    required String? body,
    String? payload,
    bool openSyncReport = false,
  }) async {
    if (title == null || body == null) return false;
    final settings = await _settings?.get();
    if (settings == null || !settings.notificationAllowed(type)) return false;
    if (type.backgroundOnly && !(_isAppInBackground?.call() ?? false)) {
      return false;
    }
    if (!type.isCritical && settings.inQuietHours(_now())) return false;
    return _dispatch(
      category: type.category,
      id: id,
      title: title,
      body: body,
      payload: payload,
      openSyncReport: openSyncReport,
    );
  }

  Future<bool> _dispatch({
    required NotificationCategory category,
    required int id,
    required String? title,
    required String? body,
    String? payload,
    bool openSyncReport = false,
  }) async {
    if (!_ready || title == null || body == null) return false;
    if (title.isEmpty || body.isEmpty) return false;

    if (_android) {
      final plugin = _plugin;
      if (plugin == null) return false;
      final channel = _channel(category);
      try {
        await plugin.show(
          id: id,
          title: title,
          body: body,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              channelDescription: channel.description,
              importance: channel.importance,
              priority: channel.priority,
              icon: _androidIcon,
              autoCancel: true,
              styleInformation: BigTextStyleInformation(
                body,
                contentTitle: title,
              ),
            ),
          ),
          payload: payload,
        );
        return true;
      } catch (e) {
        AppLogger.warning('Notification show failed (${e.runtimeType})');
        return false;
      }
    }

    if (!_desktop) return false;
    try {
      await _typed.remove(id)?.close();
      final notification = LocalNotification(
        identifier: 'safebox-$pid-$id',
        title: title,
        body: body,
      );
      notification.onClick = () {
        _restoreWindow();
        if (openSyncReport) _onOpenSyncReport?.call();
      };
      _typed[id] = notification;
      await notification.show();
      return true;
    } catch (e) {
      AppLogger.warning('Notification show failed (${e.runtimeType})');
      return false;
    }
  }

  ({
    String id,
    String name,
    String description,
    Importance importance,
    Priority priority,
  })
  _channel(NotificationCategory category) {
    final (id, nameKey, descKey, importance, priority) = switch (category) {
      NotificationCategory.security => (
        _channelSecurity,
        'notificationChannelSecurity',
        'notificationChannelSecurityDescription',
        Importance.high,
        Priority.high,
      ),
      NotificationCategory.sync => (
        _channelSync,
        'notificationChannelSync',
        'notificationChannelSyncDescription',
        Importance.defaultImportance,
        Priority.defaultPriority,
      ),
      NotificationCategory.reminders => (
        _channelReminders,
        'notificationChannelReminders',
        'notificationChannelRemindersDescription',
        Importance.high,
        Priority.high,
      ),
    };
    return (
      id: id,
      name: _text(nameKey) ?? id,
      description: _text(descKey) ?? '',
      importance: importance,
      priority: priority,
    );
  }

  String? _syncBody(SyncReport report) {
    final parts = <String>[];
    void add(int value, String key) {
      if (value <= 0) return;
      final text = _text(key, {'count': value});
      if (text != null) parts.add(text);
    }

    add(report.imported, 'notificationSyncImported');
    add(report.updated, 'notificationSyncUpdated');
    add(report.deleted, 'notificationSyncDeleted');
    add(report.pushed, 'notificationSyncPushed');
    add(report.conflicts.length, 'notificationSyncConflicts');
    return parts.isEmpty ? null : parts.join(', ');
  }

  String? _join(String? a, String? b) {
    if (a == null || a.isEmpty) return b;
    if (b == null || b.isEmpty) return a;
    return '$a. $b';
  }

  String? _text(String key, [Map<String, Object> args = const {}]) =>
      _l10n?.call(key, args);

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

  void _restoreWindow() {
    try {
      final window = _resolveWindow();
      if (window == null) return;
      if (window.isMinimized) window.restore();
      window.show();
      window.focus();
    } catch (e) {
      AppLogger.warning('Notification click failed (${e.runtimeType})');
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
