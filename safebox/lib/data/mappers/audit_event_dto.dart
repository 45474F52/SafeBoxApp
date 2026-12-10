import 'package:json_annotation/json_annotation.dart';

part 'audit_event_dto.g.dart';

@JsonSerializable(includeIfNull: false)
class AuditEventDto {
  const AuditEventDto({
    required this.timestamp,
    required this.type,
    this.details,
  });

  final DateTime timestamp;
  final String type;
  final String? details;

  factory AuditEventDto.fromJson(Map<String, dynamic> json) =>
      _$AuditEventDtoFromJson(json);

  Map<String, dynamic> toJson() => _$AuditEventDtoToJson(this);
}
