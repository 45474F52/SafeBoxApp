import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/history_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/session/session_providers.dart';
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
      case HistoryAction.updated:
        final previous = entry.previous?.value;
        if (previous == null) {
          // Нечего восстанавливать — просто гасим запись журнала.
          await _history.deleteByEntity(entry.entityId);
        } else {
          await _restorePrevious(previous, entry);
        }
      case HistoryAction.deleted:
        await _restoreDeleted(entry.entityId, entry.entityType);
    }

    // Списки фич и лента обновятся сами через ревизию.
    _revision.touch(entry.entityType, withHistory: true);
  }

  Future<void> _restorePrevious(
    HistorySnapshot snapshot,
    HistoryEntry entry,
  ) async {
    switch (entry.entityType) {
      case VaultEntityType.password:
        if (snapshot is PasswordSnapshot) {
          await _passwords.update(snapshot.item, recordHistory: false);
        }
      case VaultEntityType.card:
        if (snapshot is CardSnapshot) {
          await _cards.update(snapshot.item, recordHistory: false);
        }
      case VaultEntityType.otp:
        if (snapshot is OtpSnapshot) {
          await _otp.update(snapshot.item, recordHistory: false);
        }
      case VaultEntityType.note:
        if (snapshot is NoteSnapshot) {
          await _notes.update(snapshot.item, recordHistory: false);
        }
      case VaultEntityType.identity:
        if (snapshot is IdentitySnapshot) {
          await _identities.update(snapshot.item, recordHistory: false);
        }
    }

    // update(recordHistory: false) журнал не трогает — гасим запись сами.
    await _history.deleteByEntity(entry.entityId);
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
}