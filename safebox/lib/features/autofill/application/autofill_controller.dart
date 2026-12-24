import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/autofill_notification_l10n.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/app/router/app_router.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/autofill_host.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/data/autofill/named_pipe_server.dart';
import 'package:safebox/data/platform/autofill_sync_channel.dart';
import 'package:safebox/data/platform/notification_service.dart';
import 'package:safebox/domain/autofill/autofill_remote_result.dart';
import 'package:safebox/domain/autofill/cross_device_autofill_contracts.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox_bridge/autofill_ipc.dart';
import 'package:window_manager/window_manager.dart';

enum AutofillStatus { disabled, stopped, running, error }

final autofillControllerProvider =
    NotifierProvider<AutofillController, AutofillStatus>(
      AutofillController.new,
    );

final class AutofillController extends Notifier<AutofillStatus> {
  AutofillIpcServer? _server;
  StreamSubscription<AutofillSaveRequest>? _saveSub;
  StreamSubscription<void>? _unlockSub;
  StreamSubscription<CrossDeviceAutofillLookupRequest>? _crossDeviceSub;
  DateTime? _lastUnlockAttempt;
  bool _syncing = false;
  bool _pending = false;
  bool _shuttingDown = false;
  bool _consumingPending = false;
  final Set<String> _crossDeviceInFlight = <String>{};

  @override
  AutofillStatus build() {
    ref.onDispose(() {
      _server?.stop();
      _deleteDiscovery();
      _saveSub?.cancel();
      _unlockSub?.cancel();
      _crossDeviceSub?.cancel();
    });

    if (PlatformExtensions.isMobile) {
      _setupMobileSync();
      return AutofillStatus.disabled;
    }

    ref.listen(settingsControllerProvider, (_, _) => _sync());
    ref.listen(sessionControllerProvider, (_, _) => _sync());
    Future.microtask(_sync);
    return AutofillStatus.stopped;
  }

  /// Полная остановка IPC перед завершением процесса (трей → «Выход»).
  Future<void> shutdown() async {
    _shuttingDown = true;
    await _stop();
  }

  void _setupMobileSync() {
    final sync = ref.read(autofillSyncProvider);
    final vaultDir = ref.read(appSupportDirProvider).path;

    _saveSub = sync.saveRequests.listen(_handleSaveRequest);
    _unlockSub = sync.unlockRequests.listen((_) {
      ref.read(appRouterProvider).go('/login');
    });
    _crossDeviceSub = sync.crossDeviceLookupRequests.listen((request) {
      unawaited(
        _runCrossDeviceLookup(
          request.host.isNotEmpty ? request.host : request.url,
        ),
      );
    });

    ref.listen<SessionState>(sessionControllerProvider, (prev, next) async {
      if (next is SessionUnlocked) {
        await sync.updateVaultKey(next.key, vaultDir: vaultDir);
        await sync.invalidateCache();
        await _consumePendingLookup();
      } else if (prev is SessionUnlocked) {
        await sync.clearVaultKey();
      }
    }, fireImmediately: true);
  }

