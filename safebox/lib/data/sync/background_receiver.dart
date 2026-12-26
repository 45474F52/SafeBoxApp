import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/widgets.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:safebox/app/l10n/autofill_notification_l10n.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/repositories/settings_repository_impl.dart';
import 'package:safebox/data/services/audit_logger.dart';
import 'package:safebox/data/sync/crypto/sync_crypto_impl.dart';
import 'package:safebox/data/sync/crypto/sync_identity_store.dart';
import 'package:safebox/data/sync/discovery/discovery_service_impl.dart';
import 'package:safebox/data/sync/paired_devices_repository_impl.dart';
import 'package:safebox/data/sync/pairing/pairing_service_impl.dart';
import 'package:safebox/data/sync/receiver_heartbeat.dart';
import 'package:safebox/data/sync/transport/sync_http_client.dart';
import 'package:safebox/data/sync/transport/sync_protocol.dart';
import 'package:safebox/data/sync/transport/sync_server.dart';
import 'package:safebox/data/sync/transport/sync_session_registry.dart';
import 'package:safebox/data/storage/plain_json_storage.dart';
import 'package:safebox/domain/entities/pairing_request.dart';

@pragma('vm:entry-point')
Future<void> backgroundReceiverStart(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  AppLogger.info('[BackgroundReceiver] onStart called');

  final Directory supportDir;
  try {
    supportDir = await getApplicationSupportDirectory();
  } catch (e) {
    AppLogger.error('[BackgroundReceiver] support dir failed: $e');
    service.stopSelf();
    return;
  }

  final receiver = BackgroundReceiver();
  await receiver.start(supportDir);

  service.on('stop').listen((_) async {
    AppLogger.info('[BackgroundReceiver] stop requested');
    await receiver.stop();
    service.stopSelf();
  });
  service.on('ping').listen((_) {});
}

final class BackgroundReceiver {
  static const String _channelId = 'safebox_receiver';
  static const _monitorInterval = Duration(seconds: 3);

  SyncServer? _server;
  DiscoveryServiceImpl? _discovery;
  PairingServiceImpl? _pairing;
  SyncSessionRegistry? _registry;
  SyncHttpClient? _client;
  FlutterLocalNotificationsPlugin? _notifications;
  StreamSubscription<List<PairingRequest>>? _pairingSub;
  Timer? _monitor;
  Directory? _dir;
  bool _serverUp = false;

  int get port => _server?.port ?? 0;

  Future<void> start(Directory dir) async {
    _dir = dir;
    await _tick();
    _monitor = Timer.periodic(_monitorInterval, (_) => _tick());
  }

  Future<void> stop() async {
    _monitor?.cancel();
    _monitor = null;
    await _stopServer();
  }

  Future<void> _tick() async {
    final dir = _dir;
    if (dir == null) return;

    final mainAlive = await ReceiverHeartbeat.isMainAlive(dir);
    if (mainAlive && _serverUp) {
      AppLogger.info('[BackgroundReceiver] main transport alive → dormant');
      await _stopServer();
      return;
    }
    if (!mainAlive && !_serverUp) {
      await _startServer(dir);
    }
  }

  Future<void> _startServer(Directory dir) async {
    try {
      final settings = SettingsRepositoryImpl(
        storage: PlainJsonStorage(fileName: 'app_settings.json'),
      );
      final current = await settings.get();
      if (!current.crossDeviceAutofillBackgroundEnabled) return;
      if (!current.crossDeviceAutofillEnabled) return;

      AppLogger.info('[BackgroundReceiver] starting (main transport dead)');

      await _initNotifications();

      final crypto = SyncCryptoImpl(store: SyncIdentityStore());
      await crypto.identity();

      final alias = current.deviceAlias;
      final icon = current.deviceIcon;

      _registry = SyncSessionRegistry();
      _client = SyncHttpClient();

      final paired = PairedDevicesRepositoryImpl(
        storage: PlainJsonStorage(fileName: 'paired_devices.json'),
      );
      final audit = AuditLoggerImpl(appSupportDir: dir);

      _pairing = PairingServiceImpl(
        crypto: crypto,
        registry: _registry!,
        client: _client!,
        paired: paired,
        alias: () => alias,
        deviceIcon: () => icon,
        port: () => _server?.port ?? SyncProtocol.preferredHttpPort,
      );

      _server = SyncServer(
        crypto: crypto,
        pairing: _pairing!,
        registry: _registry!,
        alias: () => alias,
        deviceIcon: () => icon,
        exchange: null,
        settings: settings,
        passwords: null,
        audit: audit,
        isUnlocked: () => false,
        onLookupRequest: (peerAlias, host, locked) async {
          await _showIncoming(peerAlias, host);
        },
        confirmation: null,
      );

      await _server!.start();

      _discovery = DiscoveryServiceImpl(
        crypto: crypto,
        paired: paired,
        alias: () => alias,
        deviceIcon: () => icon,
        port: () => _server!.port,
      );
      await _discovery!.start();

      _pairingSub = _pairing!.pendingRequests.listen((_) {
        // В фоне SAS не показываем
      });

      _serverUp = true;
      AppLogger.info('[BackgroundReceiver] listening on port $port');
    } catch (e) {
      AppLogger.error('[BackgroundReceiver] start failed (${e.runtimeType})');
      await _stopServer();
    }
  }

