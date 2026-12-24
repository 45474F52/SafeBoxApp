import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/utils/vault_item_titles.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:safebox/features/notes/application/notes_list_state.dart';
import 'package:safebox/shared/undo/undo_controller.dart';
import 'package:safebox/shared/undo/undo_messages.dart';

final notesListControllerProvider =
    AsyncNotifierProvider.autoDispose<NotesListController, NotesListViewState>(
      NotesListController.new,
    );

class NotesListController extends AsyncNotifier<NotesListViewState> {
  static const _searchDebounce = Duration(milliseconds: 300);
  static const _shortThreshold = 200;

  final Set<String> _pendingDeletes = {};

  Timer? _searchTimer;
  List<SecureNote> _allItems = const [];

  bool _disposed = false;

  NotesRepository get _repo => ref.read(notesRepositoryProvider);
  UndoController get _undo => ref.read(undoControllerProvider.notifier);
  VaultRevisionController get _revision =>
      ref.read(vaultRevisionProvider.notifier);

  @override
  Future<NotesListViewState> build() async {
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
      vaultRevisionProvider.select((r) => r.of(VaultEntityType.note)),
      (_, _) => unawaited(_resync()),
    );

    return _reload(const NotesListFilters(), isInitial: true);
  }

  void dismissRefreshError() {
    final value = state.value;
    if (value is NotesListLoaded && value.refreshErrorKey != null) {
      state = AsyncData(value.copyWith(refreshErrorKey: null));
    }
  }

  Future<void> refresh() async {
    final current = state.value;
    if (current is! NotesListLoaded) return;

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
          refreshErrorKey: 'notes.refreshFailed',
        ),
      );
    }
  }

  Future<void> retry() async {
    state = const AsyncLoading();

    try {
      final next = await _reload(const NotesListFilters(), isInitial: true);
      state = AsyncData(next);
    } catch (_) {
      state = const AsyncData(
        NotesListViewState.error(messageKey: 'notes.loadError'),
      );
    }
  }

  void setQuery(String raw) {
    _searchTimer?.cancel();

    final current = state.value;
    if (current is! NotesListLoaded) return;

    final query = raw.trim();
    if (query == current.filters.query) return;

    state = AsyncData(
      current.copyWith(filters: current.filters.copyWith(query: query)),
    );

    _searchTimer = Timer(_searchDebounce, () {
      final s = state.value;
      if (s is! NotesListLoaded) return;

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

  void toggleNonEmptyOnly() =>
      _updateFilters((f) => f.copyWith(nonEmptyOnly: !f.nonEmptyOnly));

  void setLengthFilter(NotesLengthFilter filter) =>
      _updateFilters((f) => f.copyWith(lengthFilter: filter));

  void setSort(NotesSortBy sortBy) =>
      _updateFilters((f) => f.copyWith(sortBy: sortBy));

  void resetFilters() => _updateFilters((_) => const NotesListFilters());

  void toggleSelectionMode() {
    final s = state.value;
    if (s is! NotesListLoaded) return;

    state = AsyncData(
      s.copyWith(isSelectionMode: !s.isSelectionMode, selectedIds: const {}),
    );
  }

  void toggleSelection(String id) {
    final s = state.value;
    if (s is! NotesListLoaded) return;

    final next = {...s.selectedIds};
    if (!next.remove(id)) next.add(id);

    state = AsyncData(s.copyWith(isSelectionMode: true, selectedIds: next));
  }

  void selectAll() {
    final s = state.value;
    if (s is! NotesListLoaded) return;

    state = AsyncData(
      s.copyWith(
        isSelectionMode: true,
        selectedIds: s.items.map((e) => e.id).toSet(),
      ),
    );
  }

  void clearSelection() {
    final s = state.value;
    if (s is! NotesListLoaded || s.selectedIds.isEmpty) return;

    state = AsyncData(s.copyWith(selectedIds: const {}));
  }

  void delete(SecureNote item) {
    if (_pendingDeletes.contains(item.id)) return;

    final current = state.value;
    if (current is! NotesListLoaded) return;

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
      messageKey: UndoMessageKeys.noteDeleted,
      entityId: item.id,
      commit: () async {
        // HistoryEntry(deleted, previous) + atomic write + rollback — в репозитории.
        await repo.delete(item.id);
        _pendingDeletes.remove(item.id);
        revision.touch(VaultEntityType.note, withHistory: true);
      },
      undo: () async {
        // restore() сам делает history.forget([id]).
        await repo.restore(item.id);
        _pendingDeletes.remove(item.id);
        _restoreItem(item);
        revision.touch(VaultEntityType.note, withHistory: true);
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
    if (s is! NotesListLoaded || s.selectedIds.isEmpty) return;

    final ids = s.selectedIds;
    _deleteBatch(
      s.items.where((e) => ids.contains(e.id)).toList(growable: false),
    );
  }

  void deleteAll() {
    final s = state.value;
    if (s is! NotesListLoaded || s.items.isEmpty) return;

    _deleteBatch(s.items);
  }

  void _deleteBatch(List<SecureNote> items) {
    final s = state.value;
    if (s is! NotesListLoaded) return;

    final victims = items
        .where((e) => !_pendingDeletes.contains(e.id))
        .toList(growable: false);

    if (victims.isEmpty) return;

    final ids = List<String>.unmodifiable(victims.map((e) => e.id));
    final snapshot = List<SecureNote>.unmodifiable(victims);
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
      messageKey: UndoMessageKeys.notesDeleted,
      entityId: 'bulk-${DateTime.now().microsecondsSinceEpoch}',
      count: victims.length,
      commit: () async {
        // Журнал пачкой (putAll) — внутри репозитория.
        await repo.deleteMany(ids);
        _pendingDeletes.removeAll(ids);
        revision.touch(VaultEntityType.note, withHistory: true);
      },
      undo: () async {
        await repo.restoreMany(snapshot);
        _pendingDeletes.removeAll(ids);
        _restoreItems(snapshot);
        revision.touch(VaultEntityType.note, withHistory: true);
      },
      onDiscard: () {
        _pendingDeletes.removeAll(ids);
        _restoreItems(snapshot);
      },
    );
  }

  void _restoreItem(SecureNote item) => _restoreItems([item]);

  void _restoreItems(List<SecureNote> items) {
    if (_disposed) return;

    final known = _allItems.map((e) => e.id).toSet();
    final back = items
        .where((e) => !known.contains(e.id))
        .toList(growable: false);

    if (back.isEmpty) return;

    _allItems = [..._allItems, ...back];

    final s = state.value;
    if (s is! NotesListLoaded) return;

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
    if (current is! NotesListLoaded) return;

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

  Set<String> _visibleSelection(Set<String> selected, List<SecureNote> items) {
    if (selected.isEmpty) return selected;
    return selected.intersection(items.map((e) => e.id).toSet());
  }

  void _updateFilters(NotesListFilters Function(NotesListFilters) mutate) {
    final s = state.value;
    if (s is! NotesListLoaded) return;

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

  Future<NotesListLoaded> _reload(
    NotesListFilters filters, {
    required bool isInitial,
  }) async {
    // getAll() отдаёт только !isDeleted; незакоммиченные удаления не воскресают.
    final all = (await _repo.getAll())
        .where((e) => !_pendingDeletes.contains(e.id))
        .toList(growable: false);

    _allItems = all;

    return NotesListLoaded(
      items: _applyAll(filters),
      totalCount: all.length,
      availableTags: _collectTags(all),
      filters: filters,
      isRefreshing: !isInitial,
    );
  }

  List<SecureNote> _applyAll(NotesListFilters f) {
    Iterable<SecureNote> it = _allItems;
    if (f.favoritesOnly) it = it.where((e) => e.favorite);
    if (f.selectedTag != null) {
      it = it.where((e) => e.tags.contains(f.selectedTag));
    }
    if (f.query.isNotEmpty) {
      final q = f.query.toLowerCase();
      it = it.where((e) => _matchesQuery(e, q));
    }
    if (f.nonEmptyOnly) {
      it = it.where((e) => e.content.value.isNotEmpty);
    }
    if (f.lengthFilter != NotesLengthFilter.all) {
      it = it.where((e) {
        final len = e.content.value.length;
        return switch (f.lengthFilter) {
          NotesLengthFilter.short => len <= _shortThreshold,
          NotesLengthFilter.long => len > _shortThreshold,
          NotesLengthFilter.all => true,
        };
      });
    }
    return _sort(it.toList(growable: false), f.sortBy);
  }

  bool _matchesQuery(SecureNote e, String q) {
    if (e.title.toLowerCase().contains(q)) return true;
    for (final tag in e.tags) {
      if (tag.toLowerCase().contains(q)) return true;
    }
    return false;
  }

  List<SecureNote> _sort(List<SecureNote> items, NotesSortBy by) {
    final copy = List<SecureNote>.of(items);

    switch (by) {
      case NotesSortBy.nameAsc:
        copy.sort((a, b) => _titleOf(a).compareTo(_titleOf(b)));
      case NotesSortBy.updatedAtDesc:
        copy.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }

    return copy;
  }

  String _titleOf(SecureNote e) => VaultItemTitles.titleOf(e);

  List<String> _collectTags(List<SecureNote> items) {
    final set = <String>{};

    for (final e in items) {
      set.addAll(e.tags);
    }

    return set.toList()..sort();
  }
}
