import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/identity.dart';

part 'identities_list_state.freezed.dart';

enum IdentitiesSortBy { nameAsc, updatedAtDesc }

@freezed
abstract class IdentitiesListFilters with _$IdentitiesListFilters {
  const factory IdentitiesListFilters({
    @Default('') String query,
    String? selectedTag,
    @Default(false) bool favoritesOnly,
    @Default(IdentitiesSortBy.updatedAtDesc) IdentitiesSortBy sortBy,
    bool? hasEmail,
    bool? hasPhone,
  }) = _IdentitiesListFilters;
}

@freezed
sealed class IdentitiesListViewState with _$IdentitiesListViewState {
  const IdentitiesListViewState._();

  const factory IdentitiesListViewState.loading() = IdentitiesListLoading;

  const factory IdentitiesListViewState.loaded({
    required List<Identity> items,
    required int totalCount,
    required List<String> availableTags,
    required IdentitiesListFilters filters,
    required bool isRefreshing,

    /// Ошибка refresh: данные остаются (stale-while-revalidate).
    String? refreshErrorKey,
    @Default(false) bool isSelectionMode,
    @Default({}) Set<String> selectedIds,
  }) = IdentitiesListLoaded;

  const factory IdentitiesListViewState.error({required String messageKey}) =
      IdentitiesListError;

  bool get isEmpty =>
      this is IdentitiesListLoaded &&
      (this as IdentitiesListLoaded).items.isEmpty;

  bool get hasActiveFilters {
    final self = this;
    if (self is! IdentitiesListLoaded) return false;
    final f = self.filters;
    return f.query.isNotEmpty ||
        f.selectedTag != null ||
        f.favoritesOnly ||
        f.hasEmail != null ||
        f.hasPhone != null;
  }

  bool get isAllSelected {
    final self = this;
    return self is IdentitiesListLoaded &&
        self.items.isNotEmpty &&
        self.items.every((e) => self.selectedIds.contains(e.id));
  }
}
