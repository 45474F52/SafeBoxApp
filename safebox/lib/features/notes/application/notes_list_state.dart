import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/secure_note.dart';

part 'notes_list_state.freezed.dart';

enum NotesSortBy { nameAsc, updatedAtDesc }

@freezed
abstract class NotesListFilters with _$NotesListFilters {
  const factory NotesListFilters({
    @Default('') String query,
    String? selectedTag,
    @Default(false) bool favoritesOnly,
    @Default(NotesSortBy.updatedAtDesc) NotesSortBy sortBy,
  }) = _NotesListFilters;
}

@freezed
sealed class NotesListViewState with _$NotesListViewState {
  const NotesListViewState._();

  const factory NotesListViewState.loading() = NotesListLoading;

  const factory NotesListViewState.loaded({
    required List<SecureNote> items,
    required int totalCount,
    required List<String> availableTags,
    required NotesListFilters filters,
    required bool isRefreshing,

    /// Ошибка refresh: данные остаются (stale-while-revalidate).
    String? refreshErrorKey,
    @Default(false) bool isSelectionMode,
    @Default({}) Set<String> selectedIds,
  }) = NotesListLoaded;

  const factory NotesListViewState.error({required String messageKey}) =
      NotesListError;

  bool get isEmpty =>
      this is NotesListLoaded && (this as NotesListLoaded).items.isEmpty;

  bool get hasActiveFilters {
    final self = this;
    if (self is! NotesListLoaded) return false;

    final f = self.filters;
    return f.query.isNotEmpty || f.selectedTag != null || f.favoritesOnly;
  }

  bool get isAllSelected {
    final self = this;
    return self is NotesListLoaded &&
        self.items.isNotEmpty &&
        self.items.every((e) => self.selectedIds.contains(e.id));
  }
}