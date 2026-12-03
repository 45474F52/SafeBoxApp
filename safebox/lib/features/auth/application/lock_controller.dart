import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/shared/undo/undo_controller.dart';

/// Единственная точка блокировки. Прямой вызов sessionController.lock()
/// из UI запрещён: отложенные операции обязаны закоммититься до потери ключа.
/// Состояние — isLocking.
final lockControllerProvider = NotifierProvider<LockController, bool>(
  LockController.new,
);

final class LockController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> lock({LockReason reason = LockReason.manual}) async {
    if (state) return;
    if (ref.read(vaultBusyProvider)) return;
    state = true;
    final undo = ref.read(undoControllerProvider.notifier);
    try {
      try {
        await undo.flushAll();
      } on UndoFlushException {
        // Коммит не прошёл — на диске ничего не менялось. Очередь чистим:
        // колбэки держат репозитории текущей сессии, после lock они мертвы.
        // onDiscard вернёт оптимистично удалённое в UI до его размонтирования.
        while (ref.read(undoControllerProvider).operations.isNotEmpty) {
          undo.dismissTop();
        }
      }
      await ref.read(sessionControllerProvider.notifier).lock(reason: reason);
    } finally {
      state = false;
    }
  }
}
