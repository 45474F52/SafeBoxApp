import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';

enum ChangeMasterPasswordStatus { success, wrongCurrent, failed }

final class ChangeMasterPasswordResult {
  const ChangeMasterPasswordResult(this.status);
  final ChangeMasterPasswordStatus status;
}

final class ChangeMasterPassword {
  const ChangeMasterPassword({required MasterKeyService masterKey})
    : _masterKey = masterKey;

  final MasterKeyService _masterKey;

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
