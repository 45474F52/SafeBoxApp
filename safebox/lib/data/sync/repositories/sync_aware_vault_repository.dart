import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/data/storage/encrypted_file_storage.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/sync_tombstone.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:safebox/domain/repositories/history_repository.dart';
import 'package:safebox/domain/repositories/sync_state_repository.dart';
import 'package:safebox/domain/repositories/vault_item_repository.dart';
import 'package:safebox/domain/sync/sync_keys.dart';
import 'package:safebox/domain/sync/vector_clock.dart';
import 'package:uuid/uuid.dart';

/// Декоратор над существующим репозиторием: VC-штамп + журнал доставки +
/// tombstone на purge. Существующие *Impl не изменены.
base class SyncAwareVaultRepository<T extends VaultItem>
    implements VaultItemRepository<T> {
  SyncAwareVaultRepository({
    required VaultItemRepository<T> inner,
    required SyncStateRepository state,
    required HistoryRepository history,
    required VaultEntityType type,
    required Future<String> Function() nodeId,
    required T Function(T item, Map<String, int> clock) withClock,
    required void Function(VaultEntityType type, {bool withHistory}) notify,
    required HistorySnapshot Function(T item) snapshotOf,
    required String Function(T item) titleOf,
  }) : _inner = inner,
       _state = state,
       _history = history,
       _type = type,
       _nodeId = nodeId,
       _withClock = withClock,
       _notify = notify,
       _snapshotOf = snapshotOf,
       _titleOf = titleOf;

  final VaultItemRepository<T> _inner;
  final SyncStateRepository _state;
  final HistoryRepository _history;
  final VaultEntityType _type;
  final Future<String> Function() _nodeId;
  final T Function(T, Map<String, int>) _withClock;
  final void Function(VaultEntityType, {bool withHistory}) _notify;
  final HistorySnapshot Function(T) _snapshotOf;
  final String Function(T) _titleOf;

  VaultEntityType get entityType => _type;

  @override
  EncryptedFileStorage get storage => _inner.storage;

  @override
  Future<void> warmUp() => _inner.warmUp();

  @override
  void clearCache() => _inner.clearCache();

  @override
  Future<void> refresh() => _inner.refresh();

  @override
  Future<List<T>> getAll() => _inner.getAll();

  @override
  Future<List<T>> getDeleted() => _inner.getDeleted();

  @override
  Future<T?> getById(String id) => _inner.getById(id);

  Future<List<T>> allWithDeleted() async => [
    ...await _inner.getAll(),
    ...await _inner.getDeleted(),
  ];

  @override
  Future<void> add(T item) async {
    await _inner.add(await _stamp(item));
    await _touch([item.id]);
    _notify(_type, withHistory: false);
  }

  @override
  Future<void> addAll(List<T> items) => saveAll(items);

  @override
  Future<void> update(T item, {bool recordHistory = true}) async {
    await _inner.update(await _stamp(item), recordHistory: recordHistory);
    await _touch([item.id]);
    _notify(_type, withHistory: recordHistory);
  }

  @override
  Future<void> saveAll(List<T> items) async {
    if (items.isEmpty) return;
    final stamped = <T>[];
    for (final item in items) {
      stamped.add(_withClock(item, await _nextClock(item)));
    }
    await _inner.saveAll(stamped);
    await _touch(stamped.map((i) => i.id).toList());
    _notify(_type, withHistory: false);
  }

  @override
  Future<void> delete(String id) => deleteMany([id]);

  @override
  Future<void> deleteMany(List<String> ids) async {
    if (ids.isEmpty) return;
    await _inner.deleteMany(ids);
    await _restamp(ids);
    await _touch(ids);
    _notify(_type, withHistory: true);
  }

  @override
  Future<void> restore(String id) async {
    await _inner.restore(id);
    await _restamp([id]);
    await _touch([id]);
    _notify(_type, withHistory: true);
  }

  @override
  Future<void> restoreMany(List<T> items) async {
    if (items.isEmpty) return;
    await _inner.restoreMany(items);
    final ids = items.map((i) => i.id).toList();
    await _restamp(ids);
    await _touch(ids);
    _notify(_type, withHistory: true);
  }

  @override
  Future<void> purge(String id) => purgeMany([id]);

  @override
  Future<void> purgeMany(List<String> ids) async {
    if (ids.isEmpty) return;
    final node = await _nodeId();
    final now = DateTime.now().toUtc();
    final tombs = <SyncTombstone>[];
    for (final id in ids) {
      final item = await _inner.getById(id);
      if (item == null) continue;
      tombs.add(
        SyncTombstone(
          entityId: id,
          entityType: _type,
          vectorClock: VectorClock.incremented(item.vectorClock, node),
          deletedAt: now,
        ),
      );
    }
    await _inner.purgeMany(ids);
    await _touch(ids);
    if (tombs.isNotEmpty) await _state.putTombstones(tombs);
    _notify(_type, withHistory: true);
  }

  Future<void> applyRemote(List<VaultItem> items) async {
    if (items.isEmpty) return;

    final changes = <T>[];
    final historyEntries = <HistoryEntry>[];
    final now = DateTime.now().toUtc();

    for (final item in items.cast<T>()) {
      final existing = await _inner.getById(item.id);

      if (existing != null) {
        // Запись существовала — сохраняем предыдущую версию в историю
        historyEntries.add(
          HistoryEntry(
            id: const Uuid().v4(),
            entityType: _type,
            entityId: item.id,
            action: HistoryAction.updated,
            title: _titleOf(existing),
            snapshot: Sensitive(_snapshotOf(existing)),
            createdAt: now,
            previous: null, // предыдущая версия — в snapshot
          ),
        );
      }

      changes.add(item);
    }

    // Применяем изменения
    await _inner.saveAll(changes);

    // Сохраняем историю
    if (historyEntries.isNotEmpty) {
      await _history.putAll(historyEntries);
    }

    await _touch(changes.map((i) => i.id).toList());
    _notify(_type, withHistory: historyEntries.isNotEmpty);
  }

  Future<void> applyRemotePurge(List<String> ids) async {
    if (ids.isEmpty) return;

    final historyEntries = <HistoryEntry>[];
    final now = DateTime.now().toUtc();

    // Сохраняем удаляемые записи в историю
    for (final id in ids) {
      final existing = await _inner.getById(id);
      if (existing != null) {
        historyEntries.add(
          HistoryEntry(
            id: const Uuid().v4(),
            entityType: _type,
            entityId: id,
            action: HistoryAction.deleted,
            title: _titleOf(existing),
            snapshot: Sensitive(_snapshotOf(existing)),
            createdAt: now,
          ),
        );
      }
    }

    await _inner.purgeMany(ids);

    if (historyEntries.isNotEmpty) {
      await _history.putAll(historyEntries);
    }

    await _touch(ids);
    _notify(_type, withHistory: historyEntries.isNotEmpty);
  }

  /// Локальная мутация обязана причинно следовать за хранимой версией,
  /// даже если пришла из старого снимка (rollback, undo, stale-редактор).
  Future<Map<String, int>> _nextClock(T item) async {
    final current = await _inner.getById(item.id);
    final tomb = await _state.tombstoneFor(SyncKeys.item(_type, item.id));
    var base = item.vectorClock;
    if (current != null) base = VectorClock.merged(base, current.vectorClock);
    if (tomb != null) base = VectorClock.merged(base, tomb.vectorClock);
    return VectorClock.incremented(base, await _nodeId());
  }

  Future<T> _stamp(T item) async => _withClock(item, await _nextClock(item));

  /// delete/restore штампует даты внутри *Impl — VC дописываем вторым проходом
  /// через saveAll (без записи в журнал, история операции сохраняется).
  Future<void> _restamp(List<String> ids) async {
    final node = await _nodeId();
    final next = <T>[];
    for (final id in ids) {
      final item = await _inner.getById(id);
      if (item == null) continue;
      next.add(
        _withClock(item, VectorClock.incremented(item.vectorClock, node)),
      );
    }
    if (next.isNotEmpty) await _inner.saveAll(next);
  }

  Future<void> _touch(List<String> ids) async {
    final keys = ids.map((id) => SyncKeys.item(_type, id)).toList();
    await _state.markChanged(keys);
    await _state.removeTombstones(keys);
  }
}
