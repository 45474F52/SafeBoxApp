import 'package:json_annotation/json_annotation.dart';

part 'sync_change_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class SyncChangeDto {
  const SyncChangeDto({
    required this.kind,
    required this.entityType,
    required this.entityId,
    required this.vectorClock,
    required this.updatedAt,
    this.isDeleted,
    this.item,
    this.history,
  });

  factory SyncChangeDto.fromJson(Map<String, dynamic> json) =>
      _$SyncChangeDtoFromJson(json);

  final String kind;
  final String entityType;
  final String entityId;
  final Map<String, int> vectorClock;
  final String updatedAt;
  final bool? isDeleted;
  final Map<String, dynamic>? item;
  final Map<String, dynamic>? history;

  Map<String, dynamic> toJson() => _$SyncChangeDtoToJson(this);
}

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class SyncConflictDto {
  const SyncConflictDto({
    required this.entityId,
    required this.entityType,
    required this.title,
    required this.winnerNodeId,
    required this.loserNodeId,
    required this.resolvedAt,
  });

  factory SyncConflictDto.fromJson(Map<String, dynamic> json) =>
      _$SyncConflictDtoFromJson(json);

  final String entityId;
  final String entityType;
  final String title;
  final String winnerNodeId;
  final String loserNodeId;
  final String resolvedAt;

  Map<String, dynamic> toJson() => _$SyncConflictDtoToJson(this);
}

/// Отчёт об обработке батча (push-фаза) или суммарный за сессию (report в ответе
/// на push).
@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class SyncApplyReportDto {
  const SyncApplyReportDto({
    this.imported,
    this.updated,
    this.deleted,
    this.skippedSelf,
    this.skippedDuplicate,
    this.pulled,
    this.pushed,
    this.conflicts,
  });

  factory SyncApplyReportDto.fromJson(Map<String, dynamic> json) =>
      _$SyncApplyReportDtoFromJson(json);

  final int? imported;
  final int? updated;
  final int? deleted;
  final int? skippedSelf;
  final int? skippedDuplicate;
  final int? pulled;
  final int? pushed;
  final List<SyncConflictDto>? conflicts;

  Map<String, dynamic> toJson() => _$SyncApplyReportDtoToJson(this);
}

/// Тело POST /api/sync (внутри AES-GCM конверта).
@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class SyncBatchRequestDto {
  const SyncBatchRequestDto({
    required this.revision,
    required this.peerCursor,
    required this.batchIndex,
    required this.hasMore,
    required this.supportsDelta,
    required this.mode,
    required this.phase,
    required this.changes,
  });

  factory SyncBatchRequestDto.fromJson(Map<String, dynamic> json) =>
      _$SyncBatchRequestDtoFromJson(json);

  /// Durable revision отправителя на старте обмена (константа обмена).
  final int revision;

  /// Последний revision пира, применённый отправителем (pull-курсор).
  final int peerCursor;
  final int batchIndex;
  final bool hasMore;
  final bool supportsDelta;
  final String mode;
  final String phase;
  final List<SyncChangeDto> changes;

  Map<String, dynamic> toJson() => _$SyncBatchRequestDtoToJson(this);
}

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class SyncBatchResponseDto {
  const SyncBatchResponseDto({
    required this.status,
    required this.revision,
    required this.batchIndex,
    required this.hasMore,
    required this.supportsDelta,
    required this.changes,
    required this.report,
  });

  factory SyncBatchResponseDto.fromJson(Map<String, dynamic> json) =>
      _$SyncBatchResponseDtoFromJson(json);

  final String status;
  final int revision;
  final int batchIndex;
  final bool hasMore;
  final bool supportsDelta;
  final List<SyncChangeDto> changes;
  final SyncApplyReportDto report;

  Map<String, dynamic> toJson() => _$SyncBatchResponseDtoToJson(this);
}

/// Тело POST /api/sync/ack. commit=true — курсоры двигаются.
@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class SyncAckRequestDto {
  const SyncAckRequestDto({
    required this.phase,
    required this.batchIndex,
    required this.commit,
    required this.pulled,
    required this.revision,
    required this.peerRevision,
  });

  factory SyncAckRequestDto.fromJson(Map<String, dynamic> json) =>
      _$SyncAckRequestDtoFromJson(json);

  final String phase;
  final int batchIndex;
  final bool commit;

  /// Был ли pull (при sendOnly пир свой курсор не двигает).
  final bool pulled;

  /// Revision инициатора на старте обмена.
  final int revision;

  /// Revision отвечающего на старте обмена.
  final int peerRevision;

  Map<String, dynamic> toJson() => _$SyncAckRequestDtoToJson(this);
}

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class SyncAckResponseDto {
  const SyncAckResponseDto({
    required this.status,
    required this.revision,
    required this.committed,
  });

  factory SyncAckResponseDto.fromJson(Map<String, dynamic> json) =>
      _$SyncAckResponseDtoFromJson(json);

  final String status;
  final int revision;
  final bool committed;

  Map<String, dynamic> toJson() => _$SyncAckResponseDtoToJson(this);
}
