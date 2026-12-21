import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/cards/application/cards_list_controller.dart';
import 'package:safebox/features/cards/application/cards_list_state.dart';

class CardsAppBarActions extends ConsumerWidget {
  const CardsAppBarActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(cardsListControllerProvider.notifier);
    final count = ref.watch(
      cardsListControllerProvider.select(
        (s) => s.value is CardsListLoaded
            ? (s.value as CardsListLoaded).items.length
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
          tooltip: context.l10n.cardsDelete,
          onPressed: () => _confirmDeleteAll(context, controller, count),
        ),
      ],
    );
  }

  Future<void> _confirmDeleteAll(
    BuildContext context,
    CardsListController controller,
    int count,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.cardsDeleteAllConfirmTitle),
        content: Text(context.l10n.cardsDeleteAllConfirmMessage(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.cardsDelete),
          ),
        ],
      ),
    );
    if (!context.mounted || ok != true) return;
    controller.deleteAll();
  }
}
