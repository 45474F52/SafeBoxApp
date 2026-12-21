import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/app/router/app_router.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/hotkey_action.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/auth/application/lock_controller.dart';
import 'package:safebox/shared/hotkeys/new_entry_request.dart';
import 'package:window_manager/window_manager.dart';

/// Маппинг «действие → обработчик». HotkeyService остаётся техническим.
final hotkeyHandlersProvider = Provider<Map<HotkeyAction, void Function()>>((
  ref,
) {
  // In-app хоткеи не консьюмят ввод: без guard Ctrl+N в форме
  // редактирования уведёт на другой экран.
  bool typing() {
    final focus = FocusManager.instance.primaryFocus;
    final context = focus?.context;
    if (context == null) return false;
    if (context.widget is EditableText) return true;
    return context.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  bool unlocked() => ref.read(sessionControllerProvider) is SessionUnlocked;

  void togglePalette() {
    if (typing() || !unlocked()) return;
    final router = ref.read(appRouterProvider);
    final path = router.routerDelegate.currentConfiguration.uri.path;
    if (path == '/vault/search') {
      router.pop();
      return;
    }
    router.push('/vault/search');
  }

  void newEntry() {
    if (typing() || !unlocked()) return;
    ref.read(newEntryRequestProvider.notifier).request();
  }

  void back() {
    final router = ref.read(appRouterProvider);
    if (router.canPop()) router.pop();
  }

  void showWindow() {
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

  Future<void> lockAndShow() async {
    showWindow();
    // Vault уже заблокирован — no-op, окно логина показано.
    if (!unlocked()) return;
    await ref.read(lockControllerProvider.notifier).lock();
  }

  return {
    HotkeyAction.lockVault: () => unawaited(lockAndShow()),
    HotkeyAction.newEntry: newEntry,
    HotkeyAction.focusSearch: togglePalette,
    HotkeyAction.showWindow: showWindow,
    HotkeyAction.goBack: back,
  };
});
