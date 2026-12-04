// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_state_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncTombstoneDto _$SyncTombstoneDtoFromJson(Map<String, dynamic> json) =>
    SyncTombstoneDto(
      entityId: json['entityId'] as String,
      entityType: json['entityType'] as String,
      vectorClock: Map<String, int>.from(json['vectorClock'] as Map),
      deletedAt: json['deletedAt'] as String,
      kind: json['kind'] as String?,
    );

Map<String, dynamic> _$SyncTombstoneDtoToJson(SyncTombstoneDto instance) =>
    <String, dynamic>{
      'entityId': instance.entityId,
      'entityType': instance.entityType,
      'vectorClock': instance.vectorClock,
      'deletedAt': instance.deletedAt,
      'kind': ?instance.kind,
    };

SyncStateDto _$SyncStateDtoFromJson(Map<String, dynamic> json) => SyncStateDto(
  version: (json['version'] as num).toInt(),
  localRevision: (json['localRevision'] as num?)?.toInt(),
  revisions: (json['revisions'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, (e as num).toInt()),
  ),
  ackCursors: (json['ackCursors'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, (e as num).toInt()),
  ),
  tombstones: (json['tombstones'] as List<dynamic>?)
      ?.map((e) => SyncTombstoneDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$SyncStateDtoToJson(SyncStateDto instance) =>
    <String, dynamic>{
      'version': instance.version,
      'localRevision': ?instance.localRevision,
      'revisions': ?instance.revisions,
      'ackCursors': ?instance.ackCursors,
      'tombstones': ?instance.tombstones?.map((e) => e.toJson()).toList(),
    };
