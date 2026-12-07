import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/data/mappers/dto_utils.dart';
import 'package:safebox/data/mappers/history_entry_dto.dart';
import 'package:safebox/data/mappers/sync_change_dto.dart';
import 'package:safebox/data/sync/engine/sync_item_adapter.dart';
import 'package:safebox/domain/entities/sync_change.dart';
import 'package:safebox/domain/entities/sync_conflict.dart';
import 'package:safebox/domain/entities/sync_report.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/sync/vector_clock.dart';

final class SyncPayloadMapper {
  const SyncPayloadMapper(this._adapters);

  final Map<VaultEntityType, SyncItemAdapter> _adapters;

  SyncChangeDto toDto(SyncChange change) {
    final item = change.item;
    final history = change.history;
    return SyncChangeDto(
      kind: change.kind.name,
      entityType: change.entityType.name,
      entityId: change.entityId,
      vectorClock: change.vectorClock,
      updatedAt: DtoUtils.encodeDate(change.updatedAt),
      isDeleted: change.isDeleted,
      item: item == null ? null : _adapter(change.entityType).encode(item),
      history: history == null
          ? null
          : HistoryEntryMapper.fromEntity(history).toJson(),
    );
  }

  SyncChange fromDto(SyncChangeDto dto) {
    try {
      final kind = DtoUtils.enumOr(
        SyncChangeKind.values,
        dto.kind,
        SyncChangeKind.item,
      );
      final type = _type(dto.entityType);
      final clock = VectorClock.sanitize(dto.vectorClock);
      final updatedAt = DtoUtils.requiredDate(dto.updatedAt);
      if (dto.entityId.isEmpty || dto.entityId.length > 128) {
        throw const SyncProtocolException();
      }

      return SyncChange(
        kind: kind,
        entityType: type,
        entityId: dto.entityId,
        vectorClock: clock,
        updatedAt: updatedAt,
        isDeleted: dto.isDeleted ?? false,
        item: kind == SyncChangeKind.item && dto.item != null
            ? _adapter(type).decode(dto.item!)
            : null,
        history: kind == SyncChangeKind.history && dto.history != null
            ? HistoryEntryMapper.toEntity(
                HistoryEntryDto.fromJson(dto.history!),
              )
            : null,
      );
    } on SyncException {
      rethrow;
    } catch (_) {
      throw const SyncProtocolException();
    }
  }

  SyncApplyReportDto reportToDto(SyncReport report) => SyncApplyReportDto(
    imported: report.imported,
    updated: report.updated,
    deleted: report.deleted,
    skippedSelf: report.skippedSelf,
    skippedDuplicate: report.skippedDuplicate,
    pulled: report.pulled,
    pushed: report.pushed,
    conflicts: report.conflicts.map(conflictToDto).toList(),
  );

  SyncReport reportFromDto(SyncApplyReportDto dto) => SyncReport(
    imported: dto.imported ?? 0,
    updated: dto.updated ?? 0,
    deleted: dto.deleted ?? 0,
    skippedSelf: dto.skippedSelf ?? 0,
    skippedDuplicate: dto.skippedDuplicate ?? 0,
    pulled: dto.pulled ?? 0,
    pushed: dto.pushed ?? 0,
    conflicts: (dto.conflicts ?? const []).map(conflictFromDto).toList(),
  );

  SyncConflictDto conflictToDto(SyncConflict c) => SyncConflictDto(
    entityId: c.entityId,
    entityType: c.entityType.name,
    title: c.title,
    winnerNodeId: c.winnerNodeId,
    loserNodeId: c.loserNodeId,
    resolvedAt: DtoUtils.encodeDate(c.resolvedAt),
  );

  SyncConflict conflictFromDto(SyncConflictDto dto) => SyncConflict(
    entityId: dto.entityId,
    entityType: _type(dto.entityType),
    title: dto.title,
    winnerNodeId: dto.winnerNodeId,
    loserNodeId: dto.loserNodeId,
    resolvedAt: DtoUtils.requiredDate(dto.resolvedAt),
  );

  SyncItemAdapter _adapter(VaultEntityType type) {
    final adapter = _adapters[type];
    if (adapter == null) throw const SyncProtocolException();
    return adapter;
  }

  VaultEntityType _type(String name) {
    for (final type in VaultEntityType.values) {
      if (type.name == name) return type;
    }
    throw const SyncProtocolException();
  }
}
