import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/theme/app_spacing.dart';
import 'package:safebox/features/identities/application/identities_list_controller.dart';
import 'package:safebox/features/identities/application/identities_list_state.dart';
import 'package:safebox/features/identities/presentation/list/identities_active_chips.dart';
import 'package:safebox/features/identities/presentation/list/identities_filter_bar.dart';
import 'package:safebox/features/identities/presentation/list/identities_filter_sheet.dart';
import 'package:safebox/shared/widgets/vault_filter_sheet.dart';
import 'package:safebox/shared/widgets/vault_list_header.dart';

class IdentitiesListHeader extends ConsumerWidget {
  const IdentitiesListHeader({
    super.key,
    required this.filters,
    required this.availableTags,
  });

  final IdentitiesListFilters filters;
  final List<String> availableTags;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(identitiesListControllerProvider.notifier);
    final l10n = context.l10n;

    return VaultListHeader(
      query: filters.query,
      onQueryChanged: controller.setQuery,
      searchHint: l10n.identitiesSearchHint,
      clearTooltip: l10n.vaultSearchClear,
      filterTooltip: l10n.vaultFiltersTitle,
      resetLabel: l10n.vaultFiltersReset,
      activeFilterCount: activeIdentitiesFilterCount(filters),
      activeSummary: _summary(filters, l10n),
      onOpenFilters: () => _openSheet(context, ref),
      onResetFilters: controller.resetFilters,
      wideChildren: [
        IdentitiesActiveChips(
          filters: filters,
          onClearEmail: () => controller.setHasEmail(null),
          onClearPhone: () => controller.setHasPhone(null),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          child: IdentitiesFilterBar(
            filters: filters,
            availableTags: availableTags,
            onTagChanged: controller.setTag,
            onFavoritesToggle: controller.toggleFavoritesOnly,
            onSortChanged: controller.setSort,
            onHasEmailToggle: controller.toggleHasEmail,
            onHasPhoneToggle: controller.toggleHasPhone,
          ),
        ),
      ],
    );
  }

  void _openSheet(BuildContext context, WidgetRef ref) {
    final current = ref.read(identitiesListControllerProvider).value;
    final latest = current is IdentitiesListLoaded ? current.filters : filters;

    showVaultFilterSheet(
      context,
      builder: (_) => IdentitiesFilterSheet(
        filters: latest,
        availableTags: availableTags,
        onApply: (draft) => _apply(ref, latest, draft),
        onReset: () =>
            ref.read(identitiesListControllerProvider.notifier).resetFilters(),
      ),
    );
  }

  void _apply(
    WidgetRef ref,
    IdentitiesListFilters base,
    IdentitiesListFilters draft,
  ) {
    final controller = ref.read(identitiesListControllerProvider.notifier);
    if (draft.sortBy != base.sortBy) controller.setSort(draft.sortBy);
    if (draft.selectedTag != base.selectedTag) {
      controller.setTag(draft.selectedTag);
    }
    if (draft.hasEmail != base.hasEmail) {
      controller.setHasEmail(draft.hasEmail);
    }
    if (draft.hasPhone != base.hasPhone) {
      controller.setHasPhone(draft.hasPhone);
    }
    if (draft.favoritesOnly != base.favoritesOnly) {
      controller.toggleFavoritesOnly();
    }
  }

  String _summary(IdentitiesListFilters f, AppLocalizations l10n) {
    const defaults = IdentitiesListFilters();
    final parts = <String>[];
    if (f.favoritesOnly != defaults.favoritesOnly) {
      parts.add(l10n.identitiesFilterFavorites);
    }
    if (f.hasEmail == true) parts.add(l10n.identitiesFilterHasEmail);
    if (f.hasPhone == true) parts.add(l10n.identitiesFilterHasPhone);
    final tag = f.selectedTag;
    if (tag != null) parts.add('#$tag');
    if (f.sortBy != defaults.sortBy) {
      parts.add(identitiesSortLabel(f.sortBy, l10n));
    }
    return parts.join(' · ');
  }
}

int activeIdentitiesFilterCount(IdentitiesListFilters filters) {
  const defaults = IdentitiesListFilters();
  var count = 0;
  if (filters.selectedTag != null) count++;
  if (filters.favoritesOnly != defaults.favoritesOnly) count++;
  if (filters.hasEmail != null) count++;
  if (filters.hasPhone != null) count++;
  if (filters.sortBy != defaults.sortBy) count++;
  return count;
}
