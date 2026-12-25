import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/theme/app_spacing.dart';
import 'package:safebox/features/notes/application/notes_list_controller.dart';
import 'package:safebox/features/notes/application/notes_list_state.dart';
import 'package:safebox/features/notes/presentation/list/notes_active_chips.dart';
import 'package:safebox/features/notes/presentation/list/notes_filter_bar.dart';
import 'package:safebox/features/notes/presentation/list/notes_filter_sheet.dart';
import 'package:safebox/shared/widgets/vault_filter_sheet.dart';
import 'package:safebox/shared/widgets/vault_list_header.dart';

class NotesListHeader extends ConsumerWidget {
  const NotesListHeader({
    super.key,
    required this.filters,
    required this.availableTags,
  });

  final NotesListFilters filters;
  final List<String> availableTags;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(notesListControllerProvider.notifier);
    final l10n = context.l10n;

    return VaultListHeader(
      query: filters.query,
      onQueryChanged: controller.setQuery,
      searchHint: l10n.notesSearchHint,
      clearTooltip: l10n.vaultSearchClear,
      filterTooltip: l10n.vaultFiltersTitle,
      resetLabel: l10n.vaultFiltersReset,
      activeFilterCount: activeNotesFilterCount(filters),
      activeSummary: _summary(filters, l10n),
      onOpenFilters: () => _openSheet(context, ref),
      onResetFilters: controller.resetFilters,
      wideChildren: [
        NotesActiveChips(
          filters: filters,
          onClearNonEmpty: controller.toggleNonEmptyOnly,
          onClearLength: () =>
              controller.setLengthFilter(NotesLengthFilter.all),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          child: NotesFilterBar(
            filters: filters,
            availableTags: availableTags,
            onTagChanged: controller.setTag,
            onFavoritesToggle: controller.toggleFavoritesOnly,
            onSortChanged: controller.setSort,
            onNonEmptyToggle: controller.toggleNonEmptyOnly,
            onLengthChanged: controller.setLengthFilter,
          ),
        ),
      ],
    );
  }

  void _openSheet(BuildContext context, WidgetRef ref) {
    final current = ref.read(notesListControllerProvider).value;
    final latest = current is NotesListLoaded ? current.filters : filters;

    showVaultFilterSheet(
      context,
      builder: (_) => NotesFilterSheet(
        filters: latest,
        availableTags: availableTags,
        onApply: (draft) => _apply(ref, latest, draft),
        onReset: () =>
            ref.read(notesListControllerProvider.notifier).resetFilters(),
      ),
    );
  }

  void _apply(WidgetRef ref, NotesListFilters base, NotesListFilters draft) {
    final controller = ref.read(notesListControllerProvider.notifier);
    if (draft.sortBy != base.sortBy) controller.setSort(draft.sortBy);
    if (draft.lengthFilter != base.lengthFilter) {
      controller.setLengthFilter(draft.lengthFilter);
    }
    if (draft.selectedTag != base.selectedTag) {
      controller.setTag(draft.selectedTag);
    }
    if (draft.favoritesOnly != base.favoritesOnly) {
      controller.toggleFavoritesOnly();
    }
    if (draft.nonEmptyOnly != base.nonEmptyOnly) {
      controller.toggleNonEmptyOnly();
    }
  }

  String _summary(NotesListFilters f, AppLocalizations l10n) {
    const defaults = NotesListFilters();
    final parts = <String>[];
    if (f.favoritesOnly != defaults.favoritesOnly) {
      parts.add(l10n.notesFilterFavorites);
    }
    if (f.nonEmptyOnly != defaults.nonEmptyOnly) {
      parts.add(l10n.notesFilterNonEmpty);
    }
    if (f.lengthFilter != defaults.lengthFilter) {
      parts.add(notesLengthLabel(f.lengthFilter, l10n));
    }
    final tag = f.selectedTag;
    if (tag != null) parts.add('#$tag');
    if (f.sortBy != defaults.sortBy) parts.add(notesSortLabel(f.sortBy, l10n));
    return parts.join(' · ');
  }
}

int activeNotesFilterCount(NotesListFilters filters) {
  const defaults = NotesListFilters();
  var count = 0;
  if (filters.selectedTag != null) count++;
  if (filters.favoritesOnly != defaults.favoritesOnly) count++;
  if (filters.nonEmptyOnly != defaults.nonEmptyOnly) count++;
  if (filters.lengthFilter != defaults.lengthFilter) count++;
  if (filters.sortBy != defaults.sortBy) count++;
  return count;
}
