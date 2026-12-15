import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/identities/application/identities_list_state.dart';

class IdentitiesFilterBar extends StatelessWidget {
  const IdentitiesFilterBar({
    super.key,
    required this.filters,
    required this.availableTags,
    required this.onTagChanged,
    required this.onFavoritesToggle,
    required this.onSortChanged,
    required this.onHasEmailToggle,
    required this.onHasPhoneToggle,
  });

  final IdentitiesListFilters filters;
  final List<String> availableTags;
  final ValueChanged<String?> onTagChanged;
  final VoidCallback onFavoritesToggle;
  final ValueChanged<IdentitiesSortBy> onSortChanged;
  final VoidCallback onHasEmailToggle;
  final VoidCallback onHasPhoneToggle;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: Text(context.l10n.identitiesFilterFavorites),
            selected: filters.favoritesOnly,
            onSelected: (_) => onFavoritesToggle(),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(context.l10n.identitiesFilterHasEmail),
            selected: filters.hasEmail == true,
            onSelected: (_) => onHasEmailToggle(),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(context.l10n.identitiesFilterHasPhone),
            selected: filters.hasPhone == true,
            onSelected: (_) => onHasPhoneToggle(),
          ),
          const SizedBox(width: 8),
          _TagMenu(
            selected: filters.selectedTag,
            tags: availableTags,
            allLabel: context.l10n.identitiesFilterAllTags,
            onSelected: onTagChanged,
          ),
          const SizedBox(width: 8),
          _SortMenu(
            selected: filters.sortBy,
            onSelected: onSortChanged,
            labels: (
              nameAsc: context.l10n.identitiesSortName,
              updatedAtDesc: context.l10n.identitiesSortUpdated,
            ),
          ),
        ],
      ),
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

  final IdentitiesSortBy selected;
  final ValueChanged<IdentitiesSortBy> onSelected;
  final ({String nameAsc, String updatedAtDesc}) labels;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<IdentitiesSortBy>(
      tooltip: '',
      child: FilterChip(
        label: Text(_currentLabel()),
        selected: false,
        onSelected: (_) {},
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: IdentitiesSortBy.nameAsc,
          onTap: () => onSelected(IdentitiesSortBy.nameAsc),
          child: Text(labels.nameAsc),
        ),
        PopupMenuItem(
          value: IdentitiesSortBy.updatedAtDesc,
          onTap: () => onSelected(IdentitiesSortBy.updatedAtDesc),
          child: Text(labels.updatedAtDesc),
        ),
      ],
    );
  }

  String _currentLabel() {
    switch (selected) {
      case IdentitiesSortBy.nameAsc:
        return labels.nameAsc;
      case IdentitiesSortBy.updatedAtDesc:
        return labels.updatedAtDesc;
    }
  }
}
