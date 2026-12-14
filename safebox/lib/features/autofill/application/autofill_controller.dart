import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/data/autofill/named_pipe_server.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/session/session_providers.dart';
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
  DateTime? _lastUnlockAttempt;
  bool _syncing = false;
  bool _pending = false;

  @override
  AutofillStatus build() {
    ref.onDispose(() {
      _server?.stop();
      _deleteDiscovery();
    });
    if (!PlatformExtensions.isDesktop) return AutofillStatus.disabled;

    ref.listen(settingsControllerProvider, (_, _) => _sync());
    ref.listen(sessionControllerProvider, (_, _) => _sync());
    Future.microtask(_sync);
    return AutofillStatus.stopped;
  }

  Future<void> _sync() async {
    if (_syncing) {
      _pending = true;
      return;
    }
    _syncing = true;
    try {
      do {
        _pending = false;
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

  Future<Map<String, dynamic>> _lookup(String url) async {
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) {
      return {'error': 'locked'};
    }

    try {
      final items = await ref.read(passwordsRepositoryProvider).getAll();
      final matched = items
          .where((i) => AutofillMatcher.matches(url, i.url))
          .take(kAutofillMaxResults);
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
