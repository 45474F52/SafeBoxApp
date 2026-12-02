import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/features/history/application/history_list_controller.dart';
import 'package:safebox/shared/undo/undo_controller.dart';
import 'package:safebox/shared/undo/undo_messages.dart';

import 'otp_list_state.dart';

final otpListControllerProvider =
    AsyncNotifierProvider.autoDispose<OtpListController, OtpListViewState>(
      OtpListController.new,
    );

class OtpListController extends AsyncNotifier<OtpListViewState> {
  static const _searchDebounce = Duration(milliseconds: 300);

  final Set<String> _pendingDeletes = {};
  Timer? _searchTimer;
  List<OtpAccount> _allItems = const [];

  OtpRepository get _repo => ref.read(otpRepositoryProvider);
  UndoController get _undo => ref.read(undoControllerProvider.notifier);

  @override
  Future<OtpListViewState> build() async {
    ref.onDispose(() {
      _searchTimer?.cancel();
      _searchTimer = null;
    });
    return _reload(const OtpListFilters(), isInitial: true);
  }

  Future<void> refresh() async {
    final current = state.value;
    if (current is! OtpListLoaded) return;
    state = AsyncData(current.copyWith(isRefreshing: true));
    try {
      final next = await _reload(current.filters, isInitial: false);
      state = AsyncData(
        next.copyWith(
          isRefreshing: false,
          isSelectionMode: current.isSelectionMode,
          selectedIds: _visibleSelection(current.selectedIds, next.items),
        ),
      );
    } catch (e, st) {
      state = AsyncData(current.copyWith(isRefreshing: false));
      Error.throwWithStackTrace(e, st);
    }
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    try {
      final next = await _reload(const OtpListFilters(), isInitial: true);
      state = AsyncData(next);
    } catch (_) {
      state = const AsyncData(
        OtpListViewState.error(messageKey: 'otp.loadError'),
      );
    }
  }

  void setQuery(String raw) {
    _searchTimer?.cancel();
    final current = state.value;
    if (current is! OtpListLoaded) return;
    final query = raw.trim();
    if (query == current.filters.query) return;
    state = AsyncData(
      current.copyWith(filters: current.filters.copyWith(query: query)),
    );
    _searchTimer = Timer(_searchDebounce, () {
      final s = state.value;
      if (s is! OtpListLoaded) return;
      final items = _applyAll(s.filters);
      state = AsyncData(
        s.copyWith(
          items: items,
          selectedIds: _visibleSelection(s.selectedIds, items),
        ),
      );
    });
  }

  void setTag(String? tag) =>
      _updateFilters((f) => f.copyWith(selectedTag: tag));

  void toggleFavoritesOnly() =>
      _updateFilters((f) => f.copyWith(favoritesOnly: !f.favoritesOnly));

  void setSort(OtpSortBy sortBy) =>
      _updateFilters((f) => f.copyWith(sortBy: sortBy));

  void resetFilters() => _updateFilters((_) => const OtpListFilters());

  // --- Выделение ---

  void toggleSelectionMode() {
    final s = state.value;
    if (s is! OtpListLoaded) return;
    state = AsyncData(
      s.copyWith(isSelectionMode: !s.isSelectionMode, selectedIds: const {}),
    );
  }

  /// Включает режим выделения сам (long press).
  void toggleSelection(String id) {
    final s = state.value;
    if (s is! OtpListLoaded) return;
    final next = {...s.selectedIds};
    if (!next.remove(id)) next.add(id);
    state = AsyncData(s.copyWith(isSelectionMode: true, selectedIds: next));
  }

  /// Только видимые записи.
  void selectAll() {
    final s = state.value;
    if (s is! OtpListLoaded) return;
    state = AsyncData(
      s.copyWith(
        isSelectionMode: true,
        selectedIds: s.items.map((e) => e.id).toSet(),
      ),
    );
  }

  /// Снимает выделение, режим не трогает.
  void clearSelection() {
    final s = state.value;
    if (s is! OtpListLoaded || s.selectedIds.isEmpty) return;
    state = AsyncData(s.copyWith(selectedIds: const {}));
  }

  // --- Удаление ---

  void delete(OtpAccount item) {
    if (_pendingDeletes.contains(item.id)) return;
    final current = state.value;
    if (current is! OtpListLoaded) return;

    _pendingDeletes.add(item.id);
    _allItems = _allItems.where((e) => e.id != item.id).toList(growable: false);
    state = AsyncData(
      current.copyWith(
        items: _applyAll(current.filters),
        totalCount: _allItems.length,
        availableTags: _collectTags(_allItems),
        selectedIds: {...current.selectedIds}..remove(item.id),
      ),
    );

    _undo.schedule(
      messageKey: UndoMessageKeys.otpDeleted,
      entityId: item.id,
      commit: () async {
        // HistoryEntry(deleted, previous) пишет репозиторий атомарно с файлом.
        await _repo.delete(item.id);
        ref.invalidate(historyListControllerProvider);
        _pendingDeletes.remove(item.id);
      },
      undo: () async {
        // restore() сам делает history.forget([id]).
        await _repo.restore(item.id);
        ref.invalidate(historyListControllerProvider);
        _restoreItem(item);
        _pendingDeletes.remove(item.id);
      },
    );
  }

