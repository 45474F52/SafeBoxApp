import 'package:safebox/data/sync/engine/sync_batching.dart';
import 'package:safebox/data/sync/engine/sync_item_adapter.dart';
import 'package:safebox/data/sync/repositories/sync_aware_history_repository.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/sync_change.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/sync_state_repository.dart';
import 'package:safebox/domain/sync/sync_keys.dart';
import 'package:safebox/domain/sync/vector_clock.dart';

/// Сбор исходящих изменений: дельта по журналу доставки, fallback — всё.
final class SyncChangeCollector {
  const SyncChangeCollector({
    required Map<VaultEntityType, SyncItemAdapter> adapters,
    required SyncAwareHistoryRepository history,
    required SyncStateRepository state,
  }) : _adapters = adapters,
       _history = history,
       _state = state;

  final Map<VaultEntityType, SyncItemAdapter> _adapters;
  final SyncAwareHistoryRepository _history;
  final SyncStateRepository _state;

  Future<List<SyncChange>> collect({
    required String localNodeId,
    required int cursor,
    required bool delta,
  }) async {
    final revisions = delta
        ? await _state.revisionsSnapshot()
        : const <String, int>{};
    final result = <SyncChange>[];

    for (final adapter in _adapters.values) {
      for (final item in await adapter.allWithDeleted()) {
        final key = SyncKeys.item(adapter.type, item.id);
        if (delta &&
            !_changed(revisions, key, item.vectorClock, localNodeId, cursor)) {
          continue;
        }
        result.add(
          SyncChange(
            kind: SyncChangeKind.item,
            entityType: adapter.type,
            entityId: item.id,
            vectorClock: item.vectorClock,
            updatedAt: item.updatedAt,
            isDeleted: item.deletedAt != null,
            item: item,
          ),
        );
      }
    }

    for (final entry in await _history.getRecent(limit: 1 << 30)) {
      // Журнал о применении чужих изменений — локальная реакция узла.
      // Не репликуется: иначе запись вернётся автору как «от пира»
      // и перезапишет его собственную запись журнала.
      if (_isSyncGenerated(entry.action)) continue;
      final key = SyncKeys.history(entry.entityId);
      if (delta &&
          !_changed(revisions, key, entry.vectorClock, localNodeId, cursor)) {
        continue;
      }
      result.add(
        SyncChange(
          kind: SyncChangeKind.history,
          entityType: entry.entityType,
          entityId: entry.entityId,
          vectorClock: entry.vectorClock,
          updatedAt: entry.createdAt,
          history: entry,
        ),
      );
    }

    for (final tomb in await _state.tombstones()) {
      final key = SyncKeys.of(tomb.kind, tomb.entityType, tomb.entityId);
      if (delta &&
          !_changed(revisions, key, tomb.vectorClock, localNodeId, cursor)) {
        continue;
      }
      result.add(
        SyncChange(
          kind: SyncChangeKind.tombstone,
          entityType: tomb.entityType,
          entityId: tomb.entityId,
          vectorClock: tomb.vectorClock,
          updatedAt: tomb.deletedAt,
          isDeleted: true,
        ),
      );
    }

    SyncBatching.sortChanges(result);
    return result;
  }

  /// `conflict` сюда не входит — это отдельный блок (журнал конфликтов).
  bool _isSyncGenerated(HistoryAction action) =>
      action == HistoryAction.addedBySync ||
      action == HistoryAction.updatedBySync ||
      action == HistoryAction.deletedBySync;

  /// OR по VC[self] закрывает crash между записью vault и записью журнала.
  bool _changed(
    Map<String, int> revisions,
    String key,
    Map<String, int> clock,
    String localNodeId,
    int cursor,
  ) =>
      (revisions[key] ?? 0) > cursor ||
      VectorClock.at(clock, localNodeId) > cursor;
}
