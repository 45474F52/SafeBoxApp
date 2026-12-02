import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/history_repository.dart';
import 'package:safebox/features/cards/application/cards_list_state.dart';
import 'package:safebox/features/history/application/history_list_controller.dart';
import 'package:safebox/shared/undo/undo_controller.dart';
import 'package:safebox/shared/undo/undo_messages.dart';
import 'package:uuid/uuid.dart';

final cardsListControllerProvider =
    AsyncNotifierProvider.autoDispose<CardsListController, CardsListViewState>(
      CardsListController.new,
    );

class CardsListController extends AsyncNotifier<CardsListViewState> {
  static const _searchDebounce = Duration(milliseconds: 300);

  final Set<String> _pendingDeletes = {};

  Timer? _searchTimer;
  List<BankCard> _allItems = const [];

  bool _disposed = false;

  CardsRepository get _repo => ref.read(cardsRepositoryProvider);
  UndoController get _undo => ref.read(undoControllerProvider.notifier);

  @override
  Future<CardsListViewState> build() async {
    ref.onDispose(() {
      _disposed = true;
      _searchTimer?.cancel();
      _searchTimer = null;
    });

    return _reload(const CardsListFilters(), isInitial: true);
  }

  Future<void> refresh() async {
    final current = state.value;
    if (current is! CardsListLoaded) return;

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
      final next = await _reload(const CardsListFilters(), isInitial: true);
      state = AsyncData(next);
    } catch (_) {
      state = const AsyncData(
        CardsListViewState.error(messageKey: 'cards.loadError'),
      );
    }
  }

  void setQuery(String raw) {
    _searchTimer?.cancel();

    final current = state.value;
    if (current is! CardsListLoaded) return;

    final query = raw.trim();
    if (query == current.filters.query) return;

    state = AsyncData(
      current.copyWith(filters: current.filters.copyWith(query: query)),
    );

    _searchTimer = Timer(_searchDebounce, () {
      final s = state.value;
      if (s is! CardsListLoaded) return;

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

  void setSort(CardsSortBy sortBy) =>
      _updateFilters((f) => f.copyWith(sortBy: sortBy));

  void resetFilters() => _updateFilters((_) => const CardsListFilters());

  void toggleSelectionMode() {
    final s = state.value;
    if (s is! CardsListLoaded) return;

    state = AsyncData(
      s.copyWith(isSelectionMode: !s.isSelectionMode, selectedIds: const {}),
    );
  }

  void toggleSelection(String id) {
    final s = state.value;
    if (s is! CardsListLoaded) return;

    final next = {...s.selectedIds};
    if (!next.remove(id)) next.add(id);

    state = AsyncData(s.copyWith(isSelectionMode: true, selectedIds: next));
  }

  void selectAll() {
    final s = state.value;
    if (s is! CardsListLoaded) return;

    state = AsyncData(
      s.copyWith(
        isSelectionMode: true,
        selectedIds: s.items.map((e) => e.id).toSet(),
      ),
    );
  }

  void clearSelection() {
    final s = state.value;
    if (s is! CardsListLoaded || s.selectedIds.isEmpty) return;

    state = AsyncData(s.copyWith(selectedIds: const {}));
  }

  void delete(BankCard item) {
    if (_pendingDeletes.contains(item.id)) return;

    final current = state.value;
    if (current is! CardsListLoaded) return;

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

    final repo = _repo;
    final history = ref.read(historyRepositoryProvider);

    var committed = false;
    var canceled = false;

    _undo.schedule(
      messageKey: UndoMessageKeys.cardDeleted,
      entityId: item.id,
      commit: () async {
        if (canceled) return;

        try {
          await history.put(
            HistoryEntry(
              id: const Uuid().v4(),
              entityType: VaultEntityType.card,
              entityId: item.id,
              action: HistoryAction.deleted,
              title: _historyTitle(item),
              snapshot: Sensitive(HistorySnapshot.card(item)),
              previous: Sensitive(HistorySnapshot.card(item)),
              createdAt: DateTime.now().toUtc(),
            ),
          );

          _invalidateHistorySafely();
        } catch (_) {
          // Ошибка истории не должна ломать удаление.
        }

        await repo.delete(item.id);

        committed = true;
        _pendingDeletes.remove(item.id);
      },
      undo: () async {
        // Если commit ещё не применялся — это отмена запланированного удаления.
        if (!committed) {
          canceled = true;
          _pendingDeletes.remove(item.id);
          _restoreItem(item);
          return;
        }

        // Если commit уже был применён — реально восстанавливаем карту.
        await repo.restore(item.id);

        try {
          await history.deleteByEntity(item.id);
          _invalidateHistorySafely();
        } catch (_) {
          // Если записи истории нет — не считаем это ошибкой.
        }

        _restoreItem(item);
        _pendingDeletes.remove(item.id);
      },
    );
  }

  void deleteSelected() {
    final s = state.value;
    if (s is! CardsListLoaded || s.selectedIds.isEmpty) return;

    final ids = s.selectedIds;
    _deleteBatch(
      s.items.where((e) => ids.contains(e.id)).toList(growable: false),
    );
  }

  void deleteAll() {
    final s = state.value;
    if (s is! CardsListLoaded || s.items.isEmpty) return;

    _deleteBatch(s.items);
  }

  void _deleteBatch(List<BankCard> items) {
    final s = state.value;
    if (s is! CardsListLoaded) return;

    final victims = items
        .where((e) => !_pendingDeletes.contains(e.id))
        .toList(growable: false);

    if (victims.isEmpty) return;

    final ids = List<String>.unmodifiable(victims.map((e) => e.id));
    final snapshot = List<BankCard>.unmodifiable(victims);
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

    final repo = _repo;
    final history = ref.read(historyRepositoryProvider);

    var committed = false;
    var canceled = false;

    _undo.schedule(
      messageKey: UndoMessageKeys.cardsDeleted,
      entityId: 'bulk-${DateTime.now().microsecondsSinceEpoch}',
      commit: () async {
        if (canceled) return;

        for (final item in snapshot) {
          try {
            await history.put(
              HistoryEntry(
                id: const Uuid().v4(),
                entityType: VaultEntityType.card,
                entityId: item.id,
                action: HistoryAction.deleted,
                title: _historyTitle(item),
                snapshot: Sensitive(HistorySnapshot.card(item)),
                previous: Sensitive(HistorySnapshot.card(item)),
                createdAt: DateTime.now().toUtc(),
              ),
            );

            _invalidateHistorySafely();
          } catch (_) {
            // Ошибка истории не должна ломать массовое удаление.
          }
        }

        await repo.deleteMany(ids);

        committed = true;
        _pendingDeletes.removeAll(ids);
      },
      undo: () async {
        // Если commit ещё не применялся — просто отменяем удаление.
        if (!committed) {
          canceled = true;
          _pendingDeletes.removeAll(ids);
          _restoreItems(snapshot);
          return;
        }

        await repo.restoreMany(snapshot);

        try {
          for (final item in snapshot) {
            await history.deleteByEntity(item.id);
          }

          _invalidateHistorySafely();
        } catch (_) {
          // Если части записей истории нет — не считаем это ошибкой.
        }

        _restoreItems(snapshot);
        _pendingDeletes.removeAll(ids);
      },
    );
  }

  void _restoreItem(BankCard item) => _restoreItems([item]);

  void _restoreItems(List<BankCard> items) {
    if (_disposed) return;

    final known = _allItems.map((e) => e.id).toSet();
    final back = items
        .where((e) => !known.contains(e.id))
        .toList(growable: false);

    if (back.isEmpty) return;

    _allItems = [..._allItems, ...back];

    final s = state.value;
    if (s is! CardsListLoaded) return;

    state = AsyncData(
      s.copyWith(
        items: _applyAll(s.filters),
        totalCount: _allItems.length,
        availableTags: _collectTags(_allItems),
      ),
    );
  }

  Set<String> _visibleSelection(Set<String> selected, List<BankCard> items) {
    if (selected.isEmpty) return selected;
    return selected.intersection(items.map((e) => e.id).toSet());
  }

  void _updateFilters(CardsListFilters Function(CardsListFilters) mutate) {
    final s = state.value;
    if (s is! CardsListLoaded) return;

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

  Future<CardsListLoaded> _reload(
    CardsListFilters filters, {
    required bool isInitial,
  }) async {
    final all = (await _repo.getAll())
        .where((e) => !_pendingDeletes.contains(e.id))
        .toList(growable: false);

    _allItems = all;

    return CardsListLoaded(
      items: _applyAll(filters),
      totalCount: all.length,
      availableTags: _collectTags(all),
      filters: filters,
      isRefreshing: !isInitial,
    );
  }

  List<BankCard> _applyAll(CardsListFilters f) {
    Iterable<BankCard> it = _allItems;

    if (f.favoritesOnly) {
      it = it.where((e) => e.favorite);
    }

    if (f.selectedTag != null) {
      it = it.where((e) => e.tags.contains(f.selectedTag));
    }

    if (f.query.isNotEmpty) {
      final q = f.query.toLowerCase();
      it = it.where((e) => _matchesQuery(e, q));
    }

    return _sort(it.toList(growable: false), f.sortBy);
  }

  bool _matchesQuery(BankCard e, String q) {
    if (e.bank.toLowerCase().contains(q)) return true;

    final masked = _maskedNumber(e).toLowerCase();
    if (masked.isNotEmpty && masked.contains(q)) return true;

    final digits = _digits(e.number.value);
    if (digits.isNotEmpty && digits.endsWith(q)) return true;

    for (final tag in e.tags) {
      if (tag.toLowerCase().contains(q)) return true;
    }

    final notes = e.notes?.value.toLowerCase() ?? '';
    if (notes.contains(q)) return true;

    return false;
  }

  List<BankCard> _sort(List<BankCard> items, CardsSortBy by) {
    final copy = List<BankCard>.of(items);

    switch (by) {
      case CardsSortBy.nameAsc:
        copy.sort((a, b) => _titleOf(a).compareTo(_titleOf(b)));
      case CardsSortBy.updatedAtDesc:
        copy.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }

    return copy;
  }

  String _titleOf(BankCard e) {
    if (e.bank.isNotEmpty) return e.bank;
    if (e.holderName.isNotEmpty) return e.holderName;

    final masked = _maskedNumber(e);
    if (masked.isNotEmpty) return masked;

    return e.id;
  }

  String _historyTitle(BankCard e) {
    final masked = _maskedNumber(e);
    return masked.isEmpty ? e.id : masked;
  }

  String _maskedNumber(BankCard e) {
    final digits = _digits(e.number.value);

    if (digits.isEmpty) return '';
    if (digits.length < 4) return '****';

    return '**** ${digits.substring(digits.length - 4)}';
  }

  String _digits(String value) => value.replaceAll(RegExp(r'\D'), '');

  List<String> _collectTags(List<BankCard> items) {
    final set = <String>{};

    for (final e in items) {
      set.addAll(e.tags);
    }

    return set.toList()..sort();
  }

  void _invalidateHistorySafely() {
    if (_disposed) return;

    try {
      ref.invalidate(historyListControllerProvider);
    } catch (_) {
      // Если провайдер уже недоступен — не ломаем undo/commit.
    }
  }
}
