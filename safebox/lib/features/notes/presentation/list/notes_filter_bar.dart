import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/notes/application/notes_list_state.dart';

class NotesFilterBar extends StatelessWidget {
  const NotesFilterBar({
    super.key,
    required this.filters,
    required this.availableTags,
    required this.onTagChanged,
    required this.onFavoritesToggle,
    required this.onSortChanged,
  });

  final NotesListFilters filters;
  final List<String> availableTags;
  final ValueChanged<String?> onTagChanged;
  final VoidCallback onFavoritesToggle;
  final ValueChanged<NotesSortBy> onSortChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: Text(strings.notesFilterFavorites),
            selected: filters.favoritesOnly,
            onSelected: (_) => onFavoritesToggle(),
          ),
          const SizedBox(width: 8),
          _TagMenu(
            selected: filters.selectedTag,
            tags: availableTags,
            allLabel: strings.notesFilterAllTags,
            onSelected: onTagChanged,
          ),
          const SizedBox(width: 8),
          _SortMenu(
            selected: filters.sortBy,
            onSelected: onSortChanged,
            labels: (
              nameAsc: strings.notesSortName,
              updatedAtDesc: strings.notesSortUpdated,
            ),
          ),
        ],
      ),
    );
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
