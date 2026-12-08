import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:safebox/app/providers/app_dirs_provider.dart';
import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/app/providers/sync_providers.dart';
import 'package:safebox/app/router/app_router.dart';
import 'package:safebox/core/platform/screenshot_protection.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/data/repositories/app_reset_repository_impl.dart';
import 'package:safebox/domain/repositories/app_reset_repository.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';
import 'package:safebox/domain/repositories/history_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/paired_devices_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/repositories/sync_repository.dart';
import 'package:safebox/domain/repositories/sync_state_repository.dart';
import 'package:safebox/domain/repositories/vault_repository.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/sync/discovery_service.dart';
import 'package:safebox/domain/sync/pairing_service.dart';
import 'package:safebox/domain/sync/sync_service.dart';
import 'package:safebox/domain/vault/app_reset_epoch.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:safebox/features/settings/application/master_password_reminder_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/shared/undo/undo_controller.dart';

final List<Override> resetOverrides = [
  appResetRepositoryProvider.overrideWith(
    (ref) => AppResetRepositoryImpl(
      directory: ref.watch(appSupportDirProvider),
      secureStorage: const FlutterSecureStorage(),
    ),
  ),
];

/// Активируется одной строкой в SafeBoxApp (по образцу syncBootstrapProvider).
final appResetBootstrapProvider = Provider<void>((ref) {
  ref.listen<int>(appResetEpochProvider, (_, _) {
    _invalidateEverything(ref);
    ref.read(appRouterProvider).go('/create-master');
  });
});

void _invalidateEverything(Ref ref) {
  // Крипто: BruteForceProtector держит в памяти счётчик и MAC-ключ, которых
  // больше нет в keystore. Без пересоздания следующий createMasterPassword
  // подпишет security_state.json утраченным ключом → tamper-lockout.
  ref.invalidate(masterKeyServiceProvider);
  ref.invalidate(sessionMasterKeyProvider);
  ref.invalidate(vaultCipherProvider);
  ref.invalidate(recoveryCryptoProvider);
  ref.invalidate(biometricsRepositoryProvider);

  // Sync: identity-ключи, сессии, транспорты.
  ref.invalidate(syncCryptoProvider);
  ref.invalidate(syncSessionRegistryProvider);
  ref.invalidate(syncServiceProvider);
  ref.invalidate(pairingServiceProvider);
  ref.invalidate(discoveryServiceProvider);
  ref.invalidate(syncServerProvider);
  ref.invalidate(syncRepositoryProvider);
  ref.invalidate(syncStateRepositoryProvider);
  ref.invalidate(pairedDevicesRepositoryProvider);
  ref.invalidate(pairedDevicesProvider);

  // Данные vault.
  ref.invalidate(historyRepositoryProvider);
  ref.invalidate(passwordsRepositoryProvider);
  ref.invalidate(cardsRepositoryProvider);
  ref.invalidate(notesRepositoryProvider);
  ref.invalidate(identitiesRepositoryProvider);
  ref.invalidate(otpRepositoryProvider);
  ref.invalidate(vaultRepositoryProvider);
  ref.invalidate(vaultRevisionProvider);
  ref.invalidate(undoControllerProvider);

  // UI-состояние.
  ref.invalidate(settingsControllerProvider);
  ref.invalidate(emergencyAccessRepositoryProvider);
  ref.invalidate(emergencyAccessConfigProvider);
  ref.invalidate(masterPasswordReminderControllerProvider);

  // Настройки сброшены → защита скриншотов снова дефолтная (mobile).
  if (PlatformExtensions.isMobile) {
    unawaited(ref.read(screenshotProtectionProvider).setEnabled(true));
  }
}
