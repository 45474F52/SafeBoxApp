import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/data/mappers/dto_utils.dart';
import 'package:safebox/domain/entities/sync_change.dart';
import 'package:safebox/domain/entities/sync_tombstone.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/sync/vector_clock.dart';

part 'sync_state_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class SyncTombstoneDto {
  const SyncTombstoneDto({
    required this.entityId,
    required this.entityType,
    required this.vectorClock,
    required this.deletedAt,
    this.kind,
  });

  factory SyncTombstoneDto.fromJson(Map<String, dynamic> json) =>
      _$SyncTombstoneDtoFromJson(json);

  final String entityId;
  final String entityType;
  final Map<String, int> vectorClock;
  final String deletedAt;
  final String? kind;

  Map<String, dynamic> toJson() => _$SyncTombstoneDtoToJson(this);
}

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class SyncStateDto {
  const SyncStateDto({
    required this.version,
    this.localRevision,
    this.revisions,
    this.ackCursors,
    this.tombstones,
  });

  factory SyncStateDto.fromJson(Map<String, dynamic> json) =>
      _$SyncStateDtoFromJson(json);

  final int version;
  final int? localRevision;
  final Map<String, int>? revisions;
  final Map<String, int>? ackCursors;
  final List<SyncTombstoneDto>? tombstones;

  Map<String, dynamic> toJson() => _$SyncStateDtoToJson(this);
}

abstract final class SyncTombstoneMapper {
  static SyncTombstone toEntity(SyncTombstoneDto dto) => SyncTombstone(
    entityId: dto.entityId,
    entityType: DtoUtils.enumOr(
      VaultEntityType.values,
      dto.entityType,
      VaultEntityType.password,
    ),
    vectorClock: VectorClock.sanitize(dto.vectorClock),
    deletedAt: DtoUtils.requiredDate(dto.deletedAt),
    kind: DtoUtils.enumOr(SyncChangeKind.values, dto.kind, SyncChangeKind.item),
  );

  static SyncTombstoneDto fromEntity(SyncTombstone item) => SyncTombstoneDto(
    entityId: item.entityId,
    entityType: item.entityType.name,
    vectorClock: item.vectorClock,
    deletedAt: DtoUtils.encodeDate(item.deletedAt),
    kind: item.kind.name,
  );
}
