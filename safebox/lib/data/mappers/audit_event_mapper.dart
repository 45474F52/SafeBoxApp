import 'package:safebox/domain/entities/audit_event.dart';

import 'audit_event_dto.dart';

final class AuditEventMapper {
  const AuditEventMapper._();

  static AuditEvent? toEntity(AuditEventDto dto) {
    AuditEventType? type;

    for (final value in AuditEventType.values) {
      if (value.name == dto.type) {
        type = value;
        break;
      }
    }

    if (type == null) return null;

    return AuditEvent(
      timestamp: dto.timestamp.toUtc(),
      type: type,
      details: dto.details,
    );
  }

  static AuditEventDto toDto(AuditEvent event) {
    return AuditEventDto(
      timestamp: event.timestamp.toUtc(),
      type: event.type.name,
      details: event.details,
    );
  }
}
