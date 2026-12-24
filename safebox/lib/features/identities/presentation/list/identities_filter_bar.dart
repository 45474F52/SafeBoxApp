import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/identities/application/identities_list_state.dart';
import 'package:safebox/shared/widgets/app_menu_chip.dart';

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
          AppMenuChip<String>(
            selected: filters.selectedTag,
            currentLabel:
                filters.selectedTag ?? context.l10n.identitiesFilterAllTags,
            onSelected: onTagChanged,
            options: [
              AppMenuChipOption(
                value: null,
                label: context.l10n.identitiesFilterAllTags,
              ),
              for (final t in availableTags)
                AppMenuChipOption(value: t, label: t),
            ],
          ),
          const SizedBox(width: 8),
          AppMenuChip<IdentitiesSortBy>(
            selected: null,
            highlightWhenSelected: false,
            currentLabel: _sortLabel(context, filters.sortBy),
            onSelected: (v) {
              if (v != null) onSortChanged(v);
            },
            options: [
              AppMenuChipOption(
                value: IdentitiesSortBy.nameAsc,
                label: context.l10n.identitiesSortName,
              ),
              AppMenuChipOption(
                value: IdentitiesSortBy.updatedAtDesc,
                label: context.l10n.identitiesSortUpdated,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _sortLabel(BuildContext context, IdentitiesSortBy sort) =>
      switch (sort) {
        IdentitiesSortBy.nameAsc => context.l10n.identitiesSortName,
        IdentitiesSortBy.updatedAtDesc => context.l10n.identitiesSortUpdated,
      };
}
