import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/password_item.dart';

part 'passwords_list_state.freezed.dart';

enum PasswordsSortBy { nameAsc, updatedAtDesc, strengthDesc }

@freezed
abstract class PasswordsListFilters with _$PasswordsListFilters {
  const factory PasswordsListFilters({
    @Default('') String query,
    String? selectedTag,
    @Default(false) bool favoritesOnly,
    @Default(PasswordsSortBy.updatedAtDesc) PasswordsSortBy sortBy,
  }) = _PasswordsListFilters;
}

@freezed
sealed class PasswordsListViewState with _$PasswordsListViewState {
  const PasswordsListViewState._();

  const factory PasswordsListViewState.loading() = PasswordsListLoading;

  const factory PasswordsListViewState.loaded({
    required List<PasswordItem> items,
    required int totalCount,
    required List<String> availableTags,
    required PasswordsListFilters filters,
    required bool isRefreshing,
    String? refreshErrorKey,
    @Default(false) bool isSelectionMode,
    @Default({}) Set<String> selectedIds,
  }) = PasswordsListLoaded;

  const factory PasswordsListViewState.error({required String messageKey}) =
      PasswordsListError;

  bool get isEmpty =>
      this is PasswordsListLoaded &&
      (this as PasswordsListLoaded).items.isEmpty;

  /// Есть активные фильтры (кроме сортировки).
  bool get hasActiveFilters {
    final self = this;
    if (self is! PasswordsListLoaded) return false;
    final f = self.filters;
    return f.query.isNotEmpty || f.selectedTag != null || f.favoritesOnly;
  }

  /// Выделены все видимые записи.
  bool get isAllSelected {
    final self = this;
    return self is PasswordsListLoaded &&
        self.items.isNotEmpty &&
        self.items.every((e) => self.selectedIds.contains(e.id));
  }
}
