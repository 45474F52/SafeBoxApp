import 'dart:convert';
import 'dart:io';

import 'package:safebox/models/history/change_type.dart';
import 'package:safebox/models/history/item_version.dart';
import 'package:safebox/services/helpers/path_helper.dart';
import 'package:safebox/services/helpers/system_file_extensions.dart';
import 'package:safebox/services/storage/storable_item.dart';

final class VersionHistoryService<T extends StorableItem<T>> {
  final String _versionsPath;
  final String _deviceId;

  VersionHistoryService(this._versionsPath, this._deviceId) {
    Directory(_versionsPath).createSync(recursive: true);
  }

  Future<Directory> get _versionsDir => Directory(_versionsPath).createIfNotExists(recursive: true);

  Future<void> saveVersion(
    T item, {
    ChangeType type = ChangeType.manual,
  }) async {
    final version = ItemVersion(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      itemId: item.id,
      snapshot: item.toJson(),
      timestamp: DateTime.now(),
      deviceId: _deviceId,
      changeType: type,
    );

    final file = File(
      PathHelper.combine(_versionsPath, '${item.id}_${version.id}.json'),
    );
    await file.writeAsString(jsonEncode(version.toJson()));
  }

  Future<void> removeVersion(ItemVersion version) async {
    final file = File(
      PathHelper.combine(_versionsPath, '${version.itemId}_${version.id}.json'),
    );
    await file.delete(recursive: true);
  }

  Future<void> clear() async {
    final dir = await _versionsDir;
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  Future<List<ItemVersion>> getVersions(String itemId) async {
    final dir = await _versionsDir;
    final files =
        dir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.contains(itemId))
            .toList()
          ..sort(
            (a, b) => b.statSync().modified.compareTo(a.statSync().modified),
          );
    final versions = <ItemVersion>[];
    for (final file in files) {
      try {
        final json = jsonDecode(await file.readAsString());
        versions.add(ItemVersion.fromJson(json));
      } catch (_) {}
    }
    return versions;
  }

  Future<List<ItemVersion>> getAllVersions() async {
    final dir = await _versionsDir;
    final files =
        dir
            .listSync()
            .whereType<File>()
            .toList()
          ..sort(
            (a, b) => b.statSync().modified.compareTo(a.statSync().modified),
          );
    final versions = <ItemVersion>[];
    for (final file in files) {
      try {
        final json = jsonDecode(await file.readAsString());
        versions.add(ItemVersion.fromJson(json));
      } catch (_) {}
    }
    return versions;
  }

  List<ItemVersion> getLatestSessionChanges(List<ItemVersion> versions) {
    if (versions.isEmpty) return [];
  
    final latestTime = versions
        .map((e) => e.timestamp)
        .reduce((a, b) => a.isAfter(b) ? a : b);

    return versions.where((item) =>  _isEqualTimeStamps(item.timestamp, latestTime)).toList();
  }

  bool _isEqualTimeStamps(DateTime a, DateTime b) {
    final yearIsEqual = a.year == b.year;
    final monthIsEqual = a.month == b.month;
    final dayIsEqual = a.day == b.day;
    final hourIsEqual = a.hour == b.hour;
    final minuteIsEqual = a.minute == b.minute;
    return yearIsEqual && monthIsEqual && dayIsEqual && hourIsEqual && minuteIsEqual;
  }

  Future<T?> rollback(
    String itemId,
    String versionId,
    T Function(Map<String, dynamic>) factory,
  ) async {
    final versionFile = File(
      PathHelper.combine(_versionsPath, '${itemId}_$versionId.json'),
    );
    if (!await versionFile.exists()) return null;

    final json = jsonDecode(await versionFile.readAsString());
    final version = ItemVersion.fromJson(json);

    final restored = factory(version.snapshot);
    return restored;
  }

  Future<void> trimVersions(String itemId, {int keep = 10}) async {
    final versions = await getVersions(itemId);
    if (versions.length <= keep) return;

    final toDelete = versions.skip(keep);
    for (final version in toDelete) {
      final file = File(
        PathHelper.combine(_versionsPath, '${itemId}_${version.id}.json'),
      );
      await file.delete();
    }
  }
}
