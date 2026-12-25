import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/theme/app_spacing.dart';
import 'package:safebox/features/cards/application/cards_list_controller.dart';
import 'package:safebox/features/cards/application/cards_list_state.dart';
import 'package:safebox/features/cards/presentation/list/cards_active_chips.dart';
import 'package:safebox/features/cards/presentation/list/cards_filter_bar.dart';
import 'package:safebox/features/cards/presentation/list/cards_filter_sheet.dart';
import 'package:safebox/shared/widgets/vault_filter_sheet.dart';
import 'package:safebox/shared/widgets/vault_list_header.dart';

class CardsListHeader extends ConsumerWidget {
  const CardsListHeader({
    super.key,
    required this.filters,
    required this.availableTags,
    required this.availableBanks,
  });

  final CardsListFilters filters;
  final List<String> availableTags;
  final List<String> availableBanks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(cardsListControllerProvider.notifier);
    final l10n = context.l10n;

    return VaultListHeader(
      query: filters.query,
      onQueryChanged: controller.setQuery,
      searchHint: l10n.cardsSearchHint,
      clearTooltip: l10n.vaultSearchClear,
      filterTooltip: l10n.vaultFiltersTitle,
      resetLabel: l10n.vaultFiltersReset,
      activeFilterCount: activeCardsFilterCount(filters),
      activeSummary: _summary(filters, l10n),
      onOpenFilters: () => _openSheet(context, ref),
      onResetFilters: controller.resetFilters,
      wideChildren: [
        CardsActiveChips(
          filters: filters,
          onClearBank: () => controller.setBank(null),
          onClearExpiring: controller.toggleExpiringOnly,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          child: CardsFilterBar(
            filters: filters,
            availableTags: availableTags,
            availableBanks: availableBanks,
            onTagChanged: controller.setTag,
            onFavoritesToggle: controller.toggleFavoritesOnly,
            onSortChanged: controller.setSort,
            onBankChanged: controller.setBank,
            onExpiringToggle: controller.toggleExpiringOnly,
          ),
        ),
      ],
    );
  }

  void _openSheet(BuildContext context, WidgetRef ref) {
    final current = ref.read(cardsListControllerProvider).value;
    final latest = current is CardsListLoaded ? current.filters : filters;

    showVaultFilterSheet(
      context,
      builder: (_) => CardsFilterSheet(
        filters: latest,
        availableTags: availableTags,
        availableBanks: availableBanks,
        onApply: (draft) => _apply(ref, latest, draft),
        onReset: () =>
            ref.read(cardsListControllerProvider.notifier).resetFilters(),
      ),
    );
  }

  /// Только изменившиеся поля: каждый сеттер пересортировывает список.
  void _apply(WidgetRef ref, CardsListFilters base, CardsListFilters draft) {
    final controller = ref.read(cardsListControllerProvider.notifier);
    if (draft.sortBy != base.sortBy) controller.setSort(draft.sortBy);
    if (draft.selectedTag != base.selectedTag) {
      controller.setTag(draft.selectedTag);
    }
    if (draft.selectedBank != base.selectedBank) {
      controller.setBank(draft.selectedBank);
    }
    if (draft.favoritesOnly != base.favoritesOnly) {
      controller.toggleFavoritesOnly();
    }
    if (draft.expiringOnly != base.expiringOnly) {
      controller.toggleExpiringOnly();
    }
  }

  String _summary(CardsListFilters f, AppLocalizations l10n) {
    const defaults = CardsListFilters();
    final parts = <String>[];
    if (f.favoritesOnly != defaults.favoritesOnly) {
      parts.add(l10n.cardsFilterFavorites);
    }
    if (f.expiringOnly != defaults.expiringOnly) {
      parts.add(l10n.cardsFilterExpiring);
    }
    final bank = f.selectedBank;
    if (bank != null) parts.add(bank);
    final tag = f.selectedTag;
    if (tag != null) parts.add('#$tag');
    if (f.sortBy != defaults.sortBy) parts.add(cardsSortLabel(f.sortBy, l10n));
    return parts.join(' · ');
  }
}

int activeCardsFilterCount(CardsListFilters filters) {
  const defaults = CardsListFilters();
  var count = 0;
  if (filters.selectedTag != null) count++;
  if (filters.selectedBank != null) count++;
  if (filters.favoritesOnly != defaults.favoritesOnly) count++;
  if (filters.expiringOnly != defaults.expiringOnly) count++;
  if (filters.sortBy != defaults.sortBy) count++;
  return count;
}
