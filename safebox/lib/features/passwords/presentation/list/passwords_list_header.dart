import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/theme/app_spacing.dart';
import 'package:safebox/features/passwords/application/passwords_list_controller.dart';
import 'package:safebox/features/passwords/application/passwords_list_state.dart';
import 'package:safebox/features/passwords/presentation/list/passwords_active_chips.dart';
import 'package:safebox/features/passwords/presentation/list/passwords_filter_bar.dart';
import 'package:safebox/features/passwords/presentation/list/passwords_filter_sheet.dart';
import 'package:safebox/shared/widgets/vault_filter_sheet.dart';
import 'package:safebox/shared/widgets/vault_list_header.dart';

class PasswordsListHeader extends ConsumerWidget {
  const PasswordsListHeader({
    super.key,
    required this.filters,
    required this.availableTags,
  });

  final PasswordsListFilters filters;
  final List<String> availableTags;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(passwordsListControllerProvider.notifier);
    final l10n = context.l10n;

    return VaultListHeader(
      query: filters.query,
      onQueryChanged: controller.setQuery,
      searchHint: l10n.vaultSearchHint,
      clearTooltip: l10n.vaultSearchClear,
      filterTooltip: l10n.vaultFiltersTitle,
      resetLabel: l10n.vaultFiltersReset,
      activeFilterCount: activePasswordsFilterCount(filters),
      activeSummary: _summary(filters, l10n),
      onOpenFilters: () => _openSheet(context, ref),
      onResetFilters: controller.resetFilters,
      wideChildren: [
        PasswordsActiveChips(
          filters: filters,
          onClearDateRange: () => controller.setDateRange(null),
          onClearHasTotp: () => controller.setHasTotp(null),
          onClearStrength: () =>
              controller.setStrengthFilter(PasswordsStrengthFilter.all),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          child: PasswordsFilterBar(
            filters: filters,
            availableTags: availableTags,
            onTagChanged: controller.setTag,
            onFavoritesToggle: controller.toggleFavoritesOnly,
            onSortChanged: controller.setSort,
            onOpenFilters: () => _openSheet(context, ref),
          ),
        ),
      ],
    );
  }

  void _openSheet(BuildContext context, WidgetRef ref) {
    final controller = ref.read(passwordsListControllerProvider.notifier);
    final current = ref.read(passwordsListControllerProvider).value;
    final latest = current is PasswordsListLoaded ? current.filters : filters;

    showVaultFilterSheet(
      context,
      builder: (_) => PasswordsFilterSheet(
        filters: latest,
        availableTags: availableTags,
        onApply: controller.applyFilters,
        onReset: controller.resetFilters,
      ),
    );
  }

  String _summary(PasswordsListFilters f, AppLocalizations l10n) {
    const defaults = PasswordsListFilters();
    final parts = <String>[];
    if (f.favoritesOnly != defaults.favoritesOnly) {
      parts.add(l10n.vaultFilterFavorites);
    }
    final tag = f.selectedTag;
    if (tag != null) parts.add('#$tag');
    if (f.strengthFilter != defaults.strengthFilter) {
      parts.add(passwordsStrengthLabel(f.strengthFilter, l10n));
    }
    if (f.hasTotp != null) parts.add(passwordsTotpLabel(f.hasTotp, l10n));
    final range = f.dateRange;
    if (range != null) parts.add(passwordsFilterDateLabel(range));
    if (f.sortBy != defaults.sortBy) {
      parts.add(passwordsSortLabel(f.sortBy, l10n));
    }
    return parts.join(' · ');
  }
}

/// Количество активных фильтров относительно дефолтов (поиск не считаем).
int activePasswordsFilterCount(PasswordsListFilters filters) {
  const defaults = PasswordsListFilters();
  var count = 0;
  if (filters.selectedTag != null) count++;
  if (filters.favoritesOnly != defaults.favoritesOnly) count++;
  if (filters.strengthFilter != defaults.strengthFilter) count++;
  if (filters.hasTotp != null) count++;
  if (filters.dateRange != null) count++;
  if (filters.sortBy != defaults.sortBy) count++;
  return count;
}
