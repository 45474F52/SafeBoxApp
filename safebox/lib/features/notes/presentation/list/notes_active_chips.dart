import 'package:material_ui/material_ui.dart' hide FilterChip;
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/notes/application/notes_list_state.dart';
import 'package:safebox/shared/widgets/app_filter_chip.dart';

class NotesActiveChips extends StatelessWidget {
  const NotesActiveChips({
    super.key,
    required this.filters,
    required this.onClearNonEmpty,
    required this.onClearLength,
  });

  final NotesListFilters filters;
  final VoidCallback onClearNonEmpty;
  final VoidCallback onClearLength;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];
    if (filters.nonEmptyOnly) {
      chips.add(
        AppFilterChip(
          label: context.l10n.notesFilterNonEmpty,
          onDeleted: onClearNonEmpty,
        ),
      );
    }
    if (filters.lengthFilter != NotesLengthFilter.all) {
      final label = switch (filters.lengthFilter) {
        NotesLengthFilter.short => context.l10n.notesFilterLengthShort,
        NotesLengthFilter.long => context.l10n.notesFilterLengthLong,
        NotesLengthFilter.all => '',
      };
      chips.add(AppFilterChip(label: label, onDeleted: onClearLength));
    }
    if (chips.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: chips),
      ),
    );
  }
}
