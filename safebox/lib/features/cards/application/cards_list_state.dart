import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/bank_card.dart';

part 'cards_list_state.freezed.dart';

enum CardsSortBy { nameAsc, updatedAtDesc }

@freezed
abstract class CardsListFilters with _$CardsListFilters {
  const factory CardsListFilters({
    @Default('') String query,
    String? selectedTag,
    @Default(false) bool favoritesOnly,
    @Default(CardsSortBy.updatedAtDesc) CardsSortBy sortBy,
  }) = _CardsListFilters;
}

@freezed
sealed class CardsListViewState with _$CardsListViewState {
  const CardsListViewState._();

  const factory CardsListViewState.loading() = CardsListLoading;

  const factory CardsListViewState.loaded({
    required List<BankCard> items,
    required int totalCount,
    required List<String> availableTags,
    required CardsListFilters filters,
    required bool isRefreshing,

    /// Ошибка refresh: данные остаются (stale-while-revalidate).
    String? refreshErrorKey,
    @Default(false) bool isSelectionMode,
    @Default({}) Set<String> selectedIds,
  }) = CardsListLoaded;

  const factory CardsListViewState.error({required String messageKey}) =
      CardsListError;

  bool get isEmpty =>
      this is CardsListLoaded && (this as CardsListLoaded).items.isEmpty;

  bool get hasActiveFilters {
    final self = this;
    if (self is! CardsListLoaded) return false;

    final f = self.filters;
    return f.query.isNotEmpty || f.selectedTag != null || f.favoritesOnly;
  }

  bool get isAllSelected {
    final self = this;
    return self is CardsListLoaded &&
        self.items.isNotEmpty &&
        self.items.every((e) => self.selectedIds.contains(e.id));
  }
}