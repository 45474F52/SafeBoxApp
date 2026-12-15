import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/notes/application/notes_list_state.dart';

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
          PopupMenuButton<NotesLengthFilter>(
            child: FilterChip(
              label: Text(_lengthLabel(context.l10n, filters.lengthFilter)),
              selected: filters.lengthFilter != NotesLengthFilter.all,
              onSelected: (_) {},
            ),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: NotesLengthFilter.all,
                onTap: () => onLengthChanged(NotesLengthFilter.all),
                child: Text(context.l10n.notesFilterLengthAll),
              ),
              PopupMenuItem(
                value: NotesLengthFilter.short,
                onTap: () => onLengthChanged(NotesLengthFilter.short),
                child: Text(context.l10n.notesFilterLengthShort),
              ),
              PopupMenuItem(
                value: NotesLengthFilter.long,
                onTap: () => onLengthChanged(NotesLengthFilter.long),
                child: Text(context.l10n.notesFilterLengthLong),
              ),
            ],
          ),
          const SizedBox(width: 8),
          _TagMenu(
            selected: filters.selectedTag,
            tags: availableTags,
            allLabel: context.l10n.notesFilterAllTags,
            onSelected: onTagChanged,
          ),
          const SizedBox(width: 8),
          _SortMenu(
            selected: filters.sortBy,
            onSelected: onSortChanged,
            labels: (
              nameAsc: context.l10n.notesSortName,
              updatedAtDesc: context.l10n.notesSortUpdated,
            ),
          ),
        ],
      ),
    );
  }

  String _lengthLabel(AppLocalizations s, NotesLengthFilter f) {
    return switch (f) {
      NotesLengthFilter.all => s.notesFilterLengthAll,
      NotesLengthFilter.short => s.notesFilterLengthShort,
      NotesLengthFilter.long => s.notesFilterLengthLong,
    };
  }
}

class _TagMenu extends StatelessWidget {
  const _TagMenu({
    required this.selected,
    required this.tags,
    required this.allLabel,
    required this.onSelected,
  });

  final String? selected;
  final List<String> tags;
  final String allLabel;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String?>(
      child: FilterChip(
        label: Text(selected ?? allLabel),
        selected: selected != null,
        onSelected: (_) {},
      ),
      itemBuilder: (context) => [
        PopupMenuItem<String?>(
          value: null,
          onTap: () => onSelected(null),
          child: Text(allLabel),
        ),
        ...tags.map(
          (t) => PopupMenuItem<String?>(
            value: t,
            onTap: () => onSelected(t),
            child: Text(t),
          ),
        ),
      ],
    );
  }
}

class _SortMenu extends StatelessWidget {
  const _SortMenu({
    required this.selected,
    required this.onSelected,
    required this.labels,
  });

  final NotesSortBy selected;
  final ValueChanged<NotesSortBy> onSelected;
  final ({String nameAsc, String updatedAtDesc}) labels;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<NotesSortBy>(
      tooltip: '',
      child: FilterChip(
        label: Text(_currentLabel()),
        selected: false,
        onSelected: (_) {},
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: NotesSortBy.nameAsc,
          onTap: () => onSelected(NotesSortBy.nameAsc),
          child: Text(labels.nameAsc),
        ),
        PopupMenuItem(
          value: NotesSortBy.updatedAtDesc,
          onTap: () => onSelected(NotesSortBy.updatedAtDesc),
          child: Text(labels.updatedAtDesc),
        ),
      ],
    );
  }

  String _currentLabel() {
    switch (selected) {
      case NotesSortBy.nameAsc:
        return labels.nameAsc;
      case NotesSortBy.updatedAtDesc:
        return labels.updatedAtDesc;
    }
  }
}
