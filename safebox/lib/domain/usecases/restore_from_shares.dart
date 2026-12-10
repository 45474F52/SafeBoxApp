import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/core/crypto/recovery_crypto.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';

final class RestoreFromShares {
  final RecoveryCrypto _recoveryCrypto;
  final MasterKeyService _masterKeyService;
  final AuditLogRepository _audit;

  const RestoreFromShares(
    this._recoveryCrypto,
    this._masterKeyService,
    this._audit,
  );

  Future<VaultKey> call(List<Sensitive<String>> shares) async {
    final key = await _recoveryCrypto.combineShares(shares);

    bool verified;

    try {
      verified = await _masterKeyService.verifyKey(key);
    } catch (_) {
      key.zeroize();
      rethrow;
    }

    if (!verified) {
      key.zeroize();
      throw AuthException('recovery_invalid_key');
    }

    await _audit.log(AuditEventType.backupRestored, details: 'source: shares');

    return key;
  }
}
