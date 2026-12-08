import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:safebox/app/router/app_router.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/auth/application/lock_controller.dart';
import 'package:window_manager/window_manager.dart';

class DesktopHotkeys extends ConsumerStatefulWidget {
  const DesktopHotkeys({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DesktopHotkeys> createState() => _DesktopHotkeysState();
}

class _DesktopHotkeysState extends ConsumerState<DesktopHotkeys> {
  static const Map<String, String> _editRoutes = {
    '/vault/passwords': '/vault/passwords/edit',
    '/vault/otp': '/vault/otp/edit',
    '/vault/cards': '/vault/cards/edit',
    '/vault/notes': '/vault/notes/edit',
    '/vault/identities': '/vault/identities/edit',
  };

  final List<HotKey> _registered = [];
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    if (PlatformExtensions.isDesktop) unawaited(_registerAll());
  }

  @override
  void dispose() {
    _disposed = true;
    for (final key in _registered) {
      unawaited(_unregister(key));
    }
    _registered.clear();
    super.dispose();
  }

  Future<void> _unregister(HotKey key) async {
    try {
      await hotKeyManager.unregister(key);
    } catch (e) {
      AppLogger.warning('Hotkey unregister failed (${e.runtimeType})');
    }
  }

  Future<void> _registerAll() async {
    final specs = <(HotKey, void Function())>[
      (
        HotKey(
          key: PhysicalKeyboardKey.keyL,
          modifiers: [HotKeyModifier.control, HotKeyModifier.shift],
          scope: HotKeyScope.system,
        ),
        () => unawaited(_lockAndShow()),
      ),
      (
        HotKey(
          key: PhysicalKeyboardKey.keyF,
          modifiers: [HotKeyModifier.control, HotKeyModifier.shift],
          scope: HotKeyScope.inapp,
        ),
        _togglePalette,
      ),
      (
        HotKey(
          key: PhysicalKeyboardKey.keyK,
          modifiers: [HotKeyModifier.control],
          scope: HotKeyScope.inapp,
        ),
        _togglePalette,
      ),
      (
        HotKey(
          key: PhysicalKeyboardKey.keyN,
          modifiers: [HotKeyModifier.control],
          scope: HotKeyScope.inapp,
        ),
        _newEntry,
      ),
    ];

    for (final (key, handler) in specs) {
      if (_disposed) return;
      try {
        await hotKeyManager.register(key, keyDownHandler: (_) => handler());
        _registered.add(key);
      } catch (e) {
        // Комбинация занята ОС/другим приложением — не роняем старт.
        AppLogger.warning('Hotkey register failed (${e.runtimeType})');
      }
    }
  }

  /// In-app хоткеи не консьюмят ввод: без guard Ctrl+N в форме
  /// редактирования уведёт на другой экран.
  bool get _typing {
    final focus = FocusManager.instance.primaryFocus;
    final context = focus?.context;
    if (context == null) return false;
    if (context.widget is EditableText) return true;
    return context.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  bool get _unlocked => ref.read(sessionControllerProvider) is SessionUnlocked;

  void _togglePalette() {
    if (_typing || !_unlocked) return;
    final router = ref.read(appRouterProvider);
    final path = router.routerDelegate.currentConfiguration.uri.path;
    if (path == '/vault/search') {
      router.pop();
      return;
    }
    router.push('/vault/search');
  }

  void _newEntry() {
    if (_typing || !_unlocked) return;
    final route = _newEntryRoute();
    if (route == null) return;
    ref.read(appRouterProvider).push(route);
  }

  String? _newEntryRoute() {
    var path = ref
        .read(appRouterProvider)
        .routerDelegate
        .currentConfiguration
        .uri
        .path;

    // /vault/cards/edit → /vault/cards (новая запись того же типа).
    if (path.endsWith('/edit')) {
      path = path.substring(0, path.length - '/edit'.length);
    }

    final exact = _editRoutes[path];
    if (exact != null) return exact;

    // Вложенные маршруты ветки: /vault/otp/scan → /vault/otp/edit.
    for (final entry in _editRoutes.entries) {
      if (path.startsWith('${entry.key}/')) return entry.value;
    }
    return null;
  }

  Future<void> _lockAndShow() async {
    _showWindow();
    if (!mounted || !_unlocked) return;
    await ref.read(lockControllerProvider.notifier).lock();
  }

  void _showWindow() {
    try {
      final all = WindowManager.instance.getAll();
      final window =
          WindowManager.instance.getCurrent() ??
          (all.isEmpty ? null : all.first);
      if (window == null) return;
      if (window.isMinimized) window.restore();
      window.show();
      window.focus();
    } catch (e) {
      AppLogger.warning('Hotkey window restore failed (${e.runtimeType})');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
