import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/history/application/history_list_controller.dart';
import 'package:safebox/features/history/application/history_list_state.dart';
import 'package:safebox/features/history/presentation/history_delete_dialog.dart';

class HistorySelectionHeader extends ConsumerWidget {
  const HistorySelectionHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(historyListControllerProvider.notifier);
    final (:selectedCount, :isAllSelected) = ref.watch(
      historyListControllerProvider.select(
        (s) => s.value is HistoryListLoaded
            ? (
                selectedCount:
                    (s.value as HistoryListLoaded).selectedIds.length,
                isAllSelected: (s.value as HistoryListLoaded).isAllSelected,
              )
            : (selectedCount: 0, isAllSelected: false),
      ),
    );

    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.close),
          tooltip: context.l10n.commonClose,
          onPressed: controller.toggleSelectionMode,
        ),
        Expanded(
          child: Text(
            context.l10n.historySelectedCount(selectedCount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.select_all),
          tooltip: context.l10n.historySelectAll,
          onPressed: isAllSelected ? null : controller.selectAll,
        ),
        IconButton(
          icon: const Icon(Icons.restore),
          tooltip: context.l10n.historyRestore,
          onPressed: selectedCount == 0 ? null : controller.restoreSelected,
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          color: Theme.of(context).colorScheme.error,
          tooltip: context.l10n.historyDelete,
          onPressed: selectedCount == 0
              ? null
              : () {
                  controller.deleteSelected();
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => const HistoryDeleteDialog(),
                  );
                },
        ),
      ],
    );
  }
}
