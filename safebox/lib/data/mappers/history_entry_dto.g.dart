// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_entry_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HistoryEntryDto _$HistoryEntryDtoFromJson(Map<String, dynamic> json) =>
    HistoryEntryDto(
      id: json['id'] as String,
      entityType: json['entityType'] as String,
      entityId: json['entityId'] as String,
      action: json['action'] as String,
      title: json['title'] as String,
      snapshot: json['snapshot'] as Map<String, dynamic>,
      createdAt: json['createdAt'] as String,
      previous: json['previous'] as Map<String, dynamic>?,
      vectorClock: (json['vectorClock'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ),
      conflictWinnerNodeId: json['conflictWinnerNodeId'] as String?,
    );

Map<String, dynamic> _$HistoryEntryDtoToJson(HistoryEntryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'entityType': instance.entityType,
      'entityId': instance.entityId,
      'action': instance.action,
      'title': instance.title,
      'snapshot': instance.snapshot,
      'createdAt': instance.createdAt,
      'previous': ?instance.previous,
      'vectorClock': ?instance.vectorClock,
      'conflictWinnerNodeId': ?instance.conflictWinnerNodeId,
    };
