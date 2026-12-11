import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/domain/entities/password_item.dart';

part 'passwords_list_state.freezed.dart';

enum PasswordsSortBy { nameAsc, updatedAtDesc, strengthDesc }

enum PasswordsDateField { createdAt, updatedAt }

enum PasswordsStrengthFilter { all, weak, medium, strong }

@freezed
abstract class PasswordsListFilters with _$PasswordsListFilters {
  const factory PasswordsListFilters({
    @Default('') String query,
    String? selectedTag,
    @Default(false) bool favoritesOnly,
    @Default(PasswordsSortBy.updatedAtDesc) PasswordsSortBy sortBy,
    DateTimeRange? dateRange,
    @Default(PasswordsDateField.createdAt) PasswordsDateField dateField,
    bool? hasTotp,
    @Default(PasswordsStrengthFilter.all)
    PasswordsStrengthFilter strengthFilter,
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

  bool get hasActiveFilters {
    final self = this;
    if (self is! PasswordsListLoaded) return false;
    final f = self.filters;
    return f.query.isNotEmpty ||
        f.selectedTag != null ||
        f.favoritesOnly ||
        f.dateRange != null ||
        f.hasTotp != null ||
        f.strengthFilter != PasswordsStrengthFilter.all;
  }

  bool get isAllSelected {
    final self = this;
    return self is PasswordsListLoaded &&
        self.items.isNotEmpty &&
        self.items.every((e) => self.selectedIds.contains(e.id));
  }
}
