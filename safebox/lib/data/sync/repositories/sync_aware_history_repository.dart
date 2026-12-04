import 'package:safebox/data/storage/encrypted_file_storage.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/sync_tombstone.dart';
import 'package:safebox/domain/repositories/history_repository.dart';
import 'package:safebox/domain/repositories/sync_state_repository.dart';
import 'package:safebox/domain/sync/sync_keys.dart';
import 'package:safebox/domain/entities/sync_change.dart';
import 'package:safebox/domain/sync/vector_clock.dart';

final class SyncAwareHistoryRepository implements HistoryRepository {
  SyncAwareHistoryRepository({
    required HistoryRepository inner,
    required SyncStateRepository state,
    required Future<String> Function() nodeId,
    required void Function() notifyHistory,
  }) : _inner = inner,
       _state = state,
       _nodeId = nodeId,
       _notify = notifyHistory;

  final HistoryRepository _inner;
  final SyncStateRepository _state;
  final Future<String> Function() _nodeId;
  final void Function() _notify;

  @override
  EncryptedFileStorage get storage => _inner.storage;

  @override
  Future<void> warmUp() => _inner.warmUp();

  @override
  void clearCache() => _inner.clearCache();

  @override
  Future<List<HistoryEntry>> listByEntity(String entityId) =>
      _inner.listByEntity(entityId);

  @override
  Future<List<HistoryEntry>> getRecent({int limit = 100}) =>
      _inner.getRecent(limit: limit);

  @override
  Future<void> put(HistoryEntry entry) => putAll([entry]);

  @override
  Future<void> putAll(List<HistoryEntry> entries) async {
    if (entries.isEmpty) return;
    final node = await _nodeId();
    final stamped = entries
        .map(
          (e) => e.copyWith(
            vectorClock: VectorClock.incremented(e.vectorClock, node),
          ),
        )
        .toList();
    await _inner.putAll(stamped);
    await _state.markChanged(
      stamped.map((e) => SyncKeys.history(e.entityId)).toList(),
    );
    _notify();
  }

  @override
  Future<void> forget(List<String> entityIds) async {
    if (entityIds.isEmpty) return;
    final tombs = await _tombstonesFor(entityIds);
    await _inner.forget(entityIds);
    if (tombs.isNotEmpty) await _state.putTombstones(tombs);
    await _state.markChanged(entityIds.map(SyncKeys.history).toList());
    _notify();
  }

  @override
  Future<void> deleteByEntity(String entityId) => forget([entityId]);

  @override
  Future<void> purgeOlderThan(Duration age) async {
    final before = await _inner.getRecent(limit: 1 << 30);
    await _inner.purgeOlderThan(age);
    final after = (await _inner.getRecent(
      limit: 1 << 30,
    )).map((e) => e.entityId).toSet();
    final removed = before
        .where((e) => !after.contains(e.entityId))
        .map((e) => e.entityId)
        .toList();
    if (removed.isEmpty) return;
    final tombs = <SyncTombstone>[];
    final node = await _nodeId();
    for (final entry in before) {
      if (!removed.contains(entry.entityId)) continue;
      tombs.add(
        SyncTombstone(
          entityId: entry.entityId,
          entityType: entry.entityType,
          vectorClock: VectorClock.incremented(entry.vectorClock, node),
          deletedAt: DateTime.now().toUtc(),
          kind: SyncChangeKind.history,
        ),
      );
    }
    await _state.putTombstones(tombs);
    await _state.markChanged(removed.map(SyncKeys.history).toList());
    _notify();
  }

  // ── sync-facing ──

  Future<void> applyRemote(List<HistoryEntry> entries) async {
    if (entries.isEmpty) return;
    await _inner.putAll(entries);
  }

  Future<void> forgetRemote(List<String> entityIds) async {
    if (entityIds.isEmpty) return;
    await _inner.forget(entityIds);
  }

  Future<List<SyncTombstone>> _tombstonesFor(List<String> entityIds) async {
    final node = await _nodeId();
    final now = DateTime.now().toUtc();
    final result = <SyncTombstone>[];
    for (final id in entityIds) {
      final entries = await _inner.listByEntity(id);
      if (entries.isEmpty) continue;
      final entry = entries.first;
      result.add(
        SyncTombstone(
          entityId: id,
          entityType: entry.entityType,
          vectorClock: VectorClock.incremented(entry.vectorClock, node),
          deletedAt: now,
          kind: SyncChangeKind.history,
        ),
      );
    }
    return result;
  }
}
