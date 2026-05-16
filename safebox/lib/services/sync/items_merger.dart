import 'package:safebox/models/history/change_type.dart';
import 'package:safebox/services/storage/storable_item.dart';
import 'package:safebox/services/version_history_service.dart';

/// LWW (Last Write Wins)
class ItemsMerger {
  static Future<void> sync<T extends StorableItem<T>>(
    List<T> first,
    List<T> second,
    VersionHistoryService history,
  ) async {
    if (second.isNotEmpty) {
      if (first.isEmpty) {
        first.addAll(second);
      } else {
        final merged = await merge(first, second, history);
        first.clear();
        first.addAll(merged);
      }
    }
  }

  static Future<List<T>> merge<T extends StorableItem<T>>(
    List<T> first,
    List<T> second,
    VersionHistoryService history,
  ) async {
    final Map<String, T> map = {};

    for (final item in first) {
      map[item.identifier] = item;
    }

    for (final item in second) {
      var existing = map[item.identifier];

      if (existing == null) {
        existing = map.values.cast<T?>().firstWhere(
          (local) => local!.isSameContent(item),
          orElse: () => null,
        );

        if (existing == null) {
          map[item.identifier] = item;
        } else {
          if (item.lastUpdate.isAfter(existing.lastUpdate)) {
            await history.saveVersion(existing, type: ChangeType.sync);
            map.remove(existing.identifier);
            map[item.identifier] = item;
          }
        }
      }
    }

    return map.values.toList();
  }
}
