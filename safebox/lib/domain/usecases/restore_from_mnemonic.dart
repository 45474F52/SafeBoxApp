import 'package:safebox/core/crypto/recovery_crypto.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/utils/sensitive.dart';

final class RestoreFromMnemonic {
  final RecoveryCrypto _recoveryCrypto;

  const RestoreFromMnemonic(this._recoveryCrypto);

  Future<VaultKey> call(Sensitive<String> mnemonic) async {
    return await _recoveryCrypto.deriveKeyFromMnemonic(mnemonic);
  }
}
