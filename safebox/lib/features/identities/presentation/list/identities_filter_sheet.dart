import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/identities/application/identities_list_state.dart';
import 'package:safebox/shared/widgets/vault_filter_controls.dart';
import 'package:safebox/shared/widgets/vault_filter_sheet.dart';

class IdentitiesFilterSheet extends StatefulWidget {
  const IdentitiesFilterSheet({
    super.key,
    required this.filters,
    required this.availableTags,
    required this.onApply,
    required this.onReset,
  });

  final IdentitiesListFilters filters;
  final List<String> availableTags;
  final ValueChanged<IdentitiesListFilters> onApply;
  final VoidCallback onReset;

  @override
  State<IdentitiesFilterSheet> createState() => _IdentitiesFilterSheetState();
}

class _IdentitiesFilterSheetState extends State<IdentitiesFilterSheet> {
  late IdentitiesListFilters _draft = widget.filters;

  void _apply() {
    widget.onApply(_draft);
    Navigator.of(context).pop();
  }

  void _reset() {
    widget.onReset();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return VaultFilterSheet(
      title: l10n.vaultFiltersTitle,
      applyLabel: l10n.vaultFiltersApply,
      resetLabel: l10n.vaultFiltersReset,
      onApply: _apply,
      onReset: _reset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VaultFilterSection(
            title: l10n.vaultFilterSort,
            child: VaultFilterChoice<IdentitiesSortBy>(
              value: _draft.sortBy,
              options: [
                for (final sort in IdentitiesSortBy.values)
                  VaultFilterOption(
                    value: sort,
                    label: identitiesSortLabel(sort, l10n),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _draft = _draft.copyWith(sortBy: value)),
            ),
          ),
          if (widget.availableTags.isNotEmpty)
            VaultFilterSection(
              title: l10n.vaultFilterTags,
              child: VaultFilterChoice<String?>(
                value: _draft.selectedTag,
                options: [
                  VaultFilterOption(
                    value: null,
                    label: l10n.identitiesFilterAllTags,
                  ),
                  for (final tag in widget.availableTags)
                    VaultFilterOption(value: tag, label: tag),
                ],
                onChanged: (value) => setState(
                  () => _draft = _draft.copyWith(selectedTag: value),
                ),
              ),
            ),
          VaultFilterSection(
            title: l10n.vaultFilterContacts,
            child: Column(
              children: [
                VaultFilterToggle(
                  label: l10n.identitiesFilterHasEmail,
                  icon: Icons.alternate_email,
                  value: _draft.hasEmail == true,
                  onChanged: (value) => setState(
                    () =>
                        _draft = _draft.copyWith(hasEmail: value ? true : null),
                  ),
                ),
                VaultFilterToggle(
                  label: l10n.identitiesFilterHasPhone,
                  icon: Icons.phone_outlined,
                  value: _draft.hasPhone == true,
                  onChanged: (value) => setState(
                    () =>
                        _draft = _draft.copyWith(hasPhone: value ? true : null),
                  ),
                ),
              ],
            ),
          ),
          VaultFilterSection(
            title: l10n.vaultFilterOptions,
            child: VaultFilterToggle(
              label: l10n.identitiesFilterFavorites,
              icon: Icons.star_outline,
              value: _draft.favoritesOnly,
              onChanged: (value) => setState(
                () => _draft = _draft.copyWith(favoritesOnly: value),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String identitiesSortLabel(IdentitiesSortBy sort, AppLocalizations s) =>
    switch (sort) {
      IdentitiesSortBy.nameAsc => s.identitiesSortName,
      IdentitiesSortBy.updatedAtDesc => s.identitiesSortUpdated,
    };
