import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/sync_tombstone.dart';

/// Журнал доставки sync: durable revision, per-key ревизии, tombstones,
/// курсоры «сколько моего лога получил пир». Секретов нет → plain JSON.
abstract interface class SyncStateRepository {
  Future<int> currentRevision();

  /// Присвоить ключам новые ревизии (одна запись на диска). Возвращает последнюю.
  Future<int> markChanged(List<String> keys);

  Future<int> revisionOf(String key);

  Future<int> ackCursor(String fingerprint);

  Future<void> setAckCursor(String fingerprint, int revision);

  Future<List<SyncTombstone>> tombstones();

  Future<Map<String, int>> revisionsSnapshot();

  Future<void> putTombstones(List<SyncTombstone> items);

  Future<void> pruneTombstones(Duration retention);

  Future<SyncTombstone?> tombstoneFor(String key);

  Future<void> removeTombstones(List<String> keys);

  Future<void> refresh();

  Future<void> clear();
}

final syncStateRepositoryProvider = Provider<SyncStateRepository>(
  (ref) => throw UnimplementedError(
    'SyncStateRepository: нужен override в app/providers',
  ),
);
