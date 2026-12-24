import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/notes/application/notes_list_controller.dart';
import 'package:safebox/features/notes/application/notes_list_state.dart';
import 'package:safebox/shared/widgets/app_confirm_dialog.dart';

class NotesAppBarActions extends ConsumerWidget {
  const NotesAppBarActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(notesListControllerProvider.notifier);
    final count = ref.watch(
      notesListControllerProvider.select(
        (s) => s.value is NotesListLoaded
            ? (s.value as NotesListLoaded).items.length
            : 0,
      ),
    );
    if (count == 0) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.checklist_outlined),
          tooltip: context.l10n.selection,
          onPressed: controller.toggleSelectionMode,
        ),
        IconButton(
          icon: const Icon(Icons.delete_forever),
          color: Theme.of(context).colorScheme.error,
          tooltip: context.l10n.notesDelete,
          onPressed: () => _confirmDeleteAll(context, controller, count),
        ),
      ],
    );
  }

  Future<void> _confirmDeleteAll(
    BuildContext context,
    NotesListController controller,
    int count,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AppConfirmDialog(
        title: ctx.l10n.notesDeleteAllConfirmTitle,
        message: ctx.l10n.notesDeleteAllConfirmMessage(count),
        confirmLabel: ctx.l10n.notesDelete,
        cancelLabel: ctx.l10n.cancel,
        icon: Icons.delete_forever,
        destructive: true,
      ),
    );
    if (!context.mounted || ok != true) return;
    controller.deleteAll();
  }
}
