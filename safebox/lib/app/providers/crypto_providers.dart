import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/core/crypto/random_service.dart';
import 'package:safebox/core/crypto/recovery_crypto.dart';
import 'package:safebox/core/crypto/vault_cipher.dart';

final vaultCipherProvider = Provider<VaultCipher>(
  (ref) => throw UnimplementedError('vaultCipherProvider binding is missing'),
);

final masterKeyServiceProvider = Provider<MasterKeyService>(
  (ref) =>
      throw UnimplementedError('masterKeyServiceProvider binding is missing'),
);

final randomServiceProvider = Provider<RandomService>(
  (ref) => throw UnimplementedError('randomServiceProvider binding is missing'),
);

final recoveryCryptoProvider = Provider<RecoveryCrypto>(
  (ref) =>
      throw UnimplementedError('recoveryCryptoProvider binding is missing'),
);
