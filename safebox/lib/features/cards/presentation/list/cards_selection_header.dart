import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/cards/application/cards_list_controller.dart';
import 'package:safebox/features/cards/application/cards_list_state.dart';

class CardsSelectionHeader extends ConsumerWidget {
  const CardsSelectionHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(cardsListControllerProvider.notifier);
    final (:selectedCount, :isAllSelected) = ref.watch(
      cardsListControllerProvider.select(
        (s) => s.value is CardsListLoaded
            ? (
                selectedCount: (s.value as CardsListLoaded).selectedIds.length,
                isAllSelected: (s.value as CardsListLoaded).isAllSelected,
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
          tooltip: context.l10n.cardsDelete,
          onPressed: selectedCount == 0 ? null : controller.deleteSelected,
        ),
      ],
    );
  }
}
