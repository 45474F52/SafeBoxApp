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
import 'package:safebox/features/cards/application/cards_list_controller.dart';
import 'package:safebox/features/identities/application/identities_list_controller.dart';
import 'package:safebox/features/notes/application/notes_list_controller.dart';
import 'package:safebox/features/otp/application/otp_list_controller.dart';
import 'package:safebox/features/passwords/application/passwords_list_controller.dart';
import 'package:safebox/shared/undo/undo_controller.dart';

import 'history_list_state.dart';

final historyListControllerProvider =
    AsyncNotifierProvider.autoDispose<
      HistoryListController,
      HistoryListViewState
    >(HistoryListController.new);

class HistoryListController extends AsyncNotifier<HistoryListViewState> {
  HistoryRepository get _history => ref.read(historyRepositoryProvider);
  PasswordsRepository get _passwords => ref.read(passwordsRepositoryProvider);
  CardsRepository get _cards => ref.read(cardsRepositoryProvider);
  OtpRepository get _otp => ref.read(otpRepositoryProvider);
  NotesRepository get _notes => ref.read(notesRepositoryProvider);
  IdentitiesRepository get _identities =>
      ref.read(identitiesRepositoryProvider);

  @override
  Future<HistoryListViewState> build() async {
    ref.listen(sessionControllerProvider, (prev, next) {
      if (prev is SessionLocked && next is SessionUnlocked) {
        unawaited(refresh());
      }
    });

    ref.listen(undoControllerProvider, (prev, next) {
      unawaited(refresh());
    });

    return _reload(isInitial: true);
  }

  Future<void> refresh() async {
    final current = state.value;
    if (current is! HistoryListLoaded) return;
    state = AsyncData(current.copyWith(isRefreshing: true));
    try {
      final next = await _reload(isInitial: false);
      state = AsyncData(next.copyWith(isRefreshing: false));
    } catch (e, st) {
      state = AsyncData(current.copyWith(isRefreshing: false));
      Error.throwWithStackTrace(e, st);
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

  void deleteSelected() {
    final s = state.value;
    if (s is! HistoryListLoaded || s.selectedIds.isEmpty) return;

    // forget() принимает entityId сущностей, а не id записей истории
    final entityIds = s.entries
        .where((e) => s.selectedIds.contains(e.id))
        .map((e) => e.entityId)
        .toSet()
        .toList(growable: false);

    state = AsyncData(
      s.copyWith(isSelectionMode: false, selectedIds: const {}),
    );

    // refresh() только ПОСЛЕ завершения удаления
    unawaited(
      _history.forget(entityIds).then((_) => refresh()).catchError((_) {}),
    );
  }

  void restoreSelected() {
    final s = state.value;
    if (s is! HistoryListLoaded || s.selectedIds.isEmpty) return;
    final selected = s.entries.where((e) => s.selectedIds.contains(e.id));

    unawaited(
      Future.wait(
        selected.map((entry) => _rollbackEntry(entry)),
      ).then((_) => refresh()).catchError((_) {}),
    );

    state = AsyncData(
      s.copyWith(isSelectionMode: false, selectedIds: const {}),
    );
  }

  void deleteAll() {
    final s = state.value;
    if (s is! HistoryListLoaded || s.entries.isEmpty) return;

    final entityIds = s.entries
        .map((e) => e.entityId)
        .toSet()
        .toList(growable: false);

    state = AsyncData(
      s.copyWith(isSelectionMode: false, selectedIds: const {}),
    );

    unawaited(
      _history.forget(entityIds).then((_) => refresh()).catchError((_) {}),
    );
  }

  Future<void> _rollbackEntry(HistoryEntry entry) async {
    final previous = entry.previous?.value;
    if (previous == null) return;

    switch (entry.action) {
      case HistoryAction.updated:
        await _restorePrevious(previous, entry.entityType);
      case HistoryAction.deleted:
        await _restoreDeleted(entry.entityId, entry.entityType);
    }

    await _history.deleteByEntity(entry.entityId);
  }

  Future<void> _restorePrevious(
    HistorySnapshot snapshot,
    VaultEntityType type,
  ) async {
    switch (type) {
      case VaultEntityType.password:
        if (snapshot is PasswordSnapshot) {
          await _safeAction(
            () => _passwords.update(snapshot.item, recordHistory: false),
          );
          ref.invalidate(passwordsListControllerProvider);
        }
      case VaultEntityType.card:
        if (snapshot is CardSnapshot) {
          await _safeAction(
            () => _cards.update(snapshot.item, recordHistory: false),
          );
          ref.invalidate(cardsListControllerProvider);
        }
      case VaultEntityType.otp:
        if (snapshot is OtpSnapshot) {
          await _safeAction(
            () => _otp.update(snapshot.item, recordHistory: false),
          );
          ref.invalidate(otpListControllerProvider);
        }
      case VaultEntityType.note:
        if (snapshot is NoteSnapshot) {
          await _safeAction(
            () => _notes.update(snapshot.item, recordHistory: false),
          );
          ref.invalidate(notesListControllerProvider);
        }
      case VaultEntityType.identity:
        if (snapshot is IdentitySnapshot) {
          await _safeAction(
            () => _identities.update(snapshot.item, recordHistory: false),
          );
          ref.invalidate(identitiesListControllerProvider);
        }
    }
  }

  Future<void> _restoreDeleted(String id, VaultEntityType type) async {
    switch (type) {
      case VaultEntityType.password:
        await _safeAction(() => _passwords.restore(id));
        ref.invalidate(passwordsListControllerProvider);
      case VaultEntityType.card:
        await _safeAction(() => _cards.restore(id));
        ref.invalidate(cardsListControllerProvider);
      case VaultEntityType.otp:
        await _safeAction(() => _otp.restore(id));
        ref.invalidate(otpListControllerProvider);
      case VaultEntityType.note:
        await _safeAction(() => _notes.restore(id));
        ref.invalidate(notesListControllerProvider);
      case VaultEntityType.identity:
        await _safeAction(() => _identities.restore(id));
        ref.invalidate(identitiesListControllerProvider);
    }
  }

  Future<HistoryListLoaded> _reload({required bool isInitial}) async {
    final entries = await _history.getRecent(limit: 100);
    return HistoryListLoaded(entries: entries, isRefreshing: !isInitial);
  }

  Future<void> _safeAction(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Игнорируем UnimplementedError для нереализованных репозиториев
    }
  }
}
