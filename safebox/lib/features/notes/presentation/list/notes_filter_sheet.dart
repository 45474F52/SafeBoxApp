import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/notes/application/notes_list_state.dart';
import 'package:safebox/shared/widgets/vault_filter_controls.dart';
import 'package:safebox/shared/widgets/vault_filter_sheet.dart';

class NotesFilterSheet extends StatefulWidget {
  const NotesFilterSheet({
    super.key,
    required this.filters,
    required this.availableTags,
    required this.onApply,
    required this.onReset,
  });

  final NotesListFilters filters;
  final List<String> availableTags;
  final ValueChanged<NotesListFilters> onApply;
  final VoidCallback onReset;

  @override
  State<NotesFilterSheet> createState() => _NotesFilterSheetState();
}

class _NotesFilterSheetState extends State<NotesFilterSheet> {
  late NotesListFilters _draft = widget.filters;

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
            child: VaultFilterChoice<NotesSortBy>(
              value: _draft.sortBy,
              options: [
                for (final sort in NotesSortBy.values)
                  VaultFilterOption(
                    value: sort,
                    label: notesSortLabel(sort, l10n),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _draft = _draft.copyWith(sortBy: value)),
            ),
          ),
          VaultFilterSection(
            title: l10n.vaultFilterLength,
            child: VaultFilterChoice<NotesLengthFilter>(
              value: _draft.lengthFilter,
              options: [
                for (final filter in NotesLengthFilter.values)
                  VaultFilterOption(
                    value: filter,
                    label: notesLengthLabel(filter, l10n),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _draft = _draft.copyWith(lengthFilter: value)),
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
                    label: l10n.notesFilterAllTags,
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
            title: l10n.vaultFilterOptions,
            child: Column(
              children: [
                VaultFilterToggle(
                  label: l10n.notesFilterFavorites,
                  icon: Icons.star_outline,
                  value: _draft.favoritesOnly,
                  onChanged: (value) => setState(
                    () => _draft = _draft.copyWith(favoritesOnly: value),
                  ),
                ),
                VaultFilterToggle(
                  label: l10n.notesFilterNonEmpty,
                  icon: Icons.notes_outlined,
                  value: _draft.nonEmptyOnly,
                  onChanged: (value) => setState(
                    () => _draft = _draft.copyWith(nonEmptyOnly: value),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String notesSortLabel(NotesSortBy sort, AppLocalizations s) => switch (sort) {
  NotesSortBy.nameAsc => s.notesSortName,
  NotesSortBy.updatedAtDesc => s.notesSortUpdated,
};

String notesLengthLabel(NotesLengthFilter filter, AppLocalizations s) =>
    switch (filter) {
      NotesLengthFilter.all => s.notesFilterLengthAll,
      NotesLengthFilter.short => s.notesFilterLengthShort,
      NotesLengthFilter.long => s.notesFilterLengthLong,
    };
