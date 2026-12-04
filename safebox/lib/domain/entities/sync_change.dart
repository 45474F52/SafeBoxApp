import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';

part 'sync_change.freezed.dart';

enum SyncChangeKind { item, history, tombstone }

/// Одна версия сущности в обмене. JSON — только в data/mappers.
@freezed
abstract class SyncChange with _$SyncChange {
  const factory SyncChange({
    required SyncChangeKind kind,
    required VaultEntityType entityType,
    required String entityId,
    required Map<String, int> vectorClock,
    required DateTime updatedAt,
    @Default(false) bool isDeleted,
    VaultItem? item,
    HistoryEntry? history,
  }) = _SyncChange;
}
