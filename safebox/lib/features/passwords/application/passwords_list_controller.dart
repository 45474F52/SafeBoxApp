import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/utils/vault_item_titles.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:safebox/shared/undo/undo_controller.dart';
import 'package:safebox/shared/undo/undo_messages.dart';
import 'passwords_list_state.dart';

final passwordsListControllerProvider =
    AsyncNotifierProvider.autoDispose<
      PasswordsListController,
      PasswordsListViewState
    >(PasswordsListController.new);

class PasswordsListController extends AsyncNotifier<PasswordsListViewState> {
  static const _searchDebounce = Duration(milliseconds: 300);

  final Set<String> _pendingDeletes = {};
  Timer? _searchTimer;
  List<PasswordItem> _allItems = const [];
  bool _disposed = false;

  PasswordsRepository get _repo => ref.read(passwordsRepositoryProvider);
  UndoController get _undo => ref.read(undoControllerProvider.notifier);
  VaultRevisionController get _revision =>
      ref.read(vaultRevisionProvider.notifier);

  @override
  Future<PasswordsListViewState> build() async {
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

    // Cross-feature сигнал: edit-экран, history-rollback, импорт.
    ref.listen(
      vaultRevisionProvider.select((r) => r.of(VaultEntityType.password)),
      (_, _) => unawaited(_resync()),
    );

    return _reload(const PasswordsListFilters(), isInitial: true);
  }

  void dismissRefreshError() {
    final value = state.value;
    if (value is PasswordsListLoaded && value.refreshErrorKey != null) {
      state = AsyncData(value.copyWith(refreshErrorKey: null));
    }
  }

