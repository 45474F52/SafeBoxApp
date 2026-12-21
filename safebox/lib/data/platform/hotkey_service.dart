import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:safebox/core/error/hotkey_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/hotkey_config.dart';
import 'package:safebox/domain/entities/hotkey_action.dart';

/// Регистрация хоткеев через hotkey_manager. Только Windows/Linux,
/// на остальных платформах методы — no-op. Все операции сериализованы,
/// чтобы параллельные register/unregister не гонялись.
final class HotkeyService {
  static bool get isSupported => Platform.isWindows || Platform.isLinux;

  final Map<HotkeyAction, _Registration> _registered = {};
  Future<void> _queue = Future<void>.value();
  bool _disposed = false;

  /// Регистрирует все сочетания. Возвращает действия, которые ОС отклонила.
  Future<List<HotkeyAction>> registerAll(
    Map<HotkeyAction, HotKeyConfig> configs,
    Map<HotkeyAction, void Function()> handlers,
  ) => _serialized(() async {
    await _unregisterAllLocked();
    if (!isSupported || _disposed) return const <HotkeyAction>[];
    final failed = <HotkeyAction>[];
    for (final entry in configs.entries) {
      final handler = handlers[entry.key];
      if (handler == null) continue;
      try {
        await _registerLocked(entry.key, entry.value, handler);
      } catch (e) {
        // Комбинация занята ОС/другим приложением — не роняем старт.
        AppLogger.warning('Hotkey register failed (${e.runtimeType})');
        failed.add(entry.key);
      }
    }
    return failed;
  });

  Future<void> unregisterAll() => _serialized(_unregisterAllLocked);

  Future<void> unregister(HotkeyAction action) =>
      _serialized(() => _unregisterLocked(action));

  /// Unregister старого → register нового. Если ОС не приняла новое —
  /// восстанавливает старое и бросает [HotkeyRegistrationException].
  Future<void> updateHotkey(
    HotkeyAction action,
    HotKeyConfig config,
    void Function() handler,
  ) => _serialized(() async {
    if (!isSupported || _disposed) return;
    final old = _registered[action];
    await _unregisterLocked(action);
    try {
      await _registerLocked(action, config, handler);
    } catch (e) {
      AppLogger.warning('Hotkey update failed (${e.runtimeType})');
      if (old != null) {
        try {
          await _registerLocked(action, old.config, old.handler);
        } catch (_) {
          // Старое сочетание тоже больше не доступно — остаёмся без него.
        }
      }
      throw HotkeyRegistrationException(action.name);
    }
  });

  Future<void> dispose() async {
    _disposed = true;
    await unregisterAll();
  }

  Future<void> _unregisterAllLocked() async {
    if (!isSupported) return;
    final registrations = _registered.values.toList();
    _registered.clear();
    for (final registration in registrations) {
      try {
        await hotKeyManager.unregister(registration.hotKey);
      } catch (e) {
        AppLogger.warning('Hotkey unregister failed (${e.runtimeType})');
      }
    }
  }

  Future<void> _unregisterLocked(HotkeyAction action) async {
    if (!isSupported) return;
    final registration = _registered.remove(action);
    if (registration == null) return;
    try {
      await hotKeyManager.unregister(registration.hotKey);
    } catch (e) {
      AppLogger.warning('Hotkey unregister failed (${e.runtimeType})');
    }
  }

  Future<void> _registerLocked(
    HotkeyAction action,
    HotKeyConfig config,
    void Function() handler,
  ) async {
    final hotKey = _toHotKey(action, config);
    await hotKeyManager.register(hotKey, keyDownHandler: (_) => handler());
    _registered[action] = _Registration(hotKey, config, handler);
  }

  HotKey _toHotKey(HotkeyAction action, HotKeyConfig config) {
    PhysicalKeyboardKey? physical;
    for (final key in PhysicalKeyboardKey.knownPhysicalKeys) {
      if (key.usbHidUsage == config.keyCode) {
        physical = key;
        break;
      }
    }
    if (physical == null) throw HotkeyRegistrationException(action.name);
    return HotKey(
      key: physical,
      modifiers: [
        for (final modifier in config.modifiers)
          switch (modifier) {
            HotkeyModifier.control => HotKeyModifier.control,
            HotkeyModifier.shift => HotKeyModifier.shift,
            HotkeyModifier.alt => HotKeyModifier.alt,
            HotkeyModifier.meta => HotKeyModifier.meta,
          },
      ],
      scope: switch (action) {
        HotkeyAction.lockVault || HotkeyAction.showWindow => HotKeyScope.system,
        _ => HotKeyScope.inapp,
      },
    );
  }

  Future<T> _serialized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        completer.complete(await action());
      } catch (e, s) {
        completer.completeError(e, s);
      }
    });
    return completer.future;
  }
}

final class _Registration {
  const _Registration(this.hotKey, this.config, this.handler);

  final HotKey hotKey;
  final HotKeyConfig config;
  final void Function() handler;
}
