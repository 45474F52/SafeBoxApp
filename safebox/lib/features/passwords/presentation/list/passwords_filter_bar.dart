import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/passwords/application/passwords_list_state.dart';
import 'package:safebox/shared/widgets/app_menu_chip.dart';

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
    final hasAdvanced =
        filters.dateRange != null ||
        filters.hasTotp != null ||
        filters.strengthFilter != PasswordsStrengthFilter.all;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: Text(context.l10n.passwordsFilterFavorites),
            selected: filters.favoritesOnly,
            onSelected: (_) => onFavoritesToggle(),
          ),
          const SizedBox(width: 8),
          AppMenuChip<String>(
            selected: filters.selectedTag,
            currentLabel:
                filters.selectedTag ?? context.l10n.passwordsFilterAllTags,
            onSelected: onTagChanged,
            options: [
              AppMenuChipOption(
                value: null,
                label: context.l10n.passwordsFilterAllTags,
              ),
              for (final t in availableTags)
                AppMenuChipOption(value: t, label: t),
            ],
          ),
          const SizedBox(width: 8),
          AppMenuChip<PasswordsSortBy>(
            selected: null,
            highlightWhenSelected: false,
            currentLabel: _sortLabel(context, filters.sortBy),
            onSelected: (v) {
              if (v != null) onSortChanged(v);
            },
            options: [
              AppMenuChipOption(
                value: PasswordsSortBy.nameAsc,
                label: context.l10n.passwordsSortName,
              ),
              AppMenuChipOption(
                value: PasswordsSortBy.updatedAtDesc,
                label: context.l10n.passwordsSortUpdated,
              ),
              AppMenuChipOption(
                value: PasswordsSortBy.strengthDesc,
                label: context.l10n.passwordsSortStrength,
              ),
            ],
          ),
          const SizedBox(width: 8),
          FilterChip(
            avatar: Icon(
              Icons.tune,
              size: 18,
              color: hasAdvanced ? Theme.of(context).colorScheme.primary : null,
            ),
            label: Text(context.l10n.passwordsFilterAdvanced),
            selected: hasAdvanced,
            onSelected: (_) => onOpenFilters(),
          ),
        ],
      ),
    );
  }

  String _sortLabel(BuildContext context, PasswordsSortBy sort) =>
      switch (sort) {
        PasswordsSortBy.nameAsc => context.l10n.passwordsSortName,
        PasswordsSortBy.updatedAtDesc => context.l10n.passwordsSortUpdated,
        PasswordsSortBy.strengthDesc => context.l10n.passwordsSortStrength,
      };
}