  Future<void> refresh() async {
    final current = state.value;
    if (current is! PasswordsListLoaded) return;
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
          refreshErrorKey: 'passwords.refreshFailed',
        ),
      );
    }
  }

  /// Перечитать vault без индикатора: фильтры и выделение сохраняются.
  Future<void> _resync() async {
    if (_disposed) return;
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) return;
    final current = state.value;
    if (current is! PasswordsListLoaded) return;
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

  Future<void> retry() async {
    state = const AsyncLoading();
    try {
      final next = await _reload(const PasswordsListFilters(), isInitial: true);
      state = AsyncData(next);
    } catch (_) {
      state = const AsyncData(
        PasswordsListViewState.error(messageKey: 'passwords.loadError'),
      );
    }
  }

  void setQuery(String raw) {
    _searchTimer?.cancel();
    final current = state.value;
    if (current is! PasswordsListLoaded) return;
    final query = raw.trim();
    if (query == current.filters.query) return;
    state = AsyncData(
      current.copyWith(filters: current.filters.copyWith(query: query)),
    );
    _searchTimer = Timer(_searchDebounce, () {
      final s = state.value;
      if (s is! PasswordsListLoaded) return;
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

  void setSort(PasswordsSortBy sortBy) =>
      _updateFilters((f) => f.copyWith(sortBy: sortBy));

  void resetFilters() => _updateFilters((_) => const PasswordsListFilters());

  /// Набор фильтров из нижней панели — одним апдейтом.
  /// Поисковый запрос не сбрасывается.
  void applyFilters(PasswordsListFilters filters) =>
      _updateFilters((current) => filters.copyWith(query: current.query));

  // --- Выделение ---

  void toggleSelectionMode() {
    final s = state.value;
    if (s is! PasswordsListLoaded) return;
    state = AsyncData(
      s.copyWith(isSelectionMode: !s.isSelectionMode, selectedIds: const {}),
    );
  }

  /// Включает режим выделения сам (long press).
  void toggleSelection(String id) {
    final s = state.value;
    if (s is! PasswordsListLoaded) return;
    final next = {...s.selectedIds};
    if (!next.remove(id)) next.add(id);
    state = AsyncData(s.copyWith(isSelectionMode: true, selectedIds: next));
  }

  /// Только видимые записи.
  void selectAll() {
    final s = state.value;
    if (s is! PasswordsListLoaded) return;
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
    if (s is! PasswordsListLoaded || s.selectedIds.isEmpty) return;
    state = AsyncData(s.copyWith(selectedIds: const {}));
  }

  // --- Удаление ---

  void delete(PasswordItem item) {
    if (_pendingDeletes.contains(item.id)) return;
    final current = state.value;
    if (current is! PasswordsListLoaded) return;

    // Захват до schedule: undo живёт дольше экрана.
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
      messageKey: UndoMessageKeys.passwordDeleted,
      entityId: item.id,
      commit: () async {
        await repo.delete(item.id);
        _pendingDeletes.remove(item.id);
        revision.touch(VaultEntityType.password, withHistory: true);
      },
      undo: () async {
        await repo.restore(item.id);
        _pendingDeletes.remove(item.id);
        _restoreItem(item);
        revision.touch(VaultEntityType.password, withHistory: true);
      },
      onDiscard: () {
        _pendingDeletes.remove(item.id);
        _restoreItem(item);
      },
    );
  }

  void deleteSelected() {
    final s = state.value;
    if (s is! PasswordsListLoaded || s.selectedIds.isEmpty) return;
    final ids = s.selectedIds;
    _deleteBatch(
      s.items.where((e) => ids.contains(e.id)).toList(growable: false),
    );
  }

  /// Только отфильтрованные (видимые) записи. Подтверждение — в UI.
  void deleteAll() {
    final s = state.value;
    if (s is! PasswordsListLoaded || s.items.isEmpty) return;
    _deleteBatch(s.items);
  }

  void setDateRange(DateTimeRange? range) =>
      _updateFilters((f) => f.copyWith(dateRange: range));

  void setDateField(PasswordsDateField field) =>
      _updateFilters((f) => f.copyWith(dateField: field));

  void setHasTotp(bool? value) =>
      _updateFilters((f) => f.copyWith(hasTotp: value));

  void setStrengthFilter(PasswordsStrengthFilter filter) =>
      _updateFilters((f) => f.copyWith(strengthFilter: filter));

  /// Одна undo-операция на всю пачку.
  void _deleteBatch(List<PasswordItem> items) {
    final s = state.value;
    if (s is! PasswordsListLoaded) return;
    final victims = items
        .where((e) => !_pendingDeletes.contains(e.id))
        .toList(growable: false);
    if (victims.isEmpty) return;

    final ids = List<String>.unmodifiable(victims.map((e) => e.id));
    final snapshot = List<PasswordItem>.unmodifiable(victims);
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
      messageKey: UndoMessageKeys.passwordsDeleted,
      entityId: 'bulk-${DateTime.now().microsecondsSinceEpoch}',
      count: victims.length,
      commit: () async {
        await repo.deleteMany(ids); // журнал пачкой — putAll внутри
        _pendingDeletes.removeAll(ids);
        revision.touch(VaultEntityType.password, withHistory: true);
      },
      undo: () async {
        await repo.restoreMany(snapshot);
        _pendingDeletes.removeAll(ids);
        _restoreItems(snapshot);
        revision.touch(VaultEntityType.password, withHistory: true);
      },
      onDiscard: () {
        _pendingDeletes.removeAll(ids);
        _restoreItems(snapshot);
      },
    );
  }

  void _restoreItem(PasswordItem item) => _restoreItems([item]);

  void _restoreItems(List<PasswordItem> items) {
    if (_disposed) return;
    final known = _allItems.map((e) => e.id).toSet();
    final back = items
        .where((e) => !known.contains(e.id))
        .toList(growable: false);
    if (back.isEmpty) return;
    _allItems = [..._allItems, ...back];
    final s = state.value;
    if (s is! PasswordsListLoaded) return;
    state = AsyncData(
      s.copyWith(
        items: _applyAll(s.filters),
        totalCount: _allItems.length,
        availableTags: _collectTags(_allItems),
      ),
    );
  }

  // --- Internals ---

  /// Оставляет в выделении только видимые id.
  Set<String> _visibleSelection(
    Set<String> selected,
    List<PasswordItem> items,
  ) {
    if (selected.isEmpty) return selected;
    return selected.intersection(items.map((e) => e.id).toSet());
  }

  void _updateFilters(
    PasswordsListFilters Function(PasswordsListFilters) mutate,
  ) {
    final s = state.value;
    if (s is! PasswordsListLoaded) return;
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

  Future<PasswordsListLoaded> _reload(
    PasswordsListFilters filters, {
    required bool isInitial,
  }) async {
    // Незакоммиченные удаления не воскресают при refresh.
    final all = (await _repo.getAll())
        .where((e) => !_pendingDeletes.contains(e.id))
        .toList(growable: false);
    _allItems = all;
    return PasswordsListLoaded(
      items: _applyAll(filters),
      totalCount: all.length,
      availableTags: _collectTags(all),
      filters: filters,
      isRefreshing: !isInitial,
    );
  }

  List<PasswordItem> _applyAll(PasswordsListFilters f) {
    Iterable<PasswordItem> it = _allItems;
    if (f.favoritesOnly) it = it.where((e) => e.favorite);
    if (f.selectedTag != null) {
      it = it.where((e) => e.tags.contains(f.selectedTag));
    }
    if (f.query.isNotEmpty) {
      final q = f.query.toLowerCase();
      it = it.where((e) => _matchesQuery(e, q));
    }
    if (f.dateRange != null) {
      final start = f.dateRange!.start;
      final end = DateTime(
        f.dateRange!.end.year,
        f.dateRange!.end.month,
        f.dateRange!.end.day,
        23,
        59,
        59,
        999,
      );
      it = it.where((e) {
        final date = f.dateField == PasswordsDateField.createdAt
            ? e.createdAt
            : e.updatedAt;
        return !date.isBefore(start) && !date.isAfter(end);
      });
    }
    if (f.hasTotp != null) {
      it = it.where((e) => (e.totpSeed != null) == f.hasTotp!);
    }
    if (f.strengthFilter != PasswordsStrengthFilter.all) {
      it = it.where((e) {
        final score = e.strengthScore;
        return switch (f.strengthFilter) {
          PasswordsStrengthFilter.weak => score < 0.4,
          PasswordsStrengthFilter.medium => score >= 0.4 && score <= 0.7,
          PasswordsStrengthFilter.strong => score > 0.7,
          PasswordsStrengthFilter.all => true,
        };
      });
    }
    return _sort(it.toList(growable: false), f.sortBy);
  }

  bool _matchesQuery(PasswordItem e, String q) {
    if (e.title.toLowerCase().contains(q)) return true;
    if (e.login.toLowerCase().contains(q)) return true;
    if (e.url.toLowerCase().contains(q)) return true;
    for (final tag in e.tags) {
      if (tag.toLowerCase().contains(q)) return true;
    }
    return false;
  }

  List<PasswordItem> _sort(List<PasswordItem> items, PasswordsSortBy by) {
    final copy = List<PasswordItem>.of(items);
    switch (by) {
      case PasswordsSortBy.nameAsc:
        copy.sort((a, b) => _titleOf(a).compareTo(_titleOf(b)));
      case PasswordsSortBy.updatedAtDesc:
        copy.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case PasswordsSortBy.strengthDesc:
        copy.sort((a, b) => b.strengthScore.compareTo(a.strengthScore));
    }
    return copy;
  }

  String _titleOf(PasswordItem e) => VaultItemTitles.titleOf(e);

  List<String> _collectTags(List<PasswordItem> items) {
    final set = <String>{};
    for (final e in items) {
      set.addAll(e.tags);
    }
    return set.toList()..sort();
  }
}
