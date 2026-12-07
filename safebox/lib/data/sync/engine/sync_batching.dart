import 'dart:convert';

import 'package:safebox/data/sync/transport/sync_protocol.dart';
import 'package:safebox/domain/entities/sync_change.dart';

/// Детерминированная разбивка: ≤100 записей и ≤512 КБ на батч.
abstract final class SyncBatching {
  static List<List<SyncChange>> split(
    List<SyncChange> changes,
    Map<String, dynamic> Function(SyncChange) encode,
  ) {
    if (changes.isEmpty) return const [];
    final batches = <List<SyncChange>>[];
    var current = <SyncChange>[];
    var bytes = 0;

    for (final change in changes) {
      final size = jsonEncode(encode(change)).length + 1;
      final overflow =
          current.length >= SyncProtocol.maxBatchItems ||
          (current.isNotEmpty && bytes + size > SyncProtocol.maxBatchBytes);
      if (overflow) {
        batches.add(current);
        current = <SyncChange>[];
        bytes = 0;
      }
      current.add(change);
      bytes += size;
    }
    if (current.isNotEmpty) batches.add(current);
    return batches;
  }

  static void sortChanges(List<SyncChange> changes) {
    changes.sort((a, b) {
      final byType = a.entityType.name.compareTo(b.entityType.name);
      if (byType != 0) return byType;
      final byKind = a.kind.name.compareTo(b.kind.name);
      if (byKind != 0) return byKind;
      return a.entityId.compareTo(b.entityId);
    });
  }

  /// Стабильный порядок: батчи одинаковы на обеих сторонах.
  // static void sortChanges(List<SyncChange> changes) {
  //   changes.sort((a, b) {
  //     final byType = a.entityType.name.compareTo(b.entityType.name);
  //     if (byType != 0) return byType;
  //     final byKind = _kindOrder(a.kind).compareTo(_kindOrder(b.kind));
  //     if (byKind != 0) return byKind;
  //     return a.entityId.compareTo(b.entityId);
  //   });
  // }

  // static int _kindOrder(SyncChangeKind kind) => switch (kind) {
  //   SyncChangeKind.tombstone => 0,
  //   SyncChangeKind.history => 1,
  //   SyncChangeKind.item => 2,
  // };
}
