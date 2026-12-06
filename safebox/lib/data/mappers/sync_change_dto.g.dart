// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_change_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncChangeDto _$SyncChangeDtoFromJson(Map<String, dynamic> json) =>
    SyncChangeDto(
      kind: json['kind'] as String,
      entityType: json['entityType'] as String,
      entityId: json['entityId'] as String,
      vectorClock: Map<String, int>.from(json['vectorClock'] as Map),
      updatedAt: json['updatedAt'] as String,
      isDeleted: json['isDeleted'] as bool?,
      item: json['item'] as Map<String, dynamic>?,
      history: json['history'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$SyncChangeDtoToJson(SyncChangeDto instance) =>
    <String, dynamic>{
      'kind': instance.kind,
      'entityType': instance.entityType,
      'entityId': instance.entityId,
      'vectorClock': instance.vectorClock,
      'updatedAt': instance.updatedAt,
      'isDeleted': ?instance.isDeleted,
      'item': ?instance.item,
      'history': ?instance.history,
    };

SyncConflictDto _$SyncConflictDtoFromJson(Map<String, dynamic> json) =>
    SyncConflictDto(
      entityId: json['entityId'] as String,
      entityType: json['entityType'] as String,
      title: json['title'] as String,
      winnerNodeId: json['winnerNodeId'] as String,
      loserNodeId: json['loserNodeId'] as String,
      resolvedAt: json['resolvedAt'] as String,
    );

Map<String, dynamic> _$SyncConflictDtoToJson(SyncConflictDto instance) =>
    <String, dynamic>{
      'entityId': instance.entityId,
      'entityType': instance.entityType,
      'title': instance.title,
      'winnerNodeId': instance.winnerNodeId,
      'loserNodeId': instance.loserNodeId,
      'resolvedAt': instance.resolvedAt,
    };

SyncApplyReportDto _$SyncApplyReportDtoFromJson(Map<String, dynamic> json) =>
    SyncApplyReportDto(
      imported: (json['imported'] as num?)?.toInt(),
      updated: (json['updated'] as num?)?.toInt(),
      deleted: (json['deleted'] as num?)?.toInt(),
      skippedSelf: (json['skippedSelf'] as num?)?.toInt(),
      skippedDuplicate: (json['skippedDuplicate'] as num?)?.toInt(),
      pulled: (json['pulled'] as num?)?.toInt(),
      pushed: (json['pushed'] as num?)?.toInt(),
      conflicts: (json['conflicts'] as List<dynamic>?)
          ?.map((e) => SyncConflictDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SyncApplyReportDtoToJson(SyncApplyReportDto instance) =>
    <String, dynamic>{
      'imported': ?instance.imported,
      'updated': ?instance.updated,
      'deleted': ?instance.deleted,
      'skippedSelf': ?instance.skippedSelf,
      'skippedDuplicate': ?instance.skippedDuplicate,
      'pulled': ?instance.pulled,
      'pushed': ?instance.pushed,
      'conflicts': ?instance.conflicts?.map((e) => e.toJson()).toList(),
    };

SyncBatchRequestDto _$SyncBatchRequestDtoFromJson(Map<String, dynamic> json) =>
    SyncBatchRequestDto(
      revision: (json['revision'] as num).toInt(),
      peerCursor: (json['peerCursor'] as num).toInt(),
      batchIndex: (json['batchIndex'] as num).toInt(),
      hasMore: json['hasMore'] as bool,
      supportsDelta: json['supportsDelta'] as bool,
      mode: json['mode'] as String,
      phase: json['phase'] as String,
      changes: (json['changes'] as List<dynamic>)
          .map((e) => SyncChangeDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SyncBatchRequestDtoToJson(
  SyncBatchRequestDto instance,
) => <String, dynamic>{
  'revision': instance.revision,
  'peerCursor': instance.peerCursor,
  'batchIndex': instance.batchIndex,
  'hasMore': instance.hasMore,
  'supportsDelta': instance.supportsDelta,
  'mode': instance.mode,
  'phase': instance.phase,
  'changes': instance.changes.map((e) => e.toJson()).toList(),
};

SyncBatchResponseDto _$SyncBatchResponseDtoFromJson(
  Map<String, dynamic> json,
) => SyncBatchResponseDto(
  status: json['status'] as String,
  revision: (json['revision'] as num).toInt(),
  batchIndex: (json['batchIndex'] as num).toInt(),
  hasMore: json['hasMore'] as bool,
  supportsDelta: json['supportsDelta'] as bool,
  changes: (json['changes'] as List<dynamic>)
      .map((e) => SyncChangeDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  report: SyncApplyReportDto.fromJson(json['report'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SyncBatchResponseDtoToJson(
  SyncBatchResponseDto instance,
) => <String, dynamic>{
  'status': instance.status,
  'revision': instance.revision,
  'batchIndex': instance.batchIndex,
  'hasMore': instance.hasMore,
  'supportsDelta': instance.supportsDelta,
  'changes': instance.changes.map((e) => e.toJson()).toList(),
  'report': instance.report.toJson(),
};

SyncAckRequestDto _$SyncAckRequestDtoFromJson(Map<String, dynamic> json) =>
    SyncAckRequestDto(
      phase: json['phase'] as String,
      batchIndex: (json['batchIndex'] as num).toInt(),
      commit: json['commit'] as bool,
      pulled: json['pulled'] as bool,
      revision: (json['revision'] as num).toInt(),
      peerRevision: (json['peerRevision'] as num).toInt(),
    );

Map<String, dynamic> _$SyncAckRequestDtoToJson(SyncAckRequestDto instance) =>
    <String, dynamic>{
      'phase': instance.phase,
      'batchIndex': instance.batchIndex,
      'commit': instance.commit,
      'pulled': instance.pulled,
      'revision': instance.revision,
      'peerRevision': instance.peerRevision,
    };

SyncAckResponseDto _$SyncAckResponseDtoFromJson(Map<String, dynamic> json) =>
    SyncAckResponseDto(
      status: json['status'] as String,
      revision: (json['revision'] as num).toInt(),
      committed: json['committed'] as bool,
    );

Map<String, dynamic> _$SyncAckResponseDtoToJson(SyncAckResponseDto instance) =>
    <String, dynamic>{
      'status': instance.status,
      'revision': instance.revision,
      'committed': instance.committed,
    };
