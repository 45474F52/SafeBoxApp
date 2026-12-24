import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/utils/vault_item_titles.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:safebox/features/cards/application/cards_list_state.dart';
import 'package:safebox/shared/undo/undo_controller.dart';
import 'package:safebox/shared/undo/undo_messages.dart';

final cardsListControllerProvider =
    AsyncNotifierProvider.autoDispose<CardsListController, CardsListViewState>(
      CardsListController.new,
    );

class CardsListController extends AsyncNotifier<CardsListViewState> {
  static const _searchDebounce = Duration(milliseconds: 300);
  static const _expiringWindow = Duration(days: 90);

  final Set<String> _pendingDeletes = {};

  Timer? _searchTimer;

  List<BankCard> _allItems = const [];
  List<String> _availableBanks = const [];

  bool _disposed = false;

  CardsRepository get _repo => ref.read(cardsRepositoryProvider);
  UndoController get _undo => ref.read(undoControllerProvider.notifier);
  VaultRevisionController get _revision =>
      ref.read(vaultRevisionProvider.notifier);

  @override
  Future<CardsListViewState> build() async {
    ref.onDispose(() {
      _disposed = true;
      _searchTimer?.cancel();
      _searchTimer = null;
    });

    ref.listen(sessionControllerProvider, (prev, next) {
      if (prev is SessionLocked && next is SessionUnlocked) {
        unawaited(_resync());
      }
    });

    // Единственный cross-feature канал: edit-экран, history-rollback, импорт.
    ref.listen(
      vaultRevisionProvider.select((r) => r.of(VaultEntityType.card)),
      (_, _) => unawaited(_resync()),
    );

    return _reload(const CardsListFilters(), isInitial: true);
  }

  void dismissRefreshError() {
    final value = state.value;
    if (value is CardsListLoaded && value.refreshErrorKey != null) {
      state = AsyncData(value.copyWith(refreshErrorKey: null));
    }
  }

