import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

part 'history_entry.freezed.dart';

enum HistoryAction { created, updated, deleted, restored }

/// Append-only запись журнала.
/// [title] — отображаемая метка без секретов (формируется при append),
/// чтобы лента истории не раскрывала snapshot.
/// [entityType] дублирует тип union — фильтрация без раскрытия Sensitive.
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
  }) = _HistoryEntry;

  @override
  String toString() =>
      'HistoryEntry(id: $id, entityType: $entityType, '
      'entityId: $entityId, action: $action)';
}
