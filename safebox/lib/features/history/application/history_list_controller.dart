import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/history_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/repositories/vault_item_repository.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:safebox/features/history/application/history_delete_progress.dart';
import 'package:safebox/shared/undo/undo_controller.dart';

import 'history_list_state.dart';
import 'history_restore_progress.dart';

final historyListControllerProvider =
    AsyncNotifierProvider.autoDispose<
      HistoryListController,
      HistoryListViewState
    >(HistoryListController.new);

/// Ветка отката записи журнала.
enum _RestoreKind {
  undelete,
  rollbackPrevious,
  conflict,
  softDelete,
  forgetOnly,
}

/// Пачка записей одного типа и одной ветки. Между чанками — отмена.
final class _RestoreChunk {
  const _RestoreChunk(this.type, this.kind, this.entries);

  final VaultEntityType type;
  final _RestoreKind kind;
  final List<HistoryEntry> entries;

  List<String> get entityIds =>
      entries.map((e) => e.entityId).toList(growable: false);
}

class HistoryListController extends AsyncNotifier<HistoryListViewState> {
  /// Сколько записей журнал отдаёт в ленту экрана.
  static const _feedLimit = 1000;

  /// «Удалить всё» работает по всему журналу, а не по ленте.
  static const _allLimit = 1 << 30;

  /// Целевое число чанков на операцию: 100 записей → 10×10, 1000 → 10×100.
  /// Размер чанка вычисляется от объёма выборки, не константа.
  static const _targetChunkCount = 10;

  /// conflict-ветка восстанавливает по одной записи: крупный чанк надолго
  /// блокирует отмену, поэтому режем мельче остальных.
  static const _conflictChunkSize = 10;

  bool _disposed = false;
  bool _restoring = false;
  bool _deleting = false;
  bool _restoreCancelRequested = false;
  bool _deleteCancelRequested = false;

  HistoryRepository get _history => ref.read(historyRepositoryProvider);
  PasswordsRepository get _passwords => ref.read(passwordsRepositoryProvider);
  CardsRepository get _cards => ref.read(cardsRepositoryProvider);
  OtpRepository get _otp => ref.read(otpRepositoryProvider);
  NotesRepository get _notes => ref.read(notesRepositoryProvider);
  IdentitiesRepository get _identities =>
      ref.read(identitiesRepositoryProvider);
  VaultRevisionController get _revision =>
      ref.read(vaultRevisionProvider.notifier);

  /// ceil(total / 10), минимум 1.
  static int _chunkSizeFor(int total) {
    if (total <= 0) return 1;
    final size = (total / _targetChunkCount).ceil();
    return size < 1 ? 1 : size;
  }

  @override
  Future<HistoryListViewState> build() async {
    ref.onDispose(() => _disposed = true);

    ref.listen(sessionControllerProvider, (prev, next) {
      if (prev is SessionLocked && next is SessionUnlocked) {
        unawaited(refresh());
      }
    });

    // select по «значимым» полям: без него refresh() дёргается на каждом
    // тике плашки undo (10 раз в секунду).
    ref.listen(
      undoControllerProvider.select(
        (s) => (s.operations.length, s.isBusy, s.failure),
      ),
      (_, _) => unawaited(refresh()),
    );

    // Журнал меняют все vault-мутации и forget из этого же экрана.
    ref.listen(
      vaultRevisionProvider.select((r) => r.history),
      (_, _) => unawaited(refresh()),
    );

    return _reload(isInitial: true);
  }

  Future<void> refresh() async {
    if (_disposed) return;
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) return;
    final current = state.value;
    if (current is! HistoryListLoaded) return;

