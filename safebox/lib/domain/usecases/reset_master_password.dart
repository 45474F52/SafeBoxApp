import 'package:safebox/core/crypto/crypto_purpose.dart';
import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/core/crypto/recovery_crypto.dart';
import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';
import 'package:safebox/domain/repositories/vault_repository.dart';

enum ResetMasterPasswordStatus { success, failed }

final class ResetMasterPasswordResult {
  const ResetMasterPasswordResult(this.status, {this.newMnemonic, this.newKey});

  final ResetMasterPasswordStatus status;
  final Sensitive<String>? newMnemonic;
  final VaultKey? newKey;
}

final class ResetMasterPassword {
  const ResetMasterPassword({
    required MasterKeyService masterKey,
    required VaultRepository vault,
    required RecoveryCrypto recoveryCrypto,
    required VaultCipher cipher,
    required EmergencyAccessRepository emergencyAccess,
    required BiometricsRepository biometrics,
  }) : _masterKey = masterKey,
       _vault = vault,
       _recoveryCrypto = recoveryCrypto,
       _cipher = cipher,
       _emergencyAccess = emergencyAccess,
       _biometrics = biometrics;

  final MasterKeyService _masterKey;
  final VaultRepository _vault;
  final RecoveryCrypto _recoveryCrypto;
  final VaultCipher _cipher;
  final EmergencyAccessRepository _emergencyAccess;
  final BiometricsRepository _biometrics;

  Future<ResetMasterPasswordResult> call({
    required VaultKey oldKey,
    required String newPassword,
  }) async {
    VaultKey? newKey;
    var filesCommitted = false;

    try {
      final newMnemonic = await _recoveryCrypto.generateMnemonic();
      newKey = await _recoveryCrypto.deriveKeyFromMnemonic(newMnemonic);

      await _vault.reencryptAll(oldKey: oldKey, newKey: newKey);
      filesCommitted = true;

      final encryptedMnemonic = await _cipher.encrypt(
        newMnemonic.value,
        key: newKey,
        purpose: CryptoPurpose.vaultMnemonic,
      );

      await _masterKey.resetMasterPasswordWithRotation(
        verifiedKey: oldKey,
        newKey: newKey,
        newPassword: newPassword,
        encryptedMnemonic: encryptedMnemonic,
      );
      await _masterKey.commitPasswordChange();

      try {
        await _biometrics.disable();
      } catch (e) {
        AppLogger.warning(
          'biometrics disable after reset failed (${e.runtimeType})',
        );
      }

      try {
        await _vault.purgeBackups();
      } catch (_) {}

      try {
        await _emergencyAccess.disable();
      } catch (e) {
        AppLogger.warning('emergency disable failed (${e.runtimeType})');
      }

      return ResetMasterPasswordResult(
        ResetMasterPasswordStatus.success,
        newMnemonic: newMnemonic,
        newKey: newKey,
      );
    } catch (e) {
      AppLogger.error('master reset failed (${e.runtimeType})');

      if (filesCommitted) {
        try {
          await _vault.rollbackReencryption(oldKey: oldKey);
        } catch (e2) {
          AppLogger.error('master reset rollback failed (${e2.runtimeType})');
        }
      }

      try {
        await _masterKey.discardPasswordChange();
      } catch (_) {}

      newKey?.zeroize();
      return const ResetMasterPasswordResult(ResetMasterPasswordStatus.failed);
    }
  }
}
