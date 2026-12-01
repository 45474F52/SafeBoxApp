import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/core/crypto/random_service.dart';
import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/data/crypto/adapters/aes_gcm_vault_cipher.dart';
import 'package:safebox/data/crypto/adapters/master_key_service_impl.dart';

final appSupportDirProvider = Provider<Directory>((ref) {
  throw UnimplementedError('override in main');
});

final vaultCipherProvider = Provider<VaultCipher>((ref) {
  return AesGcmVaultCipher();
});

final masterKeyServiceProvider = Provider<MasterKeyService>((ref) {
  return MasterKeyServiceImpl(appSupportDir: ref.watch(appSupportDirProvider));
});

final randomServiceProvider = Provider<RandomService>((ref) {
  return RandomService();
});
