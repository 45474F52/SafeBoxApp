import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/history_entry.dart';

part 'history_list_state.freezed.dart';

@freezed
sealed class HistoryListViewState with _$HistoryListViewState {
  const HistoryListViewState._();

  const factory HistoryListViewState.loading() = HistoryListLoading;

  const factory HistoryListViewState.loaded({
    required List<HistoryEntry> entries,
    required bool isRefreshing,
    String? errorMessageKey,
    
    String? refreshErrorKey,
    @Default(false) bool isSelectionMode,
    @Default({}) Set<String> selectedIds,
  }) = HistoryListLoaded;

  const factory HistoryListViewState.error({required String messageKey}) =
      HistoryListError;

  bool get isEmpty =>
      this is HistoryListLoaded && (this as HistoryListLoaded).entries.isEmpty;

  bool get isAllSelected {
    final self = this;
    return self is HistoryListLoaded &&
        self.entries.isNotEmpty &&
        self.entries.every((e) => self.selectedIds.contains(e.id));
  }
}
