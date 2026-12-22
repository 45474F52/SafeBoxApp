import 'package:safebox/core/logging/perf_probe.dart';
import 'package:safebox/data/mappers/history_entry_dto.dart';
import 'package:safebox/data/mappers/vault_json.dart';
import 'package:safebox/data/repositories/serialized_repository.dart';
import 'package:safebox/data/repositories/vault_participant.dart';
import 'package:safebox/data/storage/encrypted_file_storage.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/repositories/history_repository.dart';

final class HistoryRepositoryImpl
    with SerializedRepository
    implements HistoryRepository, VaultParticipant {
  HistoryRepositoryImpl({required EncryptedFileStorage storage})
    : _storage = storage;

  final EncryptedFileStorage _storage;

  List<HistoryEntry>? _cache;

  /// Кэш per-entry JSON по entityId (одна запись на сущность).
  final Map<String, _JsonCacheEntry> _jsonCache = {};

  @override
  EncryptedFileStorage get storage => _storage;

  @override
  void clearCache() {
    _cache = null;
    _jsonCache.clear();
    _storage.clearCache();
  }

  @override
  Future<void> warmUp() => serialized(() async {
    _cache = await _load();
  });

  @override
  Future<void> put(HistoryEntry entry) => serialized(() async {
    final items = await _loaded();
    await _write([entry, ...items.where((e) => e.entityId != entry.entityId)]);
  });

  @override
  Future<void> putAll(List<HistoryEntry> entries) => serialized(() async {
    if (entries.isEmpty) return;
    final byEntity = <String, HistoryEntry>{};
    for (final entry in entries) {
      byEntity[entry.entityId] = entry;
    }
    final items = await _loaded();
    await _write([
      ...byEntity.values,
      ...items.where((e) => !byEntity.containsKey(e.entityId)),
    ]);
  });

  @override
  Future<void> forget(List<String> entityIds) => serialized(() async {
    if (entityIds.isEmpty) return;
    final ids = entityIds.toSet();
    final items = await _loaded();
    final next = items.where((e) => !ids.contains(e.entityId)).toList();
    if (next.length != items.length) await _write(next);
  });

  @override
  Future<List<HistoryEntry>> listByEntity(String entityId) async {
    final items =
        (await _loaded()).where((e) => e.entityId == entityId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(items);
  }

  @override
  Future<List<HistoryEntry>> getRecent({int limit = 100}) async {
    final items = [...await _loaded()]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(items.take(limit));
  }

  @override
  Future<void> purgeOlderThan(Duration age) => serialized(() async {
    final items = await _loaded();
    final border = DateTime.now().toUtc().subtract(age);
    final next = items.where((e) => !e.createdAt.isBefore(border)).toList();
    if (next.length != items.length) await _write(next);
  });

  @override
  Future<void> deleteByEntity(String entityId) => forget([entityId]);

  @override
  Future<String> exportRawJson() async {
    final frames = _framesFor(await _loaded());
    return VaultJson.joinArray(
      frames.map((f) => f.json).toList(growable: false),
    );
  }

  @override
  Future<void> importRawJson(String json) => serialized(() async {
    final items = await VaultJson.decodeListAsync(
      json,
      'history',
      (map) => HistoryEntryMapper.toEntity(HistoryEntryDto.fromJson(map)),
    );
    await _write(items);
  });

  @override
  Future<void> clear() => serialized(() async {
    await _write([]);
  });

  Future<List<HistoryEntry>> _loaded() async => _cache ??= await _load();

  Future<List<HistoryEntry>> _load() async {
    final raws = await _storage.readEntries();
    if (raws == null || raws.isEmpty) {
      _jsonCache.clear();
      return [];
    }
    final maps = await VaultJson.decodeMapsBatchAsync(raws, 'history');
    final items = <HistoryEntry>[];
    final cache = <String, _JsonCacheEntry>{};
    for (var i = 0; i < maps.length; i++) {
      final entry = HistoryEntryMapper.toEntity(
        HistoryEntryDto.fromJson(maps[i]),
      );
      items.add(entry);
      cache[entry.entityId] = _JsonCacheEntry(entry: entry, json: raws[i]);
    }
    _jsonCache
      ..clear()
      ..addAll(cache);
    return items;
  }

  List<VaultEntryFrame> _framesFor(List<HistoryEntry> items) {
    final probe = PerfProbe.start('json.encode <history>');
    var encoded = 0;
    final frames = <VaultEntryFrame>[];
    for (final entry in items) {
      final cached = _jsonCache[entry.entityId];
      if (cached != null && cached.entry == entry) {
        frames.add((id: entry.entityId, json: cached.json));
        continue;
      }
      frames.add((
        id: entry.entityId,
        json: VaultJson.encode(
          HistoryEntryMapper.fromEntity(entry).toJson(),
          'history',
        ),
      ));
      encoded++;
    }
    probe?.stop({'items': items.length, 'encoded': encoded});
    return frames;
  }

  Future<void> _write(List<HistoryEntry> next) async {
    final frames = _framesFor(next);
    await _storage.writeEntries(frames);
    final cache = <String, _JsonCacheEntry>{};
    for (var i = 0; i < next.length; i++) {
      cache[next[i].entityId] = _JsonCacheEntry(
        entry: next[i],
        json: frames[i].json,
      );
    }
    _jsonCache
      ..clear()
      ..addAll(cache);
    _cache = next;
  }
}

final class _JsonCacheEntry {
  const _JsonCacheEntry({required this.entry, required this.json});

  final HistoryEntry entry;
  final String json;
}
