import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';

enum ResetMasterPasswordStatus { success, failed }

final class ResetMasterPasswordResult {
  const ResetMasterPasswordResult(this.status);
  final ResetMasterPasswordStatus status;
}

final class ResetMasterPassword {
  const ResetMasterPassword({
    required MasterKeyService masterKey,
    required EmergencyAccessRepository emergencyAccess,
  }) : _masterKey = masterKey,
       _emergencyAccess = emergencyAccess;

  final MasterKeyService _masterKey;
  final EmergencyAccessRepository _emergencyAccess;

  Future<ResetMasterPasswordResult> call({
    required VaultKey verifiedKey,
    required String newPassword,
  }) async {
    try {
      await _masterKey.resetMasterPassword(
        verifiedKey: verifiedKey,
        newPassword: newPassword,
      );
      await _masterKey.commitPasswordChange();
    } catch (e) {
      AppLogger.error('master reset failed (${e.runtimeType})');
      try {
        await _masterKey.discardPasswordChange();
      } catch (_) {}
      return const ResetMasterPasswordResult(ResetMasterPasswordStatus.failed);
    }

    try {
      await _emergencyAccess.updateLastActivity();
    } catch (e) {
      AppLogger.warning('emergency mode clear failed (${e.runtimeType})');
    }

    return const ResetMasterPasswordResult(ResetMasterPasswordStatus.success);
  }
}