  Future<void> refresh() async {
    final current = state.value;
    if (current is! CardsListLoaded) return;

    state = AsyncData(
      current.copyWith(isRefreshing: true, refreshErrorKey: null),
    );

    try {
      final next = await _reload(current.filters, isInitial: false);
      state = AsyncData(
        next.copyWith(
          isRefreshing: false,
          isSelectionMode: current.isSelectionMode,
          selectedIds: _visibleSelection(current.selectedIds, next.items),
        ),
      );
    } catch (_) {
      // stale-while-revalidate: список остаётся, ошибку показывает UI.
      state = AsyncData(
        current.copyWith(
          isRefreshing: false,
          refreshErrorKey: 'cards.refreshFailed',
        ),
      );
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

  void setBank(String? bank) =>
      _updateFilters((f) => f.copyWith(selectedBank: bank));

  void toggleExpiringOnly() =>
      _updateFilters((f) => f.copyWith(expiringOnly: !f.expiringOnly));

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

    // Захват до schedule: undo-операция живёт дольше экрана.
    final repo = _repo;
    final revision = _revision;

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
      messageKey: UndoMessageKeys.cardDeleted,
      entityId: item.id,
      commit: () async {
        // HistoryEntry(deleted, previous) + atomic write + rollback — в репозитории.
        await repo.delete(item.id);
        _pendingDeletes.remove(item.id);
        revision.touch(VaultEntityType.card, withHistory: true);
      },
      undo: () async {
        // restore() сам делает history.forget([id]).
        await repo.restore(item.id);
        _pendingDeletes.remove(item.id);
        _restoreItem(item);
        revision.touch(VaultEntityType.card, withHistory: true);
      },
      onDiscard: () {
        // Плашку смахнули/отменили: удаление не состоялось — возвращаем в UI.
        _pendingDeletes.remove(item.id);
        _restoreItem(item);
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
    final repo = _repo;
    final revision = _revision;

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
      messageKey: UndoMessageKeys.cardsDeleted,
      entityId: 'bulk-${DateTime.now().microsecondsSinceEpoch}',
      count: victims.length,
      commit: () async {
        // Журнал пачкой (putAll) — внутри репозитория.
        await repo.deleteMany(ids);
        _pendingDeletes.removeAll(ids);
        revision.touch(VaultEntityType.card, withHistory: true);
      },
      undo: () async {
        await repo.restoreMany(snapshot);
        _pendingDeletes.removeAll(ids);
        _restoreItems(snapshot);
        revision.touch(VaultEntityType.card, withHistory: true);
      },
      onDiscard: () {
        _pendingDeletes.removeAll(ids);
        _restoreItems(snapshot);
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

  /// Перечитать vault без индикатора: фильтры и выделение сохраняются.
  Future<void> _resync() async {
    if (_disposed) return;
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) return;

    final current = state.value;
    if (current is! CardsListLoaded) return;

    try {
      final next = await _reload(current.filters, isInitial: false);
      if (ref.read(sessionControllerProvider) is! SessionUnlocked) return;
      if (_disposed) return;

      state = AsyncData(
        next.copyWith(
          isRefreshing: false,
          isSelectionMode: current.isSelectionMode,
          selectedIds: _visibleSelection(current.selectedIds, next.items),
        ),
      );
    } catch (_) {
      // Фоновая синхронизация: молча оставляем stale-данные.
    }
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
    // getAll() отдаёт только !isDeleted; незакоммиченные удаления не воскресают.
    final all = (await _repo.getAll())
        .where((e) => !_pendingDeletes.contains(e.id))
        .toList(growable: false);

    _allItems = all;
    _availableBanks = _collectBanks(all);

    return CardsListLoaded(
      items: _applyAll(filters),
      totalCount: all.length,
      availableTags: _collectTags(all),
      filters: filters,
      isRefreshing: !isInitial,
      availableBanks: _availableBanks,
    );
  }

  List<BankCard> _applyAll(CardsListFilters f) {
    Iterable<BankCard> it = _allItems;
    if (f.favoritesOnly) it = it.where((e) => e.favorite);
    if (f.selectedTag != null) {
      it = it.where((e) => e.tags.contains(f.selectedTag));
    }
    if (f.query.isNotEmpty) {
      final q = f.query.toLowerCase();
      it = it.where((e) => _matchesQuery(e, q));
    }
    if (f.selectedBank != null) {
      it = it.where((e) => e.bank == f.selectedBank);
    }
    if (f.expiringOnly) {
      final now = DateTime.now();
      final deadline = now.add(_expiringWindow);
      it = it.where((e) {
        final expiry = _expiryDate(e);
        return !expiry.isAfter(deadline);
      });
    }
    return _sort(it.toList(growable: false), f.sortBy);
  }

  DateTime _expiryDate(BankCard c) {
    final nextMonth = c.expiryMonth == 12
        ? DateTime(c.expiryYear + 1, 1, 1)
        : DateTime(c.expiryYear, c.expiryMonth + 1, 1);
    return nextMonth.subtract(const Duration(days: 1));
  }

  bool _matchesQuery(BankCard e, String q) {
    if (e.holderName.toLowerCase().contains(q)) return true;
    if (e.bank.toLowerCase().contains(q)) return true;
    for (final tag in e.tags) {
      if (tag.toLowerCase().contains(q)) return true;
    }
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

  String _titleOf(BankCard e) => VaultItemTitles.titleOf(e);

  List<String> _collectBanks(List<BankCard> items) {
    final set = <String>{};
    for (final e in items) {
      if (e.bank.isNotEmpty) set.add(e.bank);
    }
    return set.toList()..sort();
  }

  List<String> _collectTags(List<BankCard> items) {
    final set = <String>{};

    for (final e in items) {
      set.addAll(e.tags);
    }

    return set.toList()..sort();
  }
}
