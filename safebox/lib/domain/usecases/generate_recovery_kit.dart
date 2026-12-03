import 'package:safebox/core/crypto/recovery_crypto.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/domain/entities/recovery_kit.dart';

final class GenerateRecoveryKit {
  final RecoveryCrypto _recoveryCrypto;

  const GenerateRecoveryKit(this._recoveryCrypto);

  Future<RecoveryKit> call({
    required VaultKey key,
    required int total,
    required int threshold,
  }) async {
    if (threshold < 2 || total < threshold) {
      throw VaultException('recovery_invalid_shamir_params');
    }

    final mnemonic = await _recoveryCrypto.generateMnemonic();

    final shares = await _recoveryCrypto.splitKey(
      key,
      total: total,
      threshold: threshold,
    );

    return RecoveryKit(
      mnemonic: mnemonic,
      shares: shares,
      threshold: threshold,
      total: total,
    );
  }
}
