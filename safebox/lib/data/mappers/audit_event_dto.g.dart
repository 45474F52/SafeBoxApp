// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_event_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditEventDto _$AuditEventDtoFromJson(Map<String, dynamic> json) =>
    AuditEventDto(
      timestamp: DateTime.parse(json['timestamp'] as String),
      type: json['type'] as String,
      details: json['details'] as String?,
    );

Map<String, dynamic> _$AuditEventDtoToJson(AuditEventDto instance) =>
    <String, dynamic>{
      'timestamp': instance.timestamp.toIso8601String(),
      'type': instance.type,
      'details': ?instance.details,
    };
