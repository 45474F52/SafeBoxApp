import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/data/mappers/vault_json.dart';
import 'package:safebox/data/repositories/serialized_repository.dart';
import 'package:safebox/data/repositories/vault_participant.dart';
import 'package:safebox/data/storage/encrypted_file_storage.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:safebox/domain/repositories/history_repository.dart';
import 'package:safebox/domain/repositories/vault_item_repository.dart';
import 'package:uuid/uuid.dart';

abstract base class VaultItemRepositoryBase<T extends VaultItem>
    with SerializedRepository
    implements VaultItemRepository<T>, VaultParticipant {
  VaultItemRepositoryBase({
    required EncryptedFileStorage storage,
    required HistoryRepository history,
    this.onMutated,
  }) : _storage = storage,
       _history = history;

  final EncryptedFileStorage _storage;
  final HistoryRepository _history;
  final void Function()? onMutated;
  List<T>? _cache;

  VaultEntityType get entityType;
  T fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson(T item);
  HistorySnapshot snapshotOf(T item);
  String titleOf(T item);
  T stampUpdated(T item, DateTime now);
  T stampDeleted(T item, DateTime now);
  T stampRestored(T item, DateTime now);

  @override
  EncryptedFileStorage get storage => _storage;

  @override
  void clearCache() => _cache = null;

  @override
  Future<void> warmUp() => refresh();

  @override
  Future<void> refresh() => serialized(() async {
    _cache = await _load();
  });

  @override
  Future<List<T>> getAll() async =>
      List.unmodifiable((await _loaded()).where((i) => !i.isDeleted));

  @override
  Future<List<T>> getDeleted() async =>
      List.unmodifiable((await _loaded()).where((i) => i.isDeleted));

  @override
  Future<T?> getById(String id) async {
    final matches = (await _loaded()).where((i) => i.id == id);
    return matches.isEmpty ? null : matches.first;
  }

  @override
  Future<void> add(T item) => serialized(() async {
    final items = await _loaded();
    if (items.any((i) => i.id == item.id)) {
      throw VaultException('${entityType.name}: id already exists');
    }
    await _persist([...items, item], null);
  });

  @override
  Future<void> addAll(List<T> items) => saveAll(items);

  @override
  Future<void> update(T item, {bool recordHistory = true}) =>
      serialized(() async {
        final items = await _loaded();
        final index = items.indexWhere((i) => i.id == item.id);
        if (index == -1) {
          throw VaultException('${entityType.name}: item not found');
        }
        final before = items[index];
        final updated = stampUpdated(item, DateTime.now().toUtc());
        await _persist(
          [...items]..[index] = updated,
          recordHistory
              ? _entry(updated, HistoryAction.updated, previous: before)
              : null,
        );
      });

  @override
  Future<void> saveAll(List<T> items) => serialized(() async {
    if (items.isEmpty) return;
    final merged = [...await _loaded()];
    final indexById = {for (var i = 0; i < merged.length; i++) merged[i].id: i};
    for (final item in items) {
      final index = indexById[item.id];
      if (index == null) {
        merged.add(item);
        indexById[item.id] = merged.length - 1;
      } else {
        merged[index] = item;
      }
    }
    await _persist(merged, null);
  });

  @override
  Future<void> delete(String id) => serialized(() async {
    final items = await _loaded();
    final index = items.indexWhere((i) => i.id == id && !i.isDeleted);
    if (index == -1) return;
    final before = items[index];
    final deleted = stampDeleted(before, DateTime.now().toUtc());
    await _persist(
      [...items]..[index] = deleted,
      _entry(deleted, HistoryAction.deleted, previous: before),
    );
  });

  @override
  Future<void> deleteMany(List<String> ids) => serialized(() async {
    final wanted = ids.toSet();
    if (wanted.isEmpty) return;
    final items = await _loaded();
    final now = DateTime.now().toUtc();
    final next = [...items];
    final entries = <HistoryEntry>[];

    for (var i = 0; i < next.length; i++) {
      final item = next[i];
      if (item.isDeleted || !wanted.contains(item.id)) continue;
      final before = item;
      final deleted = stampDeleted(item, now);
      next[i] = deleted;
      entries.add(_entry(deleted, HistoryAction.deleted, previous: before));
    }

    if (entries.isEmpty) return;
    await _persistMany(next, entries);
  });

  @override
  Future<void> restore(String id) => serialized(() async {
    final items = await _loaded();
    final index = items.indexWhere((i) => i.id == id && i.isDeleted);
    if (index == -1) return;
    final restored = stampRestored(items[index], DateTime.now().toUtc());
    await _persist([...items]..[index] = restored, null, forgetIds: [id]);
  });

  @override
  Future<void> restoreMany(List<T> items) => serialized(() async {
    if (items.isEmpty) return;
    final now = DateTime.now().toUtc();
    final next = [...await _loaded()];
    final indexById = {for (var i = 0; i < next.length; i++) next[i].id: i};
    final ids = <String>[];

    for (final item in items) {
      final index = indexById[item.id];
      if (index == null) {
        next.add(stampRestored(item, now));
        indexById[item.id] = next.length - 1;
        ids.add(item.id);
      } else if (next[index].isDeleted) {
        next[index] = stampRestored(next[index], now);
        ids.add(item.id);
      }
    }

    if (ids.isEmpty) return;
    await _persist(next, null, forgetIds: ids);
  });

  @override
  Future<void> purge(String id) => purgeMany([id]);

  @override
  Future<void> purgeMany(List<String> ids) => serialized(() async {
    final wanted = ids.toSet();
    if (wanted.isEmpty) return;
    final items = await _loaded();
    final next = items.where((i) => !wanted.contains(i.id)).toList();
    if (next.length == items.length) return;
    await _persist(next, null, forgetIds: ids);
  });

  @override
  Future<String> exportRawJson() async {
    final items = await _loaded();
    return VaultJson.encodeAsync(
      items.map(toJson).toList(growable: false),
      entityType.name,
    );
  }

  @override
  Future<void> importRawJson(String json) => serialized(() async {
    final items = await VaultJson.decodeListAsync(
      json,
      entityType.name,
      fromJson,
    );
    await _storage.write(json);
    _cache = items;
    onMutated?.call();
  });

  @override
  Future<void> clear() => serialized(() async {
    final emptyJson = await VaultJson.encodeAsync([], entityType.name);
    await _storage.write(emptyJson);
    _cache = <T>[];
    onMutated?.call();
  });

  // --- internals ---

  Future<List<T>> _loaded() async => _cache ??= await _load();

  Future<List<T>> _load() async {
    final raw = await _storage.read();
    if (raw == null) return [];
    return VaultJson.decodeListAsync(raw, entityType.name, fromJson);
  }

  Future<String> _encode(List<T> items) => VaultJson.encodeAsync(
    items.map(toJson).toList(growable: false),
    entityType.name,
  );

  Future<void> _persist(
    List<T> next,
    HistoryEntry? entry, {
    List<String> forgetIds = const [],
  }) async {
    final previous = _cache ?? <T>[];
    await _storage.write(await _encode(next));
    try {
      if (entry != null) await _history.put(entry);
      if (forgetIds.isNotEmpty) await _history.forget(forgetIds);
    } catch (_) {
      try {
        await _storage.write(await _encode(previous));
      } catch (_) {
        AppLogger.error('Vault <${entityType.name}>: rollback failed');
        throw VaultException('${entityType.name}: vault/history inconsistent');
      }
      rethrow;
    }
    _cache = next;
    onMutated?.call();
  }

  Future<void> _persistMany(List<T> next, List<HistoryEntry> entries) async {
    final previous = _cache ?? <T>[];
    await _storage.write(await _encode(next));
    try {
      await _history.putAll(entries);
    } catch (_) {
      try {
        await _storage.write(await _encode(previous));
      } catch (_) {
        AppLogger.error('Vault <${entityType.name}>: rollback failed');
        throw VaultException('${entityType.name}: vault/history inconsistent');
      }
      rethrow;
    }
    _cache = next;
    onMutated?.call();
  }

  HistoryEntry _entry(T item, HistoryAction action, {T? previous}) =>
      HistoryEntry(
        id: const Uuid().v4(),
        entityType: entityType,
        entityId: item.id,
        action: action,
        title: titleOf(item),
        snapshot: Sensitive(snapshotOf(item)),
        previous: previous == null ? null : Sensitive(snapshotOf(previous)),
        createdAt: DateTime.now().toUtc(),
      );
}
