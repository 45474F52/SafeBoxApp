import 'dart:convert';

import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/data/sync/engine/sync_item_adapter.dart';
import 'package:safebox/data/sync/repositories/sync_aware_history_repository.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/sync_change.dart';
import 'package:safebox/domain/entities/sync_conflict.dart';
import 'package:safebox/domain/entities/sync_report.dart';
import 'package:safebox/domain/entities/sync_tombstone.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:safebox/domain/repositories/sync_state_repository.dart';
import 'package:safebox/domain/sync/sync_keys.dart';
import 'package:safebox/domain/sync/vector_clock.dart';
import 'package:uuid/uuid.dart';

/// VC-сравнение → ЛПП по updatedAt при concurrent.
/// Проигравшая версия уходит в History(conflict) со ссылкой на победителя.
/// Эхо с идентичным содержимым гасится без истории и отчёта.
final class SyncMergeEngine {
  const SyncMergeEngine({
    required Map<VaultEntityType, SyncItemAdapter> adapters,
    required SyncAwareHistoryRepository history,
    required SyncStateRepository state,
    required Future<String> Function() nodeId,
    required void Function(VaultEntityType type, {bool withHistory}) notify,
    required void Function() notifyHistory,
  }) : _adapters = adapters,
       _history = history,
       _state = state,
       _nodeId = nodeId,
       _notify = notify,
       _notifyHistory = notifyHistory;

  final Map<VaultEntityType, SyncItemAdapter> _adapters;
  final SyncAwareHistoryRepository _history;
  final SyncStateRepository _state;
  final Future<String> Function() _nodeId;
  final void Function(VaultEntityType, {bool withHistory}) _notify;
  final void Function() _notifyHistory;

  Future<SyncReport> apply(
    List<SyncChange> changes, {
    required String remoteNodeId,
  }) async {
    if (changes.isEmpty) return const SyncReport();
    final localNode = await _nodeId();
    final touched = <String>{};
    final types = <VaultEntityType>{};
    final conflicts = <SyncConflict>[];
    var imported = 0;
    var updated = 0;
    var deleted = 0;
    var skippedSelf = 0;
    var skippedDuplicate = 0;
    var historyTouched = false;

    for (final change in changes) {
      switch (change.kind) {
        case SyncChangeKind.tombstone:
          final done = await _applyTombstone(change, localNode, remoteNodeId);
          if (done) {
            deleted++;
            touched.add(
              SyncKeys.of(change.kind, change.entityType, change.entityId),
            );
            types.add(change.entityType);
            if (change.entityId.isNotEmpty) historyTouched = true;
          } else {
            skippedDuplicate++;
          }
        case SyncChangeKind.history:
          final isForget = change.isDeleted && change.history == null;
          final done = isForget
              ? await _applyTombstone(change, localNode, remoteNodeId)
              : await _applyHistory(change);
          if (done) {
            if (isForget) {
              deleted++;
            } else {
              updated++;
            }
            touched.add(SyncKeys.history(change.entityId));
            historyTouched = true;
          } else {
            skippedDuplicate++;
          }
        case SyncChangeKind.item:
          final outcome = await _applyItem(change, localNode, remoteNodeId);
          imported += outcome.imported;
          updated += outcome.updated;
          skippedSelf += outcome.skippedSelf;
          skippedDuplicate += outcome.skippedDuplicate;
          if (outcome.applied) {
            touched.add(SyncKeys.item(change.entityType, change.entityId));
            types.add(change.entityType);
          }
          if (outcome.conflict != null) conflicts.add(outcome.conflict!);
      }
    }

    if (touched.isNotEmpty) await _state.markChanged(touched.toList());
    for (final type in types) {
      _notify(type, withHistory: true);
    }
    if (historyTouched) _notifyHistory();

    return SyncReport(
      imported: imported,
      updated: updated,
      deleted: deleted,
      skippedSelf: skippedSelf,
      skippedDuplicate: skippedDuplicate,
      pulled: changes.length,
      conflicts: conflicts,
    );
  }

