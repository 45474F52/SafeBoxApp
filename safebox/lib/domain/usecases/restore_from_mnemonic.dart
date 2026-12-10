import 'package:safebox/core/crypto/recovery_crypto.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';

final class RestoreFromMnemonic {
  final RecoveryCrypto _recoveryCrypto;
  final AuditLogRepository _audit;

  const RestoreFromMnemonic(this._recoveryCrypto, this._audit);

  Future<VaultKey> call(Sensitive<String> mnemonic) async {
    final key = await _recoveryCrypto.deriveKeyFromMnemonic(mnemonic);

    await _audit.log(
      AuditEventType.backupRestored,
      details: 'source: mnemonic',
    );

    return key;
  }
}
