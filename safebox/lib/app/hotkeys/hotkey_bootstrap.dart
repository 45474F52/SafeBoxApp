import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/hotkeys/hotkey_handlers.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/platform/hotkey_service.dart';
import 'package:safebox/domain/entities/hotkey_config.dart';
import 'package:safebox/domain/entities/hotkey_action.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/hotkey_labels.dart';

/// Для SnackBar-предупреждений из bootstrap (вне дерева виджетов).
final appScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Регистрация хоткеев при старте + перерегистрация при изменении настроек.
/// Unregister при teardown — в ref.onDispose у hotkeyServiceProvider.
final hotkeyBootstrapProvider = Provider<void>((ref) {
  if (!HotkeyService.isSupported) return;
  final service = ref.watch(hotkeyServiceProvider);

  Map<HotkeyAction, HotKeyConfig>? applied;
  var queue = Future<void>.value();

  void sync(Map<HotkeyAction, HotKeyConfig> next) {
    queue = queue.then((_) async {
      final handlers = ref.read(hotkeyHandlersProvider);
      final previous = applied;
      final effective = Map<HotkeyAction, HotKeyConfig>.of(next);
      final failed = <HotkeyAction>[];

      if (previous == null) {
        final rejected = await service.registerAll(next, handlers);
        for (final action in rejected) {
          effective.remove(action);
          failed.add(action);
        }
      } else {
        for (final action in HotkeyAction.values) {
          final old = previous[action];
          final updated = next[action];
          if (old == updated) continue;
          try {
            if (updated == null) {
              await service.unregister(action);
            } else {
              await service.updateHotkey(action, updated, handlers[action]!);
            }
          } catch (e) {
            AppLogger.warning('Hotkey sync failed (${e.runtimeType})');
            failed.add(action);
            // Сервис откатил регистрацию к старому сочетанию.
            if (old == null) {
              effective.remove(action);
            } else {
              effective[action] = old;
            }
          }
        }
      }
      applied = effective;
      if (failed.isNotEmpty) _notifyRegistrationFailure(failed);
    });
  }

  ref.listen(settingsControllerProvider, (_, next) {
    final settings = next.value;
    if (settings != null) sync(settings.hotkeys);
  }, fireImmediately: true);
});

void _notifyRegistrationFailure(List<HotkeyAction> failed) {
  final messenger = appScaffoldMessengerKey.currentState;
  final context = appScaffoldMessengerKey.currentContext;
  if (messenger == null || context == null) return;
  final s = context.l10n;
  final names = failed.map((a) => hotkeyActionLabel(s, a)).join(', ');
  messenger.showSnackBar(
    SnackBar(content: Text(s.hotkeyRegisterFailed(names))),
  );
}