  Future<void> _stopServer() async {
    if (!_serverUp && _server == null) return;
    _serverUp = false;
    await _pairingSub?.cancel();
    _pairingSub = null;
    await _pairing?.dispose();
    await _discovery?.stop();
    await _server?.stop();
    await _registry?.destroyAll();
    _client?.close();
    _pairing = null;
    _discovery = null;
    _server = null;
    _registry = null;
    _client = null;
  }

  Future<void> _initNotifications() async {
    if (_notifications != null) return;
    try {
      final plugin = FlutterLocalNotificationsPlugin();
      final init = InitializationSettings(
        android: AndroidInitializationSettings('vpn_key_24px'),
      );
      final ok = await plugin.initialize(settings: init);
      _notifications = plugin;
      AppLogger.info('[BackgroundReceiver] notifications initialized: $ok');
    } catch (e) {
      AppLogger.error('[BackgroundReceiver] notifications init failed: $e');
      _notifications = null;
    }
  }

  Future<void> _showIncoming(String peerAlias, String host) async {
    final plugin = _notifications;
    if (plugin == null) {
      AppLogger.warning('[BackgroundReceiver] notifications unavailable');
      return;
    }

    // Получаем текущую системную локаль
    final locale = PlatformDispatcher.instance.locale;
    final texts = autofillNotificationTexts(locale);

    final title = texts.incomingLockedTitle;
    final body = texts.incomingLockedBody(peerAlias, host);

    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final android = AndroidNotificationDetails(
          'safebox_autofill_confirm',
          texts.confirmationTitle, // Используем локализованную строку
          channelDescription: texts.incomingLockedBody('', ''), // Fallback
          importance: Importance.high,
          priority: Priority.high,
          icon: 'vpn_key_24px',
          ongoing: false,
          autoCancel: true,
          styleInformation: BigTextStyleInformation(body, contentTitle: title),
        );

        await plugin.show(
          id: 4103,
          title: title,
          body: body,
          notificationDetails: NotificationDetails(android: android),
        );

        AppLogger.info(
          '[BackgroundReceiver] notification shown: $peerAlias → $host',
        );
        return;
      } catch (e) {
        AppLogger.warning(
          '[BackgroundReceiver] notification attempt $attempt failed '
          '(${e.runtimeType}): $e',
        );
      }
    }
  }
}

abstract final class BackgroundServiceManager {
  static const int _foregroundId = 4100;

  static Future<bool> initialize() async {
    if (!Platform.isAndroid) return false;

    final service = FlutterBackgroundService();
    try {
      // Получаем текущую локаль для FGS-уведомления
      final locale = PlatformDispatcher.instance.locale;
      final texts = autofillNotificationTexts(locale);

      await service.configure(
        androidConfiguration: AndroidConfiguration(
          onStart: backgroundReceiverStart,
          autoStart: false,
          autoStartOnBoot: true,
          isForegroundMode: true,
          notificationChannelId: BackgroundReceiver._channelId,
          initialNotificationTitle: texts.searchingTitle, // "SafeBox готов"
          initialNotificationContent:
              texts.searchingBody, // "Ожидаю запросы..."
          foregroundServiceNotificationId: _foregroundId,
        ),
        iosConfiguration: IosConfiguration(autoStart: false),
      );
      return true;
    } catch (e) {
      AppLogger.error('[BackgroundServiceManager] initialize failed: $e');
      return false;
    }
  }

  static Future<bool> start() async {
    if (!Platform.isAndroid) return false;
    final service = FlutterBackgroundService();
    final running = await service.isRunning();
    if (running) return true;
    return service.startService();
  }

  static Future<void> stop() async {
    if (!Platform.isAndroid) return;
    final service = FlutterBackgroundService();
    final running = await service.isRunning();
    if (!running) return;
    service.invoke('stop');
  }
}
