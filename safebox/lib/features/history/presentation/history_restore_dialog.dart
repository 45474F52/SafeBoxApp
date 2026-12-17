import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/domain/session/session_state.dart';

import '../application/history_list_controller.dart';
import '../application/history_restore_progress.dart';

/// Блокирующий прогресс массового восстановления. Закрытие — только
/// контроллером (finish) или при lock; back/тап мимо заблокированы.
class HistoryRestoreDialog extends ConsumerWidget {
  const HistoryRestoreDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Lock во время восстановления: роутер уводит на /login — диалог закрываем.
    ref.listen(sessionControllerProvider, (_, next) {
      if (next is SessionLocked && context.mounted) {
        Navigator.of(context).pop();
      }
    });

    final progress = ref.watch(historyRestoreProgressProvider);
    if (progress == null) return const SizedBox.shrink();

    final value = progress.total == 0
        ? null
        : progress.processed / progress.total;

    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(context.l10n.historyRestoreTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.historyRestoreProgress(
                progress.processed,
                progress.total,
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(value: value),
          ],
        ),
        actions: [
          TextButton(
            onPressed: progress.cancelRequested
                ? null
                : ref
                      .read(historyListControllerProvider.notifier)
                      .cancelRestore,
            child: Text(
              progress.cancelRequested
                  ? context.l10n.historyRestoreCancelling
                  : context.l10n.historyRestoreCancel,
            ),
          ),
        ],
      ),
    );
  }
}