  Future<_ItemOutcome> _applyItem(
    SyncChange change,
    String localNode,
    String remoteNodeId,
  ) async {
    final adapter = _adapters[change.entityType];
    final remote = change.item;
    if (adapter == null || remote == null) {
      return const _ItemOutcome(skippedDuplicate: 1);
    }
    if (remote.id != change.entityId) throw const SyncProtocolException();
    final remoteClock = change.vectorClock;

    final tombKey = SyncKeys.of(
      SyncChangeKind.item,
      change.entityType,
      change.entityId,
    );
    final tomb = await _state.tombstoneFor(tombKey);
    if (tomb != null) {
      final cmp = VectorClock.compare(tomb.vectorClock, remoteClock);
      if (cmp == VectorClockOrder.after || cmp == VectorClockOrder.equal) {
        return const _ItemOutcome(skippedDuplicate: 1);
      }
      await _state.removeTombstones([tombKey]);
    }

    final local = await adapter.byId(change.entityId);

    if (local == null) {
      await adapter.write([adapter.withClock(remote, remoteClock)]);
      await _history.put(
        HistoryEntry(
          id: const Uuid().v4(),
          entityType: change.entityType,
          entityId: change.entityId,
          action: remote.deletedAt != null
              ? HistoryAction.deletedBySync
              : HistoryAction.addedBySync,
          title: adapter.titleOf(remote),
          snapshot: Sensitive(adapter.snapshotOf(remote)),
          previous: null,
          createdAt: DateTime.now().toUtc(),
          vectorClock: remoteClock,
        ),
      );
      return const _ItemOutcome(imported: 1);
    }

    // Эхо: содержимое идентично — молча домерживаем VC.
    if (_sameContent(adapter, local, remote)) {
      final mergedClock = VectorClock.merged(local.vectorClock, remoteClock);
      if (mergedClock != local.vectorClock) {
        await adapter.write([adapter.withClock(remote, mergedClock)]);
      }
      return const _ItemOutcome(skippedSelf: 1);
    }

    switch (VectorClock.compare(local.vectorClock, remoteClock)) {
      case VectorClockOrder.equal:
      case VectorClockOrder.after:
        return const _ItemOutcome(skippedDuplicate: 1);

      case VectorClockOrder.before:
        final mergedClock = VectorClock.merged(local.vectorClock, remoteClock);
        // Если синхронно уже применена актуальная запись конфликта для этой
        // сущности — не перетираем её записью обновления/удаления.
        if (!await _hasCurrentConflict(change.entityId, remoteClock)) {
          await _history.put(
            HistoryEntry(
              id: const Uuid().v4(),
              entityType: change.entityType,
              entityId: change.entityId,
              action: _mutationAction(local, remote),
              title: adapter.titleOf(local),
              snapshot: Sensitive(adapter.snapshotOf(local)),
              previous: null,
              createdAt: DateTime.now().toUtc(),
              vectorClock: mergedClock,
            ),
          );
        }
        await adapter.write([adapter.withClock(remote, mergedClock)]);
        return const _ItemOutcome(updated: 1);

      case VectorClockOrder.concurrent:
        final remoteWins = _lww(
          remote.updatedAt,
          local.updatedAt,
          remoteNodeId,
          localNode,
        );
        final merged = VectorClock.incremented(
          VectorClock.merged(local.vectorClock, remoteClock),
          localNode,
        );
        final winner = remoteWins ? remote : local;
        final loser = remoteWins ? local : remote;
        final winnerNode = remoteWins ? remoteNodeId : localNode;
        final loserNode = remoteWins ? localNode : remoteNodeId;
        await adapter.write([adapter.withClock(winner, merged)]);
        await _history.put(
          HistoryEntry(
            id: const Uuid().v4(),
            entityType: change.entityType,
            entityId: change.entityId,
            action: HistoryAction.conflict,
            title: adapter.titleOf(loser),
            snapshot: Sensitive(adapter.snapshotOf(loser)),
            previous: Sensitive(adapter.snapshotOf(winner)),
            createdAt: DateTime.now().toUtc(),
            vectorClock: merged,
            conflictWinnerNodeId: winnerNode,
          ),
        );
        return _ItemOutcome(
          updated: 1,
          conflict: SyncConflict(
            entityId: change.entityId,
            entityType: change.entityType,
            title: adapter.titleOf(winner),
            winnerNodeId: winnerNode,
            loserNodeId: loserNode,
            resolvedAt: DateTime.now().toUtc(),
          ),
        );
    }
  }

  /// Удаление (появился deletedAt) → deletedBySync, иначе updatedBySync.
  HistoryAction _mutationAction(VaultItem local, VaultItem remote) =>
      (remote.deletedAt != null && local.deletedAt == null)
      ? HistoryAction.deletedBySync
      : HistoryAction.updatedBySync;

  /// Есть ли для сущности запись конфликта, не старее входящей версии.
  /// Такой конфликт относится именно к этому обмену — его не перетираем.
  Future<bool> _hasCurrentConflict(
    String entityId,
    Map<String, int> itemClock,
  ) async {
    final existing = await _history.listByEntity(entityId);
    for (final e in existing) {
      if (e.action == HistoryAction.conflict &&
          VectorClock.compare(e.vectorClock, itemClock) !=
              VectorClockOrder.before) {
        return true;
      }
    }
    return false;
  }

