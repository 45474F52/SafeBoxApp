import 'dart:convert';
import 'dart:io';

import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/mappers/sync_state_dto.dart';
import 'package:safebox/data/storage/plain_json_storage.dart';
import 'package:safebox/domain/entities/sync_tombstone.dart';
import 'package:safebox/domain/repositories/sync_state_repository.dart';
import 'package:safebox/domain/sync/sync_keys.dart';
import 'package:safebox/domain/sync/vector_clock.dart';

/// sync_state.json: durable revision + журнал доставки + tombstones.
/// Секретов нет (id, счётчики, fingerprint) → plain JSON, вне vault.
final class SyncStateRepositoryImpl implements SyncStateRepository {
  SyncStateRepositoryImpl({required PlainJsonStorage storage})
    : _storage = storage;

  static const _formatVersion = 1;

  final PlainJsonStorage _storage;
  _State? _cache;
  Future<void> _queue = Future<void>.value();

  @override
  Future<int> currentRevision() async => (await _loaded()).revision;

  @override
  Future<int> revisionOf(String key) async =>
      (await _loaded()).revisions[key] ?? 0;

  @override
  Future<int> markChanged(List<String> keys) => _serialized(() async {
    if (keys.isEmpty) return (await _loaded()).revision;
    final state = await _loaded();
    var next = state.revision;
    for (final key in keys.toSet()) {
      next++;
      state.revisions[key] = next;
    }
    state.revision = next;
    await _persist(state);
    return next;
  });

  @override
  Future<int> ackCursor(String fingerprint) async =>
      (await _loaded()).ackCursors[fingerprint] ?? 0;

  @override
  Future<void> setAckCursor(String fingerprint, int revision) =>
      _serialized(() async {
        if (revision < 0) return;
        final state = await _loaded();
        state.ackCursors[fingerprint] = revision;
        await _persist(state);
      });

  @override
  Future<List<SyncTombstone>> tombstones() async =>
      List.unmodifiable((await _loaded()).tombstones.values);

  @override
  Future<void> putTombstones(List<SyncTombstone> items) =>
      _serialized(() async {
        if (items.isEmpty) return;
        final state = await _loaded();
        for (final item in items) {
          final key = SyncKeys.of(item.kind, item.entityType, item.entityId);
          final existing = state.tombstones[key];
          if (existing != null &&
              VectorClock.compare(existing.vectorClock, item.vectorClock) !=
                  VectorClockOrder.before) {
            continue;
          }
          state.tombstones[key] = item;
        }
        await _persist(state);
      });

  @override
  Future<void> pruneTombstones(Duration retention) => _serialized(() async {
    final state = await _loaded();
    final border = DateTime.now().toUtc().subtract(retention);
    final dead = <String>[];
    state.tombstones.forEach((key, value) {
      if (value.deletedAt.isBefore(border)) dead.add(key);
    });
    if (dead.isEmpty) return;
    for (final key in dead) {
      state.tombstones.remove(key);
      state.revisions.remove(key);
    }
    await _persist(state);
  });

  @override
  Future<SyncTombstone?> tombstoneFor(String key) async =>
      (await _loaded()).tombstones[key];

  @override
  Future<void> removeTombstones(List<String> keys) => _serialized(() async {
    if (keys.isEmpty) return;
    final state = await _loaded();
    var changed = false;
    for (final key in keys) {
      changed |= state.tombstones.remove(key) != null;
    }
    if (changed) await _persist(state);
  });

  @override
  Future<Map<String, int>> revisionsSnapshot() async =>
      Map.unmodifiable((await _loaded()).revisions);

  @override
  Future<void> refresh() => _serialized(() async {
    _cache = null;
    await _loaded();
  });

  @override
  Future<void> clear() => _serialized(() async {
    _cache = _State();
    await _persist(_cache!);
  });

  Future<_State> _loaded() async {
    final cached = _cache;
    if (cached != null) return cached;
    final String? raw;
    try {
      raw = await _storage.read();
    } on FileSystemException catch (e) {
      AppLogger.error('Sync state read failed (${e.osError?.errorCode})');
      throw const SyncStorageException();
    }
    if (raw == null || raw.isEmpty) return _cache = _State();

    try {
      final dto = SyncStateDto.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      final state = _State()
        ..revision = dto.localRevision ?? 0
        ..revisions.addAll(dto.revisions ?? const {})
        ..ackCursors.addAll(dto.ackCursors ?? const {});
      for (final tomb in dto.tombstones ?? const <SyncTombstoneDto>[]) {
        final entity = SyncTombstoneMapper.toEntity(tomb);
        state.tombstones[SyncKeys.of(
              entity.kind,
              entity.entityType,
              entity.entityId,
            )] =
            entity;
      }
      // Ревизия не может откатиться ниже журнала.
      for (final value in state.revisions.values) {
        if (value > state.revision) state.revision = value;
      }
      return _cache = state;
    } catch (e) {
      // Битый журнал не роняет приложение: полный обмен вместо дельты.
      AppLogger.warning('Sync state unreadable (${e.runtimeType})');
      return _cache = _State();
    }
  }

  Future<void> _persist(_State state) async {
    final payload = jsonEncode(
      SyncStateDto(
        version: _formatVersion,
        localRevision: state.revision,
        revisions: state.revisions,
        ackCursors: state.ackCursors,
        tombstones: state.tombstones.values
            .map(SyncTombstoneMapper.fromEntity)
            .toList(),
      ).toJson(),
    );
    try {
      await _storage.write(payload);
    } on FileSystemException catch (e) {
      AppLogger.error('Sync state write failed (${e.osError?.errorCode})');
      throw const SyncStorageException();
    }
  }

  Future<T> _serialized<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then<void>((_) {}, onError: (_, _) {});
    return result;
  }
}

/// Внутреннее мутабельное состояние data-слоя (не entity).
final class _State {
  int revision = 0;
  final Map<String, int> revisions = {};
  final Map<String, int> ackCursors = {};
  final Map<String, SyncTombstone> tombstones = {};
}
