import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';

enum ChangeMasterPasswordStatus {
  success,
  successLegacyRequired,
  wrongCurrent,
  failed,
}

final class ChangeMasterPasswordResult {
  const ChangeMasterPasswordResult(
    this.status, {
    this.legacyDecisionRequired = false,
  });

  final ChangeMasterPasswordStatus status;
  final bool legacyDecisionRequired;
}

final class ChangeMasterPassword {
  const ChangeMasterPassword({
    required MasterKeyService masterKey,
    required BiometricsRepository biometrics,
    required AuditLogRepository audit,
    required EmergencyAccessRepository emergencyAccess,
  }) : _biometrics = biometrics,
       _masterKey = masterKey,
       _audit = audit,
       _emergencyAccess = emergencyAccess;

  final MasterKeyService _masterKey;
  final BiometricsRepository _biometrics;
  final AuditLogRepository _audit;
  final EmergencyAccessRepository _emergencyAccess;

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
      await _audit.log(AuditEventType.masterPasswordChanged);

      var legacyRequired = false;

      try {
        final config = await _emergencyAccess.getConfig();
        legacyRequired = config?.isEnabled ?? false;

        if (legacyRequired) {
          await _emergencyAccess.markNeedsReenrollment();
        }
      } catch (e) {
        AppLogger.warning('legacy reenrollment flag failed (${e.runtimeType})');
      }

      try {
        await _biometrics.updateStoredPassword(next);
      } catch (e) {
        AppLogger.warning(
          'biometrics update after password change failed (${e.runtimeType})',
        );
      }

      return ChangeMasterPasswordResult(
        legacyRequired
            ? ChangeMasterPasswordStatus.successLegacyRequired
            : ChangeMasterPasswordStatus.success,
        legacyDecisionRequired: legacyRequired,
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
