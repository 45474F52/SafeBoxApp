import 'package:safebox/app/providers/app_dirs_provider.dart';
import 'package:safebox/data/services/audit_logger.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';

final auditLoggerOverride = auditLogRepositoryProvider.overrideWith(
  (ref) => AuditLoggerImpl(appSupportDir: ref.watch(appSupportDirProvider)),
);
