import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/notes/application/notes_list_controller.dart';
import 'package:safebox/features/notes/application/notes_list_state.dart';

class NotesSelectionHeader extends ConsumerWidget {
  const NotesSelectionHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(notesListControllerProvider.notifier);
    final (:selectedCount, :isAllSelected) = ref.watch(
      notesListControllerProvider.select(
        (s) => s.value is NotesListLoaded
            ? (
                selectedCount: (s.value as NotesListLoaded).selectedIds.length,
                isAllSelected: (s.value as NotesListLoaded).isAllSelected,
              )
            : (selectedCount: 0, isAllSelected: false),
      ),
    );

    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.close),
          tooltip: context.l10n.close,
          onPressed: controller.toggleSelectionMode,
        ),
        Expanded(
          child: Text(
            context.l10n.selectedCount(selectedCount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.select_all),
          tooltip: context.l10n.checkAll,
          onPressed: isAllSelected ? null : controller.selectAll,
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          color: Theme.of(context).colorScheme.error,
          tooltip: context.l10n.notesDelete,
          onPressed: selectedCount == 0 ? null : controller.deleteSelected,
        ),
      ],
    );
  }
}
