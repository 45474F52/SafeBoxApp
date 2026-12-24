import 'package:material_ui/material_ui.dart' hide FilterChip;
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/cards/application/cards_list_state.dart';
import 'package:safebox/shared/widgets/app_filter_chip.dart';

class CardsActiveChips extends StatelessWidget {
  const CardsActiveChips({
    super.key,
    required this.filters,
    required this.onClearBank,
    required this.onClearExpiring,
  });

  final CardsListFilters filters;
  final VoidCallback onClearBank;
  final VoidCallback onClearExpiring;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];
    if (filters.selectedBank != null) {
      chips.add(
        AppFilterChip(label: filters.selectedBank!, onDeleted: onClearBank),
      );
    }
    if (filters.expiringOnly) {
      chips.add(
        AppFilterChip(
          label: context.l10n.cardsFilterExpiring,
          onDeleted: onClearExpiring,
        ),
      );
    }
    if (chips.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: chips),
      ),
    );
  }
}
