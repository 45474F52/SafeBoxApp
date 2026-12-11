import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/secure_note.dart';

part 'notes_list_state.freezed.dart';

enum NotesSortBy { nameAsc, updatedAtDesc }

enum NotesLengthFilter { all, short, long }

@freezed
abstract class NotesListFilters with _$NotesListFilters {
  const factory NotesListFilters({
    @Default('') String query,
    String? selectedTag,
    @Default(false) bool favoritesOnly,
    @Default(NotesSortBy.updatedAtDesc) NotesSortBy sortBy,
    @Default(false) bool nonEmptyOnly,
    @Default(NotesLengthFilter.all) NotesLengthFilter lengthFilter,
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
    return f.query.isNotEmpty ||
        f.selectedTag != null ||
        f.favoritesOnly ||
        f.nonEmptyOnly ||
        f.lengthFilter != NotesLengthFilter.all;
  }

  bool get isAllSelected {
    final self = this;
    return self is NotesListLoaded &&
        self.items.isNotEmpty &&
        self.items.every((e) => self.selectedIds.contains(e.id));
  }
}
