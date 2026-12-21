import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/identities/application/identities_list_controller.dart';
import 'package:safebox/features/identities/application/identities_list_state.dart';

class IdentitiesAppBarActions extends ConsumerWidget {
  const IdentitiesAppBarActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(identitiesListControllerProvider.notifier);
    final count = ref.watch(
      identitiesListControllerProvider.select(
        (s) => s.value is IdentitiesListLoaded
            ? (s.value as IdentitiesListLoaded).items.length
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
          tooltip: context.l10n.identitiesDelete,
          onPressed: () => _confirmDeleteAll(context, controller, count),
        ),
      ],
    );
  }

  Future<void> _confirmDeleteAll(
    BuildContext context,
    IdentitiesListController controller,
    int count,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.identitiesDeleteAllConfirmTitle),
        content: Text(context.l10n.identitiesDeleteAllConfirmMessage(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.identitiesDelete),
          ),
        ],
      ),
    );
    if (!context.mounted || ok != true) return;
    controller.deleteAll();
  }
}
