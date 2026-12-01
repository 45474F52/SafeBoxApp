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

/// Общий CRUD + кэш на сессию + history для vault-сущностей.
/// Запись — весь массив; entity+history — компенсационный откат.
abstract base class VaultItemRepositoryBase<T extends VaultItem>
    with SerializedRepository
    implements VaultItemRepository<T>, VaultParticipant {
  VaultItemRepositoryBase({
    required EncryptedFileStorage storage,
    required HistoryRepository history,
  }) : _storage = storage,
       _history = history;

  final EncryptedFileStorage _storage;
  final HistoryRepository _history;

  List<T>? _cache;

  // --- Хуки конкретной сущности ---
  VaultEntityType get entityType;
  T fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson(T item);
  HistorySnapshot snapshotOf(T item);

  /// Метка для ленты истории, БЕЗ секретов; '' → UI покажет имя типа.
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
    await _persist([...items, item], _entry(item, HistoryAction.created));
  });

  @override
  Future<void> addAll(List<T> items) => saveAll(items);

  @override
  Future<void> update(T item) => serialized(() async {
    final items = await _loaded();
    final index = items.indexWhere((i) => i.id == item.id);
    if (index == -1) {
      throw VaultException('${entityType.name}: item not found');
    }
    final updated = stampUpdated(item, DateTime.now().toUtc());
    await _persist(
      [...items]..[index] = updated,
      _entry(updated, HistoryAction.updated),
    );
  });

  @override
  Future<void> saveAll(List<T> items) => serialized(() async {
    final merged = [...await _loaded()];
    for (final item in items) {
      final index = merged.indexWhere((i) => i.id == item.id);
      if (index == -1) {
        merged.add(item);
      } else {
        merged[index] = item;
      }
    }
    // Bulk upsert: одна запись, без per-item history (контракт).
    await _persist(merged, null);
  });

  @override
  Future<void> delete(String id) => serialized(() async {
    final items = await _loaded();
    final index = items.indexWhere((i) => i.id == id && !i.isDeleted);
    if (index == -1) return; // идемпотентно
    final deleted = stampDeleted(items[index], DateTime.now().toUtc());
    await _persist(
      [...items]..[index] = deleted,
      _entry(deleted, HistoryAction.deleted),
    );
  });

  @override
  Future<void> deleteMany(List<String> ids) => serialized(() async {
    final wanted = ids.toSet();
    if (wanted.isEmpty) return;
    final next = [...await _loaded()];
    final now = DateTime.now().toUtc();
    var changed = false;
    for (var i = 0; i < next.length; i++) {
      final item = next[i];
      if (item.isDeleted || !wanted.contains(item.id)) continue;
      next[i] = stampDeleted(item, now);
      changed = true;
    }
    if (!changed) return;
    // TODO(history): одна общая запись на пачку (HistorySnapshot.batch).
    await _persist(next, null);
  });

  @override
  Future<void> restore(String id) => serialized(() async {
    final items = await _loaded();
    final index = items.indexWhere((i) => i.id == id && i.isDeleted);
    if (index == -1) return;
    final restored = stampRestored(items[index], DateTime.now().toUtc());
    await _persist(
      [...items]..[index] = restored,
      _entry(restored, HistoryAction.restored),
    );
  });

  @override
  Future<void> restoreMany(List<T> items) => serialized(() async {
    if (items.isEmpty) return;
    final next = [...await _loaded()];
    final now = DateTime.now().toUtc();
    var changed = false;
    for (final item in items) {
      final index = next.indexWhere((i) => i.id == item.id);
      if (index == -1) {
        next.add(stampRestored(item, now));
        changed = true;
      } else if (next[index].isDeleted) {
        next[index] = stampRestored(next[index], now);
        changed = true;
      }
    }
    if (!changed) return;
    // TODO(history): одна общая запись на пачку.
    await _persist(next, null);
  });

  @override
  Future<void> purge(String id) => serialized(() async {
    final items = await _loaded();
    final next = items.where((i) => i.id != id).toList();
    if (next.length == items.length) return;
    await _persist(next, null, purgeHistoryOf: id);
  });

  // --- internals ---

  Future<List<T>> _loaded() async => _cache ??= await _load();

  Future<List<T>> _load() async {
    final raw = await _storage.read();
    if (raw == null) return [];
    return VaultJson.decodeList(raw, entityType.name, fromJson);
  }

  Future<void> _persist(
    List<T> next,
    HistoryEntry? entry, {
    String? purgeHistoryOf,
  }) async {
    final previous = _cache ?? <T>[];
    await _storage.write(
      VaultJson.encode(next.map(toJson).toList(), entityType.name),
    );
    try {
      if (entry != null) await _history.append(entry);
      if (purgeHistoryOf != null) {
        await _history.deleteByEntity(purgeHistoryOf);
      }
    } catch (_) {
      // Компенсация: entity-файл обратно к предыдущему состоянию.
      try {
        await _storage.write(
          VaultJson.encode(previous.map(toJson).toList(), entityType.name),
        );
      } catch (_) {
        AppLogger.error('Vault <${entityType.name}>: rollback failed');
        throw VaultException('${entityType.name}: vault/history inconsistent');
      }
      rethrow;
    }
    _cache = next;
  }

  HistoryEntry _entry(T item, HistoryAction action) => HistoryEntry(
    id: const Uuid().v4(),
    entityType: entityType,
    entityId: item.id,
    action: action,
    title: titleOf(item),
    snapshot: Sensitive(snapshotOf(item)),
    createdAt: DateTime.now().toUtc(),
  );
}
