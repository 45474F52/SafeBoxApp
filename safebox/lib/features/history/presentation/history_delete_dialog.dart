import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/history/application/history_delete_progress.dart';
import 'package:safebox/features/history/application/history_list_controller.dart';

/// Блокирующий прогресс массового удаления. Закрытие — по finish или lock.
/// Итоговый snackbar и clear() — на экране (HistoryListScreen), иначе
/// результат операции теряется до показа.
class HistoryDeleteDialog extends ConsumerWidget {
  const HistoryDeleteDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sessionControllerProvider, (_, next) {
      if (next is SessionLocked && context.mounted) {
        Navigator.of(context).pop();
      }
    });

    ref.listen(historyDeleteProgressProvider, (_, next) {
      if (next != null && next.isDone && context.mounted) {
        Navigator.of(context).pop();
      }
    });

    final progress = ref.watch(historyDeleteProgressProvider);
    if (progress == null) return const SizedBox.shrink();

    final value = progress.total == 0
        ? null
        : progress.processed / progress.total;

    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(context.l10n.historyDeleteTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.historyDeleteProgress(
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
                : ref.read(historyListControllerProvider.notifier).cancelDelete,
            child: Text(
              progress.cancelRequested
                  ? context.l10n.historyDeleteCancelling
                  : context.l10n.historyDeleteCancel,
            ),
          ),
        ],
      ),
    );
  }
}
