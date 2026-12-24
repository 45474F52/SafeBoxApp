import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/notes/application/notes_list_state.dart';
import 'package:safebox/shared/widgets/app_menu_chip.dart';

class NotesFilterBar extends StatelessWidget {
  const NotesFilterBar({
    super.key,
    required this.filters,
    required this.availableTags,
    required this.onTagChanged,
    required this.onFavoritesToggle,
    required this.onSortChanged,
    required this.onNonEmptyToggle,
    required this.onLengthChanged,
  });

  final NotesListFilters filters;
  final List<String> availableTags;
  final ValueChanged<String?> onTagChanged;
  final VoidCallback onFavoritesToggle;
  final ValueChanged<NotesSortBy> onSortChanged;
  final VoidCallback onNonEmptyToggle;
  final ValueChanged<NotesLengthFilter> onLengthChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: Text(context.l10n.notesFilterFavorites),
            selected: filters.favoritesOnly,
            onSelected: (_) => onFavoritesToggle(),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(context.l10n.notesFilterNonEmpty),
            selected: filters.nonEmptyOnly,
            onSelected: (_) => onNonEmptyToggle(),
          ),
          const SizedBox(width: 8),
          AppMenuChip<NotesLengthFilter>(
            selected: filters.lengthFilter == NotesLengthFilter.all
                ? null
                : filters.lengthFilter,
            currentLabel: _lengthLabel(context.l10n, filters.lengthFilter),
            onSelected: (v) => onLengthChanged(v ?? NotesLengthFilter.all),
            options: [
              AppMenuChipOption(
                value: NotesLengthFilter.all,
                label: context.l10n.notesFilterLengthAll,
              ),
              AppMenuChipOption(
                value: NotesLengthFilter.short,
                label: context.l10n.notesFilterLengthShort,
              ),
              AppMenuChipOption(
                value: NotesLengthFilter.long,
                label: context.l10n.notesFilterLengthLong,
              ),
            ],
          ),
          const SizedBox(width: 8),
          AppMenuChip<String>(
            selected: filters.selectedTag,
            currentLabel:
                filters.selectedTag ?? context.l10n.notesFilterAllTags,
            onSelected: onTagChanged,
            options: [
              AppMenuChipOption(
                value: null,
                label: context.l10n.notesFilterAllTags,
              ),
              for (final t in availableTags)
                AppMenuChipOption(value: t, label: t),
            ],
          ),
          const SizedBox(width: 8),
          AppMenuChip<NotesSortBy>(
            selected: null,
            highlightWhenSelected: false,
            currentLabel: _sortLabel(context, filters.sortBy),
            onSelected: (v) {
              if (v != null) onSortChanged(v);
            },
            options: [
              AppMenuChipOption(
                value: NotesSortBy.nameAsc,
                label: context.l10n.notesSortName,
              ),
              AppMenuChipOption(
                value: NotesSortBy.updatedAtDesc,
                label: context.l10n.notesSortUpdated,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _lengthLabel(AppLocalizations s, NotesLengthFilter f) => switch (f) {
    NotesLengthFilter.all => s.notesFilterLengthAll,
    NotesLengthFilter.short => s.notesFilterLengthShort,
    NotesLengthFilter.long => s.notesFilterLengthLong,
  };

  String _sortLabel(BuildContext context, NotesSortBy sort) => switch (sort) {
    NotesSortBy.nameAsc => context.l10n.notesSortName,
    NotesSortBy.updatedAtDesc => context.l10n.notesSortUpdated,
  };
}
