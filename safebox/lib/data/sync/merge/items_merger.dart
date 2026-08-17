import 'package:safebox/domain/vault/history/change_type.dart';
import 'package:safebox/domain/vault/contracts/storable_item.dart';
import 'package:safebox/data/vault/version_history_service.dart';

/// LWW (Last Write Wins)
abstract final class ItemsMerger {
  static Future<void> sync<T extends StorableItem<T>>(
    List<T> first,
    List<T> second,
    VersionHistoryService<T> history,
  ) async {
    if (second.isEmpty) return;

    if (first.isEmpty) {
      first.addAll(second);
      return;
    }

    final merged = await merge(first, second, history);

    first
      ..clear()
      ..addAll(merged);
  }

  static Future<List<T>> merge<T extends StorableItem<T>>(
    List<T> first,
    List<T> second,
    VersionHistoryService<T> history,
  ) async {
    final map = <String, T>{
      for (final item in first) item.identifier: item,
    };

    for (final remote in second) {
      final existing = map[remote.identifier];

      if (existing == null) {
        final sameContent = _findBySameContent(map.values, remote);

        if (sameContent == null) {
          map[remote.identifier] = remote;
        } else if (_remoteWins(remote, sameContent)) {
          await history.saveVersion(sameContent, type: ChangeType.sync);

          map
            ..remove(sameContent.identifier)
            ..[remote.identifier] = remote;
        }
      } else if (_remoteWins(remote, existing)) {
        // правки и tombstone-удаления с совпадающим id
        // теперь применяются, если remote новее.
        await history.saveVersion(existing, type: ChangeType.sync);
        map[remote.identifier] = remote;
      }
    }

    return map.values.toList();
  }

  static bool _remoteWins<T extends StorableItem<T>>(T remote, T local) {
    return remote.lastUpdate.isAfter(local.lastUpdate);
  }

  static T? _findBySameContent<T extends StorableItem<T>>(
    Iterable<T> items,
    T remote,
  ) {
    for (final local in items) {
      if (local.isSameContent(remote)) {
        return local;
      }
    }

    return null;
  }
}