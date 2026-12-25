import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/theme/app_spacing.dart';
import 'package:safebox/features/otp/application/otp_list_controller.dart';
import 'package:safebox/features/otp/application/otp_list_state.dart';
import 'package:safebox/features/otp/presentation/list/otp_active_chips.dart';
import 'package:safebox/features/otp/presentation/list/otp_filter_bar.dart';
import 'package:safebox/features/otp/presentation/list/otp_filter_sheet.dart';
import 'package:safebox/shared/widgets/vault_filter_sheet.dart';
import 'package:safebox/shared/widgets/vault_list_header.dart';

class OtpListHeader extends ConsumerWidget {
  const OtpListHeader({
    super.key,
    required this.filters,
    required this.availableTags,
    required this.availableIssuers,
  });

  final OtpListFilters filters;
  final List<String> availableTags;
  final List<String> availableIssuers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(otpListControllerProvider.notifier);
    final l10n = context.l10n;

    return VaultListHeader(
      query: filters.query,
      onQueryChanged: controller.setQuery,
      searchHint: l10n.otpSearchHint,
      clearTooltip: l10n.vaultSearchClear,
      filterTooltip: l10n.vaultFiltersTitle,
      resetLabel: l10n.vaultFiltersReset,
      activeFilterCount: activeOtpFilterCount(filters),
      activeSummary: _summary(filters, l10n),
      onOpenFilters: () => _openSheet(context, ref),
      onResetFilters: controller.resetFilters,
      wideChildren: [
        OtpActiveChips(
          filters: filters,
          onClearIssuer: () => controller.setIssuer(null),
          onClearAlgorithm: () => controller.setAlgorithm(null),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          child: OtpFilterBar(
            filters: filters,
            availableTags: availableTags,
            availableIssuers: availableIssuers,
            onTagChanged: controller.setTag,
            onFavoritesToggle: controller.toggleFavoritesOnly,
            onSortChanged: controller.setSort,
            onIssuerChanged: controller.setIssuer,
            onAlgorithmChanged: controller.setAlgorithm,
          ),
        ),
      ],
    );
  }

  void _openSheet(BuildContext context, WidgetRef ref) {
    final current = ref.read(otpListControllerProvider).value;
    final latest = current is OtpListLoaded ? current.filters : filters;

    showVaultFilterSheet(
      context,
      builder: (_) => OtpFilterSheet(
        filters: latest,
        availableTags: availableTags,
        availableIssuers: availableIssuers,
        onApply: (draft) => _apply(ref, latest, draft),
        onReset: () =>
            ref.read(otpListControllerProvider.notifier).resetFilters(),
      ),
    );
  }

  void _apply(WidgetRef ref, OtpListFilters base, OtpListFilters draft) {
    final controller = ref.read(otpListControllerProvider.notifier);
    if (draft.sortBy != base.sortBy) controller.setSort(draft.sortBy);
    if (draft.selectedIssuer != base.selectedIssuer) {
      controller.setIssuer(draft.selectedIssuer);
    }
    if (draft.algorithm != base.algorithm) {
      controller.setAlgorithm(draft.algorithm);
    }
    if (draft.selectedTag != base.selectedTag) {
      controller.setTag(draft.selectedTag);
    }
    if (draft.favoritesOnly != base.favoritesOnly) {
      controller.toggleFavoritesOnly();
    }
  }

  String _summary(OtpListFilters f, AppLocalizations l10n) {
    const defaults = OtpListFilters();
    final parts = <String>[];
    if (f.favoritesOnly != defaults.favoritesOnly) {
      parts.add(l10n.otpFilterFavorites);
    }
    final issuer = f.selectedIssuer;
    if (issuer != null) parts.add(issuer);
    if (f.algorithm != null) parts.add(otpAlgorithmLabel(f.algorithm, l10n));
    final tag = f.selectedTag;
    if (tag != null) parts.add('#$tag');
    if (f.sortBy != defaults.sortBy) parts.add(otpSortLabel(f.sortBy, l10n));
    return parts.join(' · ');
  }
}

int activeOtpFilterCount(OtpListFilters filters) {
  const defaults = OtpListFilters();
  var count = 0;
  if (filters.selectedTag != null) count++;
  if (filters.selectedIssuer != null) count++;
  if (filters.algorithm != null) count++;
  if (filters.favoritesOnly != defaults.favoritesOnly) count++;
  if (filters.sortBy != defaults.sortBy) count++;
  return count;
}
