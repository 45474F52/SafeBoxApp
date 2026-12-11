import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/otp_account.dart';

part 'otp_list_state.freezed.dart';

enum OtpSortBy { issuerAsc, accountAsc, updatedAtDesc }

@freezed
abstract class OtpListFilters with _$OtpListFilters {
  const factory OtpListFilters({
    @Default('') String query,
    String? selectedTag,
    @Default(false) bool favoritesOnly,
    @Default(OtpSortBy.updatedAtDesc) OtpSortBy sortBy,
    String? selectedIssuer,
    OtpAlgorithm? algorithm,
  }) = _OtpListFilters;
}

@freezed
sealed class OtpListViewState with _$OtpListViewState {
  const OtpListViewState._();

  const factory OtpListViewState.loading() = OtpListLoading;

  const factory OtpListViewState.loaded({
    required List<OtpAccount> items,
    required int totalCount,
    required List<String> availableTags,
    required List<String> availableIssuers,
    required OtpListFilters filters,
    required bool isRefreshing,
    String? refreshErrorKey,
    @Default(false) bool isSelectionMode,
    @Default({}) Set<String> selectedIds,
  }) = OtpListLoaded;

  const factory OtpListViewState.error({required String messageKey}) =
      OtpListError;

  bool get isEmpty =>
      this is OtpListLoaded && (this as OtpListLoaded).items.isEmpty;

  bool get hasActiveFilters {
    final self = this;
    if (self is! OtpListLoaded) return false;
    final f = self.filters;
    return f.query.isNotEmpty ||
        f.selectedTag != null ||
        f.favoritesOnly ||
        f.selectedIssuer != null ||
        f.algorithm != null;
  }

  bool get isAllSelected {
    final self = this;
    return self is OtpListLoaded &&
        self.items.isNotEmpty &&
        self.items.every((e) => self.selectedIds.contains(e.id));
  }
}