  Future<void> _consumePendingLookup() async {
    if (_consumingPending) return;
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) return;
    _consumingPending = true;
    try {
      final pending = await ref
          .read(autofillSyncProvider)
          .consumePendingLookup();
      if (pending == null) return;
      await _runCrossDeviceLookup(pending.host);
    } catch (e) {
      AppLogger.warning('Autofill pending lookup failed (${e.runtimeType})');
    } finally {
      _consumingPending = false;
    }
  }

  /// Android: фоновый поиск + локальное сохранение + статус-уведомление.
  Future<void> _runCrossDeviceLookup(String rawUrl) async {
    final host = autofillHost(rawUrl);
    if (host.isEmpty) return;
    if (!_crossDeviceInFlight.add(host)) return;

    try {
      final texts = autofillNotificationTexts(ref.read(appLocaleProvider));

      if (ref.read(sessionControllerProvider) is! SessionUnlocked) {
        await _notify(
          texts.unavailableTitle,
          texts.unavailableBody,
          openApp: true,
        );
        return;
      }

      final settings = await ref.read(settingsRepositoryProvider).get();
      if (!settings.crossDeviceAutofillEnabled) {
        await _notify(texts.disabledTitle, texts.disabledBody, openApp: true);
        return;
      }

      await _notify(texts.searchingTitle, texts.searchingBody);

      final outcome = await ref
          .read(crossDeviceAutofillLookupProvider)
          .request(host);

      final result = outcome.result;
      if (result != null) {
        final saved = await _persistRemote(result);
        if (saved == null) {
          await _notify(texts.failedTitle, texts.hostBody(host));
          return;
        }
        await _notify(texts.addedTitle, texts.addedBody);
        return;
      }

      switch (outcome.reason) {
        case CrossDeviceAutofillReason.notFound:
          await _notify(texts.notFoundTitle, texts.hostBody(host));
        case CrossDeviceAutofillReason.denied:
          await _notify(texts.deniedTitle, texts.hostBody(host));
        case CrossDeviceAutofillReason.timeout:
          await _notify(texts.noAnswerTitle, texts.hostBody(host));
        case CrossDeviceAutofillReason.locked:
          await _notify(
            texts.unavailableTitle,
            texts.unavailableBody,
            openApp: true,
          );
        case CrossDeviceAutofillReason.disabled:
          await _notify(texts.disabledTitle, texts.disabledBody, openApp: true);
        case CrossDeviceAutofillReason.noSession:
          await _notify(
            texts.unavailableTitle,
            texts.unavailableBody,
            openApp: true,
          );
        case CrossDeviceAutofillReason.found:
        case CrossDeviceAutofillReason.network:
        case CrossDeviceAutofillReason.protocol:
        case CrossDeviceAutofillReason.error:
          await _notify(texts.failedTitle, texts.hostBody(host));
      }
    } catch (e) {
      AppLogger.error('Cross-device autofill failed (${e.runtimeType})');
    } finally {
      _crossDeviceInFlight.remove(host);
    }
  }

  Future<void> _notify(String title, String body, {bool openApp = false}) => ref
      .read(notificationServiceProvider)
      .showAutofill(
        id: kCrossDeviceAutofillNotificationId,
        title: title,
        body: body,
        openApp: openApp,
      );

  /// Сохранение remote-записи локально. Новый локальный id (remote id не
  /// переиспользуется — иначе конфликт identity/vector clock при sync).
  Future<PasswordItem?> _persistRemote(AutofillRemoteResult remote) async {
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) return null;

    try {
      final repo = ref.read(passwordsRepositoryProvider);
      final host = autofillHost(remote.host);
      if (host.isEmpty) return null;

      final items = await repo.getAll();
      for (final item in items) {
        if (item.deletedAt != null) continue;
        if (!AutofillMatcher.matches(host, item.url)) continue;
        if (item.login != remote.login) continue;
        return item; // дубль не создаём
      }

      final item = PasswordItem.create(
        login: remote.login,
        password: Sensitive(remote.password.value),
        url: host,
        title: remote.title.isNotEmpty
            ? remote.title
            : (remote.login.isNotEmpty ? remote.login : host),
      );

      await repo.add(item);
      await ref.read(autofillSyncProvider).invalidateCache();
      return item;
    } catch (e) {
      AppLogger.error('Autofill remote save failed (${e.runtimeType})');
      return null;
    }
  }

  Future<void> _handleSaveRequest(AutofillSaveRequest req) async {
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) {
      ref.read(appRouterProvider).go('/login');
      return;
    }
    if (req.password.isEmpty) return;

    final item = PasswordItem.create(
      login: req.username,
      password: Sensitive(req.password),
      url: req.webDomain,
      title: req.webDomain.isNotEmpty ? req.webDomain : req.username,
    );

    try {
      await ref.read(passwordsRepositoryProvider).add(item);
      await ref.read(autofillSyncProvider).invalidateCache();
    } catch (e) {
      AppLogger.error('Autofill save failed (${e.runtimeType})');
    }
  }

  Future<void> _sync() async {
    if (_shuttingDown) return;
    if (_syncing) {
      _pending = true;
      return;
    }

    _syncing = true;
    try {
      do {
        _pending = false;
        if (_shuttingDown) return;

        final enabled =
            ref.read(settingsControllerProvider).value?.autofillEnabled ??
            false;
        final want = enabled;

        if (want && _server == null) {
          await _start();
        } else if (!want && _server != null) {
          await _stop();
        }

        state = _server != null
            ? AutofillStatus.running
            : (enabled ? AutofillStatus.stopped : AutofillStatus.disabled);
      } while (_pending);
    } finally {
      _syncing = false;
    }
  }

  Future<void> _start() async {
    try {
      final server = createAutofillServer(AppLogger.error);
      await server.start(_handle);
      _server = server;
      _writeDiscovery(server);
      _writeInstall();

      try {
        final stamp = AutofillPaths.launchStampFile();
        if (stamp.existsSync()) stamp.deleteSync();
      } catch (_) {}
    } catch (e) {
      AppLogger.error('Autofill start failed (${e.runtimeType})');
      _server = null;
      state = AutofillStatus.error;
    }
  }

  Future<void> _stop() async {
    final s = _server;
    _server = null;
    _deleteDiscovery();
    _deleteInstall();

    try {
      await s?.stop();
    } catch (e) {
      AppLogger.error('Autofill stop failed (${e.runtimeType})');
    }
  }

  Future<Map<String, dynamic>> _handle(Map<String, dynamic> req) async {
    switch (req['action']) {
      case 'lookup':
        return _lookup((req['url'] as String?) ?? '');
      case 'unlock':
        return _unlock((req['masterPassword'] as String?) ?? '');
      case 'status':
        return {
          'ok': true,
          'locked': ref.read(sessionControllerProvider) is! SessionUnlocked,
        };
      case 'show':
        _showWindow();
        return {'ok': true};
      default:
        return {'error': 'unknown_action'};
    }
  }

  /// Локальный поиск первый; при пустом результате — cross-device fallback.
  /// Протокол моста не меняется: bridge получает только финальный JSON.
  Future<Map<String, dynamic>> _lookup(String url) async {
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) {
      return {'error': 'locked'};
    }

    try {
      final items = await ref.read(passwordsRepositoryProvider).getAll();
      final matched = items
          .where((i) => AutofillMatcher.matches(url, i.url))
          .take(kAutofillMaxResults)
          .toList();

      if (matched.isEmpty) {
        final remote = await ref
            .read(crossDeviceAutofillLookupProvider)
            .lookup(url);
        if (remote == null) return {'passwords': []};

        if (ref.read(sessionControllerProvider) is! SessionUnlocked) {
          return {'error': 'locked'};
        }

        final saved = await _persistRemote(remote);
        return {
          'passwords': [
            {
              'id': saved?.id ?? remote.id,
              'title': remote.title.isNotEmpty
                  ? remote.title
                  : (remote.login.isNotEmpty ? remote.login : remote.host),
              'username': remote.login,
              'password': remote.password.value,
            },
          ],
        };
      }

      return {
        'passwords': [
          for (final i in matched)
            {
              'id': i.id,
              'title': i.title.isNotEmpty
                  ? i.title
                  : (i.login.isNotEmpty ? i.login : i.url),
              'username': i.login,
              'password': i.password.value,
            },
        ],
      };
    } catch (e) {
      AppLogger.error('Autofill lookup failed (${e.runtimeType})');
      return {'error': 'lookup failed'};
    }
  }

  Future<Map<String, dynamic>> _unlock(String password) async {
    if (ref.read(sessionControllerProvider) is SessionUnlocked) {
      return {'ok': true};
    }
    if (password.isEmpty) return {'error': 'wrong_password'};

    final now = DateTime.now();
    final last = _lastUnlockAttempt;
    _lastUnlockAttempt = now;

    if (last != null &&
        now.difference(last) < const Duration(milliseconds: 1500)) {
      return {'error': 'throttled'};
    }

    try {
      final key = await ref
          .read(sessionMasterKeyProvider)
          .unlockWithPassword(password);
      await ref.read(sessionControllerProvider.notifier).unlock(key);
      return {'ok': true};
    } catch (_) {
      return {'error': 'wrong_password'};
    }
  }

  void _showWindow() {
    if (!PlatformExtensions.isDesktop) return;
    final window = WindowManager.instance.getCurrent();
    if (window == null) return;
    window.show();
    window.focus();
  }

  void _writeInstall() {
    final f = AutofillPaths.installFile();
    f.parent.createSync(recursive: true);
    f.writeAsStringSync(
      jsonEncode(
        AutofillInstall(
          appPath: Platform.resolvedExecutable,
          instance: AutofillPaths.instance,
        ).toJson(),
      ),
    );
  }

  void _deleteInstall() {
    try {
      final f = AutofillPaths.installFile();
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}
  }

  void _writeDiscovery(AutofillIpcServer s) {
    final f = AutofillPaths.discoveryFile();
    f.parent.createSync(recursive: true);
    f.writeAsStringSync(
      jsonEncode(
        AutofillEndpoint(
          transport: s.transport,
          address: s.address,
          pid: pid,
          instance: AutofillPaths.instance,
        ).toJson(),
      ),
    );
  }

  void _deleteDiscovery() {
    try {
      final f = AutofillPaths.discoveryFile();
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}
  }
}
