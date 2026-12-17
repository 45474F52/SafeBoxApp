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
import 'package:safebox/shared/undo/undo_controller.dart';

import 'history_list_state.dart';

final historyListControllerProvider =
    AsyncNotifierProvider.autoDispose<
      HistoryListController,
      HistoryListViewState
    >(HistoryListController.new);

class HistoryListController extends AsyncNotifier<HistoryListViewState> {
  bool _disposed = false;

  HistoryRepository get _history => ref.read(historyRepositoryProvider);
  PasswordsRepository get _passwords => ref.read(passwordsRepositoryProvider);
  CardsRepository get _cards => ref.read(cardsRepositoryProvider);
  OtpRepository get _otp => ref.read(otpRepositoryProvider);
  NotesRepository get _notes => ref.read(notesRepositoryProvider);
  IdentitiesRepository get _identities =>
      ref.read(identitiesRepositoryProvider);
  VaultRevisionController get _revision =>
      ref.read(vaultRevisionProvider.notifier);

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

  /// forget() принимает entityId сущностей, а не id записей истории.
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

    await _forget(entityIds);
  }

  Future<void> deleteAll() async {
    final s = state.value;
    if (s is! HistoryListLoaded || s.entries.isEmpty) return;

    final entityIds = s.entries
        .map((e) => e.entityId)
        .toSet()
        .toList(growable: false);

    state = AsyncData(
      s.copyWith(isSelectionMode: false, selectedIds: const {}),
    );

    await _forget(entityIds);
  }

  Future<void> _forget(List<String> entityIds) async {
    final history = _history;
    final revision = _revision;

    try {
      await history.forget(entityIds);
      revision.touchHistory();
    } catch (_) {
      _reportError('history.deleteFailed');
    }
  }

  /// Откат выбранных записей. Одна неудачная не роняет остальные.
  Future<void> restoreSelected() async {
    final s = state.value;
    if (s is! HistoryListLoaded || s.selectedIds.isEmpty) return;

    final selected = s.entries
        .where((e) => s.selectedIds.contains(e.id))
        .toList(growable: false);

    state = AsyncData(
      s.copyWith(isSelectionMode: false, selectedIds: const {}),
    );

    var failed = 0;

    for (final entry in selected) {
      if (ref.read(sessionControllerProvider) is! SessionUnlocked) break;
      try {
        await _rollbackEntry(entry);
      } catch (_) {
        failed++;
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

  Future<void> _rollbackEntry(HistoryEntry entry) async {
    switch (entry.action) {
      case HistoryAction.addedBySync:
        await _deleteEntitySilently(entry.entityId, entry.entityType);
        await _history.deleteByEntity(entry.entityId);

      case HistoryAction.updated:
      case HistoryAction.updatedBySync:
        final previous = entry.previous?.value;
        if (previous == null) {
          await _history.deleteByEntity(entry.entityId);
        } else {
          await _restorePrevious(previous, entry);
        }

      case HistoryAction.deleted:
      case HistoryAction.deletedBySync:
        await _restoreDeleted(entry.entityId, entry.entityType);

      case HistoryAction.conflict:
        await _restorePrevious(
          entry.snapshot.value,
          entry,
          recordHistory: true,
        );
    }

    // Списки фич и лента обновятся сами через ревизию.
    _revision.touch(entry.entityType, withHistory: true);
  }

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

  Future<void> _restoreDeleted(String id, VaultEntityType type) async {
    // restore() сам делает history.forget([id]).
    switch (type) {
      case VaultEntityType.password:
        await _passwords.restore(id);
      case VaultEntityType.card:
        await _cards.restore(id);
      case VaultEntityType.otp:
        await _otp.restore(id);
      case VaultEntityType.note:
        await _notes.restore(id);
      case VaultEntityType.identity:
        await _identities.restore(id);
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
    final entries = await _history.getRecent(limit: 100);
    return HistoryListLoaded(entries: entries, isRefreshing: !isInitial);
  }

  Future<void> _deleteEntitySilently(String id, VaultEntityType type) async {
    switch (type) {
      case VaultEntityType.password:
        final item = await _passwords.getById(id);
        if (item != null) {
          await _passwords.saveAll([
            item.copyWith(deletedAt: DateTime.now().toUtc()),
          ]);
        }
      case VaultEntityType.card:
        final item = await _cards.getById(id);
        if (item != null) {
          await _cards.saveAll([
            item.copyWith(deletedAt: DateTime.now().toUtc()),
          ]);
        }
      case VaultEntityType.note:
        final item = await _notes.getById(id);
        if (item != null) {
          await _notes.saveAll([
            item.copyWith(deletedAt: DateTime.now().toUtc()),
          ]);
        }
      case VaultEntityType.identity:
        final item = await _identities.getById(id);
        if (item != null) {
          await _identities.saveAll([
            item.copyWith(deletedAt: DateTime.now().toUtc()),
          ]);
        }
      case VaultEntityType.otp:
        final item = await _otp.getById(id);
        if (item != null) {
          await _otp.saveAll([
            item.copyWith(deletedAt: DateTime.now().toUtc()),
          ]);
        }
    }
  }
}
