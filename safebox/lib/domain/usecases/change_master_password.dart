import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';

enum ChangeMasterPasswordStatus { success, wrongCurrent, failed }

final class ChangeMasterPasswordResult {
  const ChangeMasterPasswordResult(this.status);
  final ChangeMasterPasswordStatus status;
}

final class ChangeMasterPassword {
  const ChangeMasterPassword({
    required MasterKeyService masterKey,
    required BiometricsRepository biometrics,
    required AuditLogRepository audit,
  }) : _biometrics = biometrics,
       _masterKey = masterKey,
       _audit = audit;

  final MasterKeyService _masterKey;
  final BiometricsRepository _biometrics;
  final AuditLogRepository _audit;

  Future<ChangeMasterPasswordResult> call({
    required String current,
    required String next,
  }) async {
    try {
      final key = await _masterKey.changeMasterPassword(
        current: current,
        next: next,
      );
      key.zeroize();
      await _masterKey.commitPasswordChange();
      await _biometrics.updateStoredPassword(next);
      await _audit.log(AuditEventType.masterPasswordChanged);
      return const ChangeMasterPasswordResult(
        ChangeMasterPasswordStatus.success,
      );
    } on AuthException {
      await _discard();
      return const ChangeMasterPasswordResult(
        ChangeMasterPasswordStatus.wrongCurrent,
      );
    } catch (e) {
      AppLogger.error('master change failed (${e.runtimeType})');
      await _discard();
      return const ChangeMasterPasswordResult(
        ChangeMasterPasswordStatus.failed,
      );
    }
  }

  Future<void> _discard() async {
    try {
      await _masterKey.discardPasswordChange();
    } catch (_) {}
  }
}
