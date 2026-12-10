import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:safebox/app/providers/app_dirs_provider.dart';
import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/core/crypto/random_service.dart';
import 'package:safebox/data/crypto/adapters/aes_gcm_vault_cipher.dart';
import 'package:safebox/data/crypto/adapters/master_key_service_impl.dart';
import 'package:safebox/data/crypto/adapters/recovery_crypto_impl.dart';
import 'package:safebox/data/crypto/brute_force_protector.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';

final List<Override> cryptoOverrides = [
  vaultCipherProvider.overrideWith((ref) => AesGcmVaultCipher()),
  recoveryCryptoProvider.overrideWith((ref) => const RecoveryCryptoImpl()),
  randomServiceProvider.overrideWith((ref) => RandomService()),
  masterKeyServiceProvider.overrideWith(
    (ref) => MasterKeyServiceImpl(
      appSupportDir: ref.watch(appSupportDirProvider),
      recoveryCrypto: ref.watch(recoveryCryptoProvider),
      vaultCipher: ref.watch(vaultCipherProvider),
      bruteForce: BruteForceProtector(
        appSupportDir: ref.watch(appSupportDirProvider),
        secureStorage: const FlutterSecureStorage(),
      ),
      audit: ref.watch(auditLogRepositoryProvider),
    ),
  ),
];
