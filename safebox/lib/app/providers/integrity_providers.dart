import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:safebox/app/providers/app_dirs_provider.dart';
import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/data/storage/vault_integrity_service_impl.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/vault/vault_integrity_service.dart';

final List<Override> integrityOverrides = [
  vaultIntegrityServiceProvider.overrideWith((ref) {
    // Пересоздание на lock/unlock: ключ берётся из актуальной сессии.
    ref.watch(sessionControllerProvider);
    return VaultIntegrityServiceImpl(
      directory: ref.watch(appSupportDirProvider),
      cipher: ref.watch(vaultCipherProvider),
      keyGetter: () {
        final session = ref.read(sessionControllerProvider);
        return session is SessionUnlocked ? session.key : null;
      },
      secureStorage: const FlutterSecureStorage(),
    );
  }),
];