  void deleteSelected() {
    final s = state.value;
    if (s is! OtpListLoaded || s.selectedIds.isEmpty) return;
    final ids = s.selectedIds;
    _deleteBatch(
      s.items.where((e) => ids.contains(e.id)).toList(growable: false),
    );
  }

  /// Только отфильтрованные (видимые) записи. Подтверждение — в UI.
  void deleteAll() {
    final s = state.value;
    if (s is! OtpListLoaded || s.items.isEmpty) return;
    _deleteBatch(s.items);
  }

  /// Одна undo-операция на всю пачку.
  void _deleteBatch(List<OtpAccount> items) {
    final s = state.value;
    if (s is! OtpListLoaded) return;

    final victims = items
        .where((e) => !_pendingDeletes.contains(e.id))
        .toList(growable: false);
    if (victims.isEmpty) return;

    final ids = List<String>.unmodifiable(victims.map((e) => e.id));
    final snapshot = List<OtpAccount>.unmodifiable(victims);
    final removed = ids.toSet();

    _pendingDeletes.addAll(ids);
    _allItems = _allItems
        .where((e) => !removed.contains(e.id))
        .toList(growable: false);
    state = AsyncData(
      s.copyWith(
        items: _applyAll(s.filters),
        totalCount: _allItems.length,
        availableTags: _collectTags(_allItems),
        isSelectionMode: false,
        selectedIds: const {},
      ),
    );

    _undo.schedule(
      messageKey: UndoMessageKeys.otpsDeleted,
      entityId: 'bulk-${DateTime.now().microsecondsSinceEpoch}',
      commit: () async {
        await _repo.deleteMany(ids);
        ref.invalidate(historyListControllerProvider);
        _pendingDeletes.removeAll(ids);
      },
      undo: () async {
        await _repo.restoreMany(snapshot);
        ref.invalidate(historyListControllerProvider);
        _restoreItems(snapshot);
        _pendingDeletes.removeAll(ids);
      },
    );
  }

  void _restoreItem(OtpAccount item) => _restoreItems([item]);

  void _restoreItems(List<OtpAccount> items) {
    final known = _allItems.map((e) => e.id).toSet();
    final back = items
        .where((e) => !known.contains(e.id))
        .toList(growable: false);
    if (back.isEmpty) return;
    _allItems = [..._allItems, ...back];
    final s = state.value;
    if (s is! OtpListLoaded) return;
    state = AsyncData(
      s.copyWith(
        items: _applyAll(s.filters),
        totalCount: _allItems.length,
        availableTags: _collectTags(_allItems),
      ),
    );
  }

  // --- Internals ---

  Set<String> _visibleSelection(Set<String> selected, List<OtpAccount> items) {
    if (selected.isEmpty) return selected;
    return selected.intersection(items.map((e) => e.id).toSet());
  }

  void _updateFilters(OtpListFilters Function(OtpListFilters) mutate) {
    final s = state.value;
    if (s is! OtpListLoaded) return;
    final newFilters = mutate(s.filters);
    final items = _applyAll(newFilters);
    state = AsyncData(
      s.copyWith(
        filters: newFilters,
        items: items,
        selectedIds: _visibleSelection(s.selectedIds, items),
      ),
    );
  }

  Future<OtpListLoaded> _reload(
    OtpListFilters filters, {
    required bool isInitial,
  }) async {
    // getAll() уже отдаёт только !isDeleted; незакоммиченные удаления не воскресают.
    final all = (await _repo.getAll())
        .where((e) => !_pendingDeletes.contains(e.id))
        .toList(growable: false);
    _allItems = all;
    return OtpListLoaded(
      items: _applyAll(filters),
      totalCount: all.length,
      availableTags: _collectTags(all),
      filters: filters,
      isRefreshing: !isInitial,
    );
  }

  List<OtpAccount> _applyAll(OtpListFilters f) {
    Iterable<OtpAccount> it = _allItems;
    if (f.favoritesOnly) it = it.where((e) => e.favorite);
    if (f.selectedTag != null) {
      it = it.where((e) => e.tags.contains(f.selectedTag));
    }
    if (f.query.isNotEmpty) {
      final q = f.query.toLowerCase();
      it = it.where((e) => _matchesQuery(e, q));
    }
    return _sort(it.toList(growable: false), f.sortBy);
  }

  /// Secret не участвует в поиске никогда.
  bool _matchesQuery(OtpAccount e, String q) {
    if (e.issuer.toLowerCase().contains(q)) return true;
    if (e.account.toLowerCase().contains(q)) return true;
    for (final tag in e.tags) {
      if (tag.toLowerCase().contains(q)) return true;
    }
    return false;
  }

  List<OtpAccount> _sort(List<OtpAccount> items, OtpSortBy by) {
    final copy = List<OtpAccount>.of(items);
    switch (by) {
      case OtpSortBy.issuerAsc:
        copy.sort((a, b) => _titleOf(a).compareTo(_titleOf(b)));
      case OtpSortBy.accountAsc:
        copy.sort((a, b) => a.account.compareTo(b.account));
      case OtpSortBy.updatedAtDesc:
        copy.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
    return copy;
  }

  String _titleOf(OtpAccount e) {
    if (e.issuer.isNotEmpty) return e.issuer;
    if (e.account.isNotEmpty) return e.account;
    return e.id;
  }

  List<String> _collectTags(List<OtpAccount> items) {
    final set = <String>{};
    for (final e in items) {
      set.addAll(e.tags);
    }
    return set.toList()..sort();
  }
}