    state = AsyncData(
      current.copyWith(isRefreshing: true, refreshErrorKey: null),
    );
    try {
      final next = await _reload(isInitial: false);
      if (_disposed) return;
      if (ref.read(sessionControllerProvider) is! SessionUnlocked) return;
      state = AsyncData(
        next.copyWith(
          isRefreshing: false,
          isSelectionMode: current.isSelectionMode,
          selectedIds: _visibleSelection(current.selectedIds, next.entries),
        ),
      );
    } catch (_) {
      if (_disposed) return;
      if (ref.read(sessionControllerProvider) is! SessionUnlocked) {
        state = AsyncData(current.copyWith(isRefreshing: false));
        return;
      }
      state = AsyncData(
        current.copyWith(
          isRefreshing: false,
          refreshErrorKey: 'history.refreshFailed',
        ),
      );
    }
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    try {
      final next = await _reload(isInitial: true);
      state = AsyncData(next);
    } catch (_) {
      state = const AsyncData(
        HistoryListViewState.error(messageKey: 'history.loadError'),
      );
    }
  }

  void toggleSelectionMode() {
    final s = state.value;
    if (s is! HistoryListLoaded) return;
    state = AsyncData(
      s.copyWith(isSelectionMode: !s.isSelectionMode, selectedIds: const {}),
    );
  }

  void toggleSelection(String id) {
    final s = state.value;
    if (s is! HistoryListLoaded) return;
    final next = {...s.selectedIds};
    if (!next.remove(id)) next.add(id);
    state = AsyncData(s.copyWith(isSelectionMode: true, selectedIds: next));
  }

  void selectAll() {
    final s = state.value;
    if (s is! HistoryListLoaded) return;
    state = AsyncData(
      s.copyWith(
        isSelectionMode: true,
        selectedIds: s.entries.map((e) => e.id).toSet(),
      ),
    );
  }

  void clearSelection() {
    final s = state.value;
    if (s is! HistoryListLoaded || s.selectedIds.isEmpty) return;
    state = AsyncData(s.copyWith(selectedIds: const {}));
  }

  void dismissError() {
    final s = state.value;
    if (s is! HistoryListLoaded || s.errorMessageKey == null) return;
    state = AsyncData(s.copyWith(errorMessageKey: null));
  }

  /// Удалить выбранные записи ленты.
  Future<void> deleteSelected() async {
    final s = state.value;
    if (s is! HistoryListLoaded || s.selectedIds.isEmpty) return;
    final entityIds = s.entries
        .where((e) => s.selectedIds.contains(e.id))
        .map((e) => e.entityId)
        .toSet()
        .toList(growable: false);

    state = AsyncData(
      s.copyWith(isSelectionMode: false, selectedIds: const {}),
    );
    await _deleteInChunks(entityIds);
  }

  /// Удалить ВЕСЬ журнал, включая записи за пределами ленты.
  Future<void> deleteAll() async {
    if (_deleting) return;
    final s = state.value;
    if (s is! HistoryListLoaded || s.entries.isEmpty) return;

    final List<HistoryEntry> all;
    try {
      all = await _history.getRecent(limit: _allLimit);
    } catch (_) {
      _reportError('history.deleteFailed');
      return;
    }
    if (_disposed || _deleting) return;
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) return;
    if (all.isEmpty) return;

    final entityIds = all
        .map((e) => e.entityId)
        .toSet()
        .toList(growable: false);

    final current = state.value;
    if (current is HistoryListLoaded) {
      state = AsyncData(
        current.copyWith(isSelectionMode: false, selectedIds: const {}),
      );
    }
    await _deleteInChunks(entityIds);
  }

  Future<void> _deleteInChunks(List<String> entityIds) async {
    if (_deleting || entityIds.isEmpty) return;
    _deleting = true;
    _deleteCancelRequested = false;

    final chunkSize = _chunkSizeFor(entityIds.length);

    // Держим progress-провайдер живым на время операции: autoDispose иначе
    // убьёт его между чанками, как только диалог потеряет подписку.
    final keepAlive = ref.listen<HistoryDeleteProgress?>(
      historyDeleteProgressProvider,
      (_, _) {},
    );
    final progress = ref.read(historyDeleteProgressProvider.notifier);
    progress.begin(total: entityIds.length);

    var deleted = 0;
    var failed = 0;
    var cancelled = false;

    try {
      for (var i = 0; i < entityIds.length; i += chunkSize) {
        if (_disposed) break;
        if (_deleteCancelRequested ||
            ref.read(sessionControllerProvider) is! SessionUnlocked) {
          cancelled = _deleteCancelRequested;
          break;
        }
        final chunk = entityIds.skip(i).take(chunkSize).toList();
        try {
          await _history.forget(chunk);
          deleted += chunk.length;
        } catch (_) {
          failed += chunk.length;
        }
        if (_disposed) break;
        progress.update(processed: deleted + failed, deleted: deleted);
      }
    } finally {
      _deleting = false;
      if (!_disposed) {
        progress.finish(
          deleted: deleted,
          total: entityIds.length,
          failed: failed,
          cancelled: cancelled,
        );
      }
      keepAlive.close();
      if (deleted > 0) _revision.touchHistory();
      if (failed > 0) _reportError('history.deleteFailed');
    }
  }

  // --- Массовое восстановление: батчи по типу+ветке, чанки, отмена ---

  /// Отмена из progress-диалога. Уже восстановленное остаётся.
  void cancelRestore() {
    if (!_restoring) return;
    _restoreCancelRequested = true;
    ref.read(historyRestoreProgressProvider.notifier).markCancelRequested();
  }

  void cancelDelete() {
    if (!_deleting) return;
    _deleteCancelRequested = true;
    ref.read(historyDeleteProgressProvider.notifier).markCancelRequested();
  }

  /// Откат выбранных записей. Один чанк = одна перезапись vault (+журнал).
  /// Неудачный чанк не роняет остальные.
  Future<void> restoreSelected() async {
    final s = state.value;
    if (s is! HistoryListLoaded || s.selectedIds.isEmpty || _restoring) return;
    final selected = s.entries
        .where((e) => s.selectedIds.contains(e.id))
        .toList(growable: false);

    state = AsyncData(
      s.copyWith(isSelectionMode: false, selectedIds: const {}),
    );

    _restoring = true;
    _restoreCancelRequested = false;
    final progress = ref.read(historyRestoreProgressProvider.notifier);
    progress.begin(total: selected.length);

    var restored = 0;
    var failed = 0;
    var cancelled = false;

    try {
      for (final chunk in _buildChunks(selected)) {
        if (_restoreCancelRequested ||
            ref.read(sessionControllerProvider) is! SessionUnlocked) {
          cancelled = _restoreCancelRequested;
          break;
        }
        try {
          await _rollbackChunk(chunk);
          restored += chunk.entries.length;
        } catch (_) {
          failed += chunk.entries.length;
        }
        // Один touch на чанк (≤ K штук) вместо N: списки и лента обновятся сами.
        _revision.touch(chunk.type, withHistory: true);
        if (!_disposed) {
          progress.update(processed: restored + failed, restored: restored);
        }
      }
    } finally {
      _restoring = false;
      if (!_disposed) {
        progress.finish(
          restored: restored,
          total: selected.length,
          failed: failed,
          cancelled: cancelled,
        );
      }
    }

    if (failed > 0) {
      _reportError(
        failed == selected.length
            ? 'history.rollbackFailed'
            : 'history.rollbackPartial',
      );
    }
  }

  /// Группы по (тип, ветка) — один чанк = один вызов репозитория,
  /// поэтому чанков не может быть меньше числа групп.
  List<_RestoreChunk> _buildChunks(List<HistoryEntry> selected) {
    final chunkSize = _chunkSizeFor(selected.length);
    final groups = <(VaultEntityType, _RestoreKind), List<HistoryEntry>>{};
    for (final entry in selected) {
      final key = (entry.entityType, _kindOf(entry));
      (groups[key] ??= []).add(entry);
    }

    final chunks = <_RestoreChunk>[];
    for (final MapEntry(:key, :value) in groups.entries) {
      final size =
          key.$2 == _RestoreKind.conflict && chunkSize > _conflictChunkSize
          ? _conflictChunkSize
          : chunkSize;
      for (var i = 0; i < value.length; i += size) {
        chunks.add(
          _RestoreChunk(
            key.$1,
            key.$2,
            value.skip(i).take(size).toList(growable: false),
          ),
        );
      }
    }
    return chunks;
  }

  _RestoreKind _kindOf(HistoryEntry entry) => switch (entry.action) {
    HistoryAction.addedBySync => _RestoreKind.softDelete,
    HistoryAction.updated || HistoryAction.updatedBySync =>
      entry.previous == null
          ? _RestoreKind.forgetOnly
          : _RestoreKind.rollbackPrevious,
    HistoryAction.deleted ||
    HistoryAction.deletedBySync => _RestoreKind.undelete,
    HistoryAction.conflict => _RestoreKind.conflict,
  };

  Future<void> _rollbackChunk(_RestoreChunk chunk) async {
    switch (chunk.kind) {
      case _RestoreKind.forgetOnly:
        await _history.forget(chunk.entityIds);
      case _RestoreKind.undelete:
        await _undeleteChunk(chunk);
      case _RestoreKind.rollbackPrevious:
        await _rollbackPreviousChunk(chunk);
      case _RestoreKind.softDelete:
        await _softDeleteChunk(chunk);
      case _RestoreKind.conflict:
        // Conflict редок: per-entry update(recordHistory: true) держит
        // запись журнала в data-слое, семантика 1:1 со старым кодом.
        // Размер чанка ограничен _conflictChunkSize ради отзывчивой отмены.
        for (final entry in chunk.entries) {
          await _restorePrevious(
            entry.snapshot.value,
            entry,
            recordHistory: true,
          );
        }
    }
  }

  /// deleted/deletedBySync: restoreMany одним write; журнал съедается внутри.
  /// Purged-сущности пропускаются — как одиночный restore(id).
  Future<void> _undeleteChunk(_RestoreChunk chunk) async {
    final ids = chunk.entityIds;
    switch (chunk.type) {
      case VaultEntityType.password:
        await _undelete(_passwords, ids);
      case VaultEntityType.card:
        await _undelete(_cards, ids);
      case VaultEntityType.otp:
        await _undelete(_otp, ids);
      case VaultEntityType.note:
        await _undelete(_notes, ids);
      case VaultEntityType.identity:
        await _undelete(_identities, ids);
    }
  }

  Future<void> _undelete<T extends VaultItem>(
    VaultItemRepository<T> repo,
    List<String> entityIds,
  ) async {
    final deleted = {for (final i in await repo.getDeleted()) i.id: i};
    final items = entityIds
        .map((id) => deleted[id])
        .whereType<T>()
        .toList(growable: false);
    if (items.isEmpty) return;
    await repo.restoreMany(items);
  }

  /// updated/updatedBySync c previous: saveAll(previous) одним write + forget.
  /// Существующую stamp'им updatedAt=now (как update), отсутствующую
  /// добавляем as-is (как saveAll в старом одиночном коде).
  Future<void> _rollbackPreviousChunk(_RestoreChunk chunk) async {
    switch (chunk.type) {
      case VaultEntityType.password:
        await _rollbackPrevious(
          _passwords,
          chunk,
          (s) => s is PasswordSnapshot ? s.item : null,
          (i, now) =>
              i.copyWith(deletedAt: null, updatedAt: now ?? i.updatedAt),
        );
      case VaultEntityType.card:
        await _rollbackPrevious(
          _cards,
          chunk,
          (s) => s is CardSnapshot ? s.item : null,
          (i, now) =>
              i.copyWith(deletedAt: null, updatedAt: now ?? i.updatedAt),
        );
      case VaultEntityType.otp:
        await _rollbackPrevious(
          _otp,
          chunk,
          (s) => s is OtpSnapshot ? s.item : null,
          (i, now) =>
              i.copyWith(deletedAt: null, updatedAt: now ?? i.updatedAt),
        );
      case VaultEntityType.note:
        await _rollbackPrevious(
          _notes,
          chunk,
          (s) => s is NoteSnapshot ? s.item : null,
          (i, now) =>
              i.copyWith(deletedAt: null, updatedAt: now ?? i.updatedAt),
        );
      case VaultEntityType.identity:
        await _rollbackPrevious(
          _identities,
          chunk,
          (s) => s is IdentitySnapshot ? s.item : null,
          (i, now) =>
              i.copyWith(deletedAt: null, updatedAt: now ?? i.updatedAt),
        );
    }
  }

  Future<void> _rollbackPrevious<T extends VaultItem>(
    VaultItemRepository<T> repo,
    _RestoreChunk chunk,
    T? Function(HistorySnapshot snapshot) extract,
    T Function(T item, DateTime? updatedAt) prepare,
  ) async {
    final byId = await _currentById(repo);
    final now = DateTime.now().toUtc();
    final items = <T>[];
    for (final entry in chunk.entries) {
      final snapshot = entry.previous?.value;
      final item = snapshot == null ? null : extract(snapshot);
      if (item == null || item.id != entry.entityId) {
        throw const VaultException('history: snapshot mismatch');
      }
      items.add(prepare(item, byId.containsKey(item.id) ? now : null));
    }
    await repo.saveAll(items);
    await _history.forget(chunk.entityIds);
  }

  /// addedBySync: мягко удалить существующие (saveAll, без stamp updatedAt —
  /// как старый _deleteEntitySilently) + forget одним write.
  Future<void> _softDeleteChunk(_RestoreChunk chunk) async {
    final ids = chunk.entityIds;
    switch (chunk.type) {
      case VaultEntityType.password:
        await _softDelete(
          _passwords,
          ids,
          (i, now) => i.copyWith(deletedAt: now),
        );
      case VaultEntityType.card:
        await _softDelete(_cards, ids, (i, now) => i.copyWith(deletedAt: now));
      case VaultEntityType.otp:
        await _softDelete(_otp, ids, (i, now) => i.copyWith(deletedAt: now));
      case VaultEntityType.note:
        await _softDelete(_notes, ids, (i, now) => i.copyWith(deletedAt: now));
      case VaultEntityType.identity:
        await _softDelete(
          _identities,
          ids,
          (i, now) => i.copyWith(deletedAt: now),
        );
    }
  }

  Future<void> _softDelete<T extends VaultItem>(
    VaultItemRepository<T> repo,
    List<String> entityIds,
    T Function(T item, DateTime now) stamp,
  ) async {
    final byId = await _currentById(repo);
    final now = DateTime.now().toUtc();
    final items = entityIds
        .map((id) => byId[id])
        .whereType<T>()
        .map((i) => stamp(i, now))
        .toList(growable: false);
    if (items.isNotEmpty) await repo.saveAll(items);
    await _history.forget(entityIds);
  }

  /// Активные + удалённые одним проходом кэша (без getById в цикле).
  Future<Map<String, T>> _currentById<T extends VaultItem>(
    VaultItemRepository<T> repo,
  ) async {
    final all = await repo.getAll();
    final deleted = await repo.getDeleted();
    return {for (final i in all) i.id: i, for (final i in deleted) i.id: i};
  }

  // --- Одиночный откат (только conflict-ветка) ---

  Future<void> _restorePrevious(
    HistorySnapshot snapshot,
    HistoryEntry entry, {
    bool recordHistory = false,
  }) async {
    switch (snapshot) {
      case PasswordSnapshot(:final item):
        await _restore(
          _passwords,
          item.copyWith(deletedAt: null),
          entry,
          recordHistory: recordHistory,
        );
      case CardSnapshot(:final item):
        await _restore(
          _cards,
          item.copyWith(deletedAt: null),
          entry,
          recordHistory: recordHistory,
        );
      case OtpSnapshot(:final item):
        await _restore(
          _otp,
          item.copyWith(deletedAt: null),
          entry,
          recordHistory: recordHistory,
        );
      case NoteSnapshot(:final item):
        await _restore(
          _notes,
          item.copyWith(deletedAt: null),
          entry,
          recordHistory: recordHistory,
        );
      case IdentitySnapshot(:final item):
        await _restore(
          _identities,
          item.copyWith(deletedAt: null),
          entry,
          recordHistory: recordHistory,
        );
    }
    if (!recordHistory) await _history.deleteByEntity(entry.entityId);
  }

  Future<void> _restore<T extends VaultItem>(
    VaultItemRepository<T> repo,
    T item,
    HistoryEntry entry, {
    required bool recordHistory,
  }) async {
    if (item.id != entry.entityId) {
      throw const VaultException('history: snapshot mismatch');
    }
    final current = await repo.getById(item.id);
    if (current == null) {
      await repo.saveAll([item]);
    } else {
      await repo.update(item, recordHistory: recordHistory);
    }
  }

  void _reportError(String messageKey) {
    if (_disposed) return;
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) return;
    final s = state.value;
    if (s is! HistoryListLoaded) return;
    state = AsyncData(s.copyWith(errorMessageKey: messageKey));
  }

  Set<String> _visibleSelection(
    Set<String> selected,
    List<HistoryEntry> entries,
  ) {
    if (selected.isEmpty) return selected;
    return selected.intersection(entries.map((e) => e.id).toSet());
  }

  Future<HistoryListLoaded> _reload({required bool isInitial}) async {
    final entries = await _history.getRecent(limit: _feedLimit);
    return HistoryListLoaded(entries: entries, isRefreshing: !isInitial);
  }
}