  /// Содержимое без служебных полей (VC, updatedAt).
  bool _sameContent(SyncItemAdapter adapter, VaultItem a, VaultItem b) {
    final mapA = Map<String, dynamic>.from(adapter.encode(a))
      ..remove('vectorClock')
      ..remove('updatedAt');
    final mapB = Map<String, dynamic>.from(adapter.encode(b))
      ..remove('vectorClock')
      ..remove('updatedAt');
    return jsonEncode(mapA) == jsonEncode(mapB);
  }

  Future<bool> _applyHistory(SyncChange change) async {
    final remote = change.history;
    if (remote == null) return false;
    final existing = await _history.listByEntity(change.entityId);
    if (existing.isEmpty) {
      await _history.applyRemote([remote]);
      return true;
    }
    final local = existing.first;
    switch (VectorClock.compare(local.vectorClock, remote.vectorClock)) {
      case VectorClockOrder.equal:
      case VectorClockOrder.after:
        return false;
      case VectorClockOrder.before:
        await _history.applyRemote([
          remote.copyWith(
            vectorClock: VectorClock.merged(
              local.vectorClock,
              remote.vectorClock,
            ),
          ),
        ]);
        return true;
      case VectorClockOrder.concurrent:
        if (local.createdAt.isAfter(remote.createdAt)) return false;
        await _history.applyRemote([
          remote.copyWith(
            vectorClock: VectorClock.merged(
              local.vectorClock,
              remote.vectorClock,
            ),
          ),
        ]);
        return true;
    }
  }

  Future<bool> _applyTombstone(
    SyncChange change,
    String localNode,
    String remoteNodeId,
  ) async {
    final tomb = SyncTombstone(
      entityId: change.entityId,
      entityType: change.entityType,
      vectorClock: change.vectorClock,
      deletedAt: change.updatedAt,
      kind: change.kind == SyncChangeKind.history
          ? SyncChangeKind.history
          : SyncChangeKind.item,
    );

    final existingTomb = await _state.tombstoneFor(
      SyncKeys.of(change.kind, change.entityType, change.entityId),
    );
    if (existingTomb != null &&
        VectorClock.compare(existingTomb.vectorClock, change.vectorClock) !=
            VectorClockOrder.before) {
      return false;
    }

    if (change.kind == SyncChangeKind.history) {
      final existing = await _history.listByEntity(change.entityId);
      if (existing.isNotEmpty &&
          VectorClock.compare(existing.first.vectorClock, change.vectorClock) ==
              VectorClockOrder.after) {
        return false;
      }
      await _history.forgetRemote([change.entityId]);
      await _state.putTombstones([tomb]);
      return true;
    }

    final adapter = _adapters[change.entityType];
    if (adapter == null) return false;
    final local = await adapter.byIdWithDeleted(change.entityId);
    if (local != null &&
        VectorClock.compare(local.vectorClock, change.vectorClock) ==
            VectorClockOrder.after) {
      return false;
    }

    // Сначала чистим старую историю, потом пишем deletedBySync.
    // Раньше было наоборот — forgetRemote стирал только что созданную запись.
    await _history.forgetRemote([change.entityId]);
    if (local != null) {
      await _history.put(
        HistoryEntry(
          id: const Uuid().v4(),
          entityType: change.entityType,
          entityId: change.entityId,
          action: HistoryAction.deletedBySync,
          title: adapter.titleOf(local),
          snapshot: Sensitive(adapter.snapshotOf(local)),
          previous: null,
          createdAt: DateTime.now().toUtc(),
          vectorClock: change.vectorClock,
        ),
      );
    }
    await adapter.purge([change.entityId]);
    await _state.putTombstones([tomb]);
    return true;
  }

  bool _lww(
    DateTime remoteAt,
    DateTime localAt,
    String remoteNode,
    String localNode,
  ) {
    final result = remoteAt.isAfter(localAt)
        ? true
        : localAt.isAfter(remoteAt)
        ? false
        : remoteNode.compareTo(localNode) > 0;
    AppLogger.debug(
      'LWW: remote=$remoteAt local=$localAt '
      'remoteNode=$remoteNode localNode=$localNode result=$result',
    );
    if (remoteAt.isAfter(localAt)) return true;
    if (localAt.isAfter(remoteAt)) return false;
    return remoteNode.compareTo(localNode) > 0;
  }
}

final class _ItemOutcome {
  const _ItemOutcome({
    this.imported = 0,
    this.updated = 0,
    this.skippedSelf = 0,
    this.skippedDuplicate = 0,
    this.conflict,
  });

  final int imported;
  final int updated;
  final int skippedSelf;
  final int skippedDuplicate;
  final SyncConflict? conflict;

  bool get applied => imported > 0 || updated > 0;
}
