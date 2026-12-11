import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/cards/application/cards_list_state.dart';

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
    final strings = AppLocalizations.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: Text(strings.cardsFilterFavorites),
            selected: filters.favoritesOnly,
            onSelected: (_) => onFavoritesToggle(),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(strings.cardsFilterExpiring),
            selected: filters.expiringOnly,
            onSelected: (_) => onExpiringToggle(),
          ),
          const SizedBox(width: 8),
          _BankMenu(
            selected: filters.selectedBank,
            banks: availableBanks,
            allLabel: strings.cardsFilterAllBanks,
            onSelected: onBankChanged,
          ),
          const SizedBox(width: 8),
          _TagMenu(
            selected: filters.selectedTag,
            tags: availableTags,
            allLabel: strings.cardsFilterAllTags,
            onSelected: onTagChanged,
          ),
          const SizedBox(width: 8),
          _SortMenu(
            selected: filters.sortBy,
            onSelected: onSortChanged,
            labels: (
              nameAsc: strings.cardsSortName,
              updatedAtDesc: strings.cardsSortUpdated,
            ),
          ),
        ],
      ),
    );
  }
}

class _BankMenu extends StatelessWidget {
  const _BankMenu({
    required this.selected,
    required this.banks,
    required this.allLabel,
    required this.onSelected,
  });

  final String? selected;
  final List<String> banks;
  final String allLabel;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String?>(
      child: FilterChip(
        label: Text(selected ?? allLabel),
        selected: selected != null,
        onSelected: (_) {},
      ),
      itemBuilder: (context) => [
        PopupMenuItem<String?>(
          value: null,
          onTap: () => onSelected(null),
          child: Text(allLabel),
        ),
        ...banks.map(
          (b) => PopupMenuItem<String?>(
            value: b,
            onTap: () => onSelected(b),
            child: Text(b),
          ),
        ),
      ],
    );
  }
}

class _TagMenu extends StatelessWidget {
  const _TagMenu({
    required this.selected,
    required this.tags,
    required this.allLabel,
    required this.onSelected,
  });

  final String? selected;
  final List<String> tags;
  final String allLabel;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String?>(
      child: FilterChip(
        label: Text(selected ?? allLabel),
        selected: selected != null,
        onSelected: (_) {},
      ),
      itemBuilder: (context) => [
        PopupMenuItem<String?>(
          value: null,
          onTap: () => onSelected(null),
          child: Text(allLabel),
        ),
        ...tags.map(
          (t) => PopupMenuItem<String?>(
            value: t,
            onTap: () => onSelected(t),
            child: Text(t),
          ),
        ),
      ],
    );
  }
}

class _SortMenu extends StatelessWidget {
  const _SortMenu({
    required this.selected,
    required this.onSelected,
    required this.labels,
  });

  final CardsSortBy selected;
  final ValueChanged<CardsSortBy> onSelected;
  final ({String nameAsc, String updatedAtDesc}) labels;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<CardsSortBy>(
      tooltip: '',
      child: FilterChip(
        label: Text(_currentLabel()),
        selected: false,
        onSelected: (_) {},
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: CardsSortBy.nameAsc,
          onTap: () => onSelected(CardsSortBy.nameAsc),
          child: Text(labels.nameAsc),
        ),
        PopupMenuItem(
          value: CardsSortBy.updatedAtDesc,
          onTap: () => onSelected(CardsSortBy.updatedAtDesc),
          child: Text(labels.updatedAtDesc),
        ),
      ],
    );
  }

  String _currentLabel() {
    switch (selected) {
      case CardsSortBy.nameAsc:
        return labels.nameAsc;
      case CardsSortBy.updatedAtDesc:
        return labels.updatedAtDesc;
    }
  }
}
