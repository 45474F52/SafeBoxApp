import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/cards/application/cards_list_state.dart';
import 'package:safebox/shared/widgets/app_menu_chip.dart';

class CardsFilterBar extends StatelessWidget {
  const CardsFilterBar({
    super.key,
    required this.filters,
    required this.availableTags,
    required this.availableBanks,
    required this.onTagChanged,
    required this.onFavoritesToggle,
    required this.onSortChanged,
    required this.onBankChanged,
    required this.onExpiringToggle,
  });

  final CardsListFilters filters;
  final List<String> availableTags;
  final List<String> availableBanks;
  final ValueChanged<String?> onTagChanged;
  final VoidCallback onFavoritesToggle;
  final ValueChanged<CardsSortBy> onSortChanged;
  final ValueChanged<String?> onBankChanged;
  final VoidCallback onExpiringToggle;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: Text(context.l10n.cardsFilterFavorites),
            selected: filters.favoritesOnly,
            onSelected: (_) => onFavoritesToggle(),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(context.l10n.cardsFilterExpiring),
            selected: filters.expiringOnly,
            onSelected: (_) => onExpiringToggle(),
          ),
          const SizedBox(width: 8),
          AppMenuChip<String>(
            selected: filters.selectedBank,
            currentLabel:
                filters.selectedBank ?? context.l10n.cardsFilterAllBanks,
            onSelected: onBankChanged,
            options: [
              AppMenuChipOption(
                value: null,
                label: context.l10n.cardsFilterAllBanks,
              ),
              for (final b in availableBanks)
                AppMenuChipOption(value: b, label: b),
            ],
          ),
          const SizedBox(width: 8),
          AppMenuChip<String>(
            selected: filters.selectedTag,
            currentLabel:
                filters.selectedTag ?? context.l10n.cardsFilterAllTags,
            onSelected: onTagChanged,
            options: [
              AppMenuChipOption(
                value: null,
                label: context.l10n.cardsFilterAllTags,
              ),
              for (final t in availableTags)
                AppMenuChipOption(value: t, label: t),
            ],
          ),
          const SizedBox(width: 8),
          AppMenuChip<CardsSortBy>(
            selected: null,
            highlightWhenSelected: false,
            currentLabel: _sortLabel(context, filters.sortBy),
            onSelected: (v) {
              if (v != null) onSortChanged(v);
            },
            options: [
              AppMenuChipOption(
                value: CardsSortBy.nameAsc,
                label: context.l10n.cardsSortName,
              ),
              AppMenuChipOption(
                value: CardsSortBy.updatedAtDesc,
                label: context.l10n.cardsSortUpdated,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _sortLabel(BuildContext context, CardsSortBy sort) => switch (sort) {
    CardsSortBy.nameAsc => context.l10n.cardsSortName,
    CardsSortBy.updatedAtDesc => context.l10n.cardsSortUpdated,
  };
}
