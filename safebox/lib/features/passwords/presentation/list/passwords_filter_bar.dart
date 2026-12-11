import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/passwords/application/passwords_list_state.dart';

class PasswordsFilterBar extends StatelessWidget {
  const PasswordsFilterBar({
    super.key,
    required this.filters,
    required this.availableTags,
    required this.onTagChanged,
    required this.onFavoritesToggle,
    required this.onSortChanged,
    required this.onOpenFilters,
  });

  final PasswordsListFilters filters;
  final List<String> availableTags;
  final ValueChanged<String?> onTagChanged;
  final VoidCallback onFavoritesToggle;
  final ValueChanged<PasswordsSortBy> onSortChanged;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final hasAdvanced =
        filters.dateRange != null ||
        filters.hasTotp != null ||
        filters.strengthFilter != PasswordsStrengthFilter.all;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: Text(strings.passwordsFilterFavorites),
            selected: filters.favoritesOnly,
            onSelected: (_) => onFavoritesToggle(),
          ),
          const SizedBox(width: 8),
          _TagMenu(
            selected: filters.selectedTag,
            tags: availableTags,
            allLabel: strings.passwordsFilterAllTags,
            onSelected: onTagChanged,
          ),
          const SizedBox(width: 8),
          _SortMenu(
            selected: filters.sortBy,
            onSelected: onSortChanged,
            labels: (
              nameAsc: strings.passwordsSortName,
              updatedAtDesc: strings.passwordsSortUpdated,
              strengthDesc: strings.passwordsSortStrength,
            ),
          ),
          const SizedBox(width: 8),
          FilterChip(
            avatar: Icon(
              Icons.tune,
              size: 18,
              color: hasAdvanced ? Theme.of(context).colorScheme.primary : null,
            ),
            label: Text(strings.passwordsFilterAdvanced),
            selected: hasAdvanced,
            onSelected: (_) => onOpenFilters(),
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

  final PasswordsSortBy selected;
  final ValueChanged<PasswordsSortBy> onSelected;
  final ({String nameAsc, String updatedAtDesc, String strengthDesc}) labels;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<PasswordsSortBy>(
      tooltip: '',
      child: FilterChip(
        label: Text(_currentLabel()),
        selected: false,
        onSelected: (_) {},
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: PasswordsSortBy.nameAsc,
          onTap: () => onSelected(PasswordsSortBy.nameAsc),
          child: Text(labels.nameAsc),
        ),
        PopupMenuItem(
          value: PasswordsSortBy.updatedAtDesc,
          onTap: () => onSelected(PasswordsSortBy.updatedAtDesc),
          child: Text(labels.updatedAtDesc),
        ),
        PopupMenuItem(
          value: PasswordsSortBy.strengthDesc,
          onTap: () => onSelected(PasswordsSortBy.strengthDesc),
          child: Text(labels.strengthDesc),
        ),
      ],
    );
  }

  String _currentLabel() {
    switch (selected) {
      case PasswordsSortBy.nameAsc:
        return labels.nameAsc;
      case PasswordsSortBy.updatedAtDesc:
        return labels.updatedAtDesc;
      case PasswordsSortBy.strengthDesc:
        return labels.strengthDesc;
    }
  }
}
