import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

part 'history_entry.freezed.dart';

enum HistoryAction {
  updated,
  deleted,
  conflict,
  addedBySync,
  updatedBySync,
  deletedBySync,
}

@Freezed(toStringOverride: false)
abstract class HistoryEntry with _$HistoryEntry {
  const HistoryEntry._();

  const factory HistoryEntry({
    required String id,
    required VaultEntityType entityType,
    required String entityId,
    required HistoryAction action,
    required String title,
    required Sensitive<HistorySnapshot> snapshot,
    required DateTime createdAt,
    Sensitive<HistorySnapshot>? previous,
    @Default(<String, int>{}) Map<String, int> vectorClock,
    String? conflictWinnerNodeId,
  }) = _HistoryEntry;

  @override
  String toString() =>
      'HistoryEntry(id: $id, entityType: $entityType, '
      'entityId: $entityId, action: $action)';
}
