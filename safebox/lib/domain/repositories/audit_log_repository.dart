import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/audit_event.dart';

abstract class AuditLogRepository {
  Future<void> log(AuditEventType type, {String? details});

  Future<List<AuditEvent>> getEvents({int limit = 100, int offset = 0});

  Future<void> clear();
}

final auditLogRepositoryProvider = Provider<AuditLogRepository>(
  (_) => throw UnimplementedError('auditLogRepositoryProvider'),
);
