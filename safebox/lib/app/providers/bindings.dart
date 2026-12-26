import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/crypto/crypto_purpose.dart';
import 'package:safebox/core/crypto/random_service.dart';
import 'package:safebox/core/platform/clipboard_channel.dart';
import 'package:safebox/data/autofill/cross_device_autofill_service.dart';
import 'package:safebox/data/crypto/adapters/aes_gcm_vault_cipher.dart';
import 'package:safebox/data/crypto/adapters/master_key_service_impl.dart';
import 'package:safebox/data/crypto/adapters/recovery_crypto_impl.dart';
import 'package:safebox/data/crypto/brute_force_protector.dart';
import 'package:safebox/data/export_import/encrypted_archive_reader_impl.dart';
import 'package:safebox/data/export_import/encrypted_archive_writer_impl.dart';
import 'package:safebox/data/export_import/export_service_impl.dart';
import 'package:safebox/data/export_import/full_vault_backup_reader_impl.dart';
import 'package:safebox/data/export_import/full_vault_backup_writer_impl.dart';
import 'package:safebox/data/export_import/import_service_impl.dart';
import 'package:safebox/data/export_import/recovery_kit_pdf_writer_impl.dart';
import 'package:safebox/data/export_import/settings_backup_service.dart';
import 'package:safebox/data/hibp/hibp_checker_impl.dart';
import 'package:safebox/data/platform/notification_service.dart';
import 'package:safebox/data/platform/screenshot_protection_impl.dart';
import 'package:safebox/data/repositories/app_reset_repository_impl.dart';
import 'package:safebox/data/repositories/biometrics_repository_impl.dart';
import 'package:safebox/data/repositories/cards_repository_impl.dart';
import 'package:safebox/data/repositories/emergency_access_repository_impl.dart';
import 'package:safebox/data/repositories/history_repository_impl.dart';
import 'package:safebox/data/repositories/identities_repository_impl.dart';
import 'package:safebox/data/repositories/notes_repository_impl.dart';
import 'package:safebox/data/repositories/otp_repository_impl.dart';
import 'package:safebox/data/repositories/passwords_repository_impl.dart';
import 'package:safebox/data/repositories/settings_repository_impl.dart';
import 'package:safebox/data/repositories/share_repository_impl.dart';
import 'package:safebox/data/repositories/vault_repository_impl.dart';
import 'package:safebox/data/scanner/qr_decoder_impl.dart';
import 'package:safebox/data/scanner/qr_payload_classifier_impl.dart';
import 'package:safebox/data/services/audit_logger.dart';
import 'package:safebox/data/services/cloud_backup_service.dart';
import 'package:safebox/data/services/file_save_service_impl.dart';
import 'package:safebox/data/share/share_service.dart';
import 'package:safebox/data/storage/encrypted_file_storage.dart';
import 'package:safebox/data/storage/plain_json_storage.dart';
import 'package:safebox/data/storage/vault_files.dart';
import 'package:safebox/data/storage/vault_integrity_service_impl.dart';
import 'package:safebox/data/sync/discovery/discovery_service_impl.dart';
import 'package:safebox/data/sync/paired_devices_repository_impl.dart';
import 'package:safebox/data/sync/pairing/pairing_service_impl.dart';
import 'package:safebox/data/sync/repositories/sync_aware_history_repository.dart';
import 'package:safebox/data/sync/repositories/sync_aware_repositories.dart';
import 'package:safebox/data/sync/state/sync_state_repository_impl.dart';
import 'package:safebox/data/sync/sync_repository_impl.dart';
import 'package:safebox/data/sync/sync_service_impl.dart';
import 'package:safebox/data/utils/qr_image_decoder_adapter.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/history_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/repositories/vault_repository.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/autofill/application/cross_device_autofill_status_controller.dart';

// ── Vault-repository factories ──────────────────────────────────────────────

EncryptedFileStorage _createStorage(Ref ref, String fileName, String purpose) {
  ref.watch(sessionControllerProvider);
  return EncryptedFileStorage(
    fileName: fileName,
    purpose: purpose,
    directory: ref.watch(appSupportDirProvider),
    cipher: ref.watch(vaultCipherProvider),
    keyGetter: () {
      final session = ref.read(sessionControllerProvider);
      return session is SessionUnlocked ? session.key : null;
    },
  );
}

HistoryRepository _historyFactory(Ref ref) => SyncAwareHistoryRepository(
  inner: HistoryRepositoryImpl(
    storage: _createStorage(
      ref,
      VaultFiles.history,
      CryptoPurpose.vaultHistory,
    ),
  ),
  state: ref.watch(syncStateRepositoryProvider),
  nodeId: syncNodeId(ref),
  notifyHistory: syncNotifyHistory(ref),
);

PasswordsRepository _passwordsFactory(Ref ref) => SyncAwarePasswordsRepository(
  inner: PasswordsRepositoryImpl(
    storage: _createStorage(
      ref,
      VaultFiles.passwords,
      CryptoPurpose.vaultPasswords,
    ),
    history: ref.watch(historyRepositoryProvider),
    onMutated: ref.read(autofillMutationProvider),
  ),
  state: ref.watch(syncStateRepositoryProvider),
  history: ref.watch(historyRepositoryProvider),
  nodeId: syncNodeId(ref),
  notify: syncNotify(ref),
);

CardsRepository _cardsFactory(Ref ref) => SyncAwareCardsRepository(
  inner: CardsRepositoryImpl(
    storage: _createStorage(ref, VaultFiles.cards, CryptoPurpose.vaultCards),
    history: ref.watch(historyRepositoryProvider),
  ),
  state: ref.watch(syncStateRepositoryProvider),
  history: ref.watch(historyRepositoryProvider),
  nodeId: syncNodeId(ref),
  notify: syncNotify(ref),
);

NotesRepository _notesFactory(Ref ref) => SyncAwareNotesRepository(
  inner: NotesRepositoryImpl(
    storage: _createStorage(ref, VaultFiles.notes, CryptoPurpose.vaultNotes),
    history: ref.watch(historyRepositoryProvider),
  ),
  state: ref.watch(syncStateRepositoryProvider),
  history: ref.watch(historyRepositoryProvider),
  nodeId: syncNodeId(ref),
  notify: syncNotify(ref),
);

IdentitiesRepository _identitiesFactory(Ref ref) =>
    SyncAwareIdentitiesRepository(
      inner: IdentitiesRepositoryImpl(
        storage: _createStorage(
          ref,
          VaultFiles.identities,
          CryptoPurpose.vaultIdentities,
        ),
        history: ref.watch(historyRepositoryProvider),
      ),
      state: ref.watch(syncStateRepositoryProvider),
      history: ref.watch(historyRepositoryProvider),
      nodeId: syncNodeId(ref),
      notify: syncNotify(ref),
    );

OtpRepository _otpFactory(Ref ref) => SyncAwareOtpRepository(
  inner: OtpRepositoryImpl(
    storage: _createStorage(ref, VaultFiles.otp, CryptoPurpose.vaultOtp),
    history: ref.watch(historyRepositoryProvider),
  ),
  state: ref.watch(syncStateRepositoryProvider),
  history: ref.watch(historyRepositoryProvider),
  nodeId: syncNodeId(ref),
  notify: syncNotify(ref),
);

VaultRepository _vaultFactory(Ref ref) {
  return VaultRepositoryImpl(
    cipher: ref.watch(vaultCipherProvider),
    participants: [
      ref.watch(passwordsRepositoryProvider),
      ref.watch(cardsRepositoryProvider),
      ref.watch(notesRepositoryProvider),
      ref.watch(identitiesRepositoryProvider),
      ref.watch(otpRepositoryProvider),
      ref.watch(historyRepositoryProvider),
    ],
  );
}

// ── All app overrides ────────────────────────────────────────────────

final List<Override> bindings = <Override>[
  // Crypto.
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

  // Session / file services.
  sessionMasterKeyProvider.overrideWith(
    (ref) => ref.watch(masterKeyServiceProvider),
  ),
  fileSaveServiceProvider.overrideWithValue(FileSaveServiceImpl()),
  clipboardServiceProvider.overrideWithValue(const ClipboardServiceImpl()),

  // Notifications: Android-строки приходят из ARB, native только показывает.
  notificationServiceProvider.overrideWith(
    (ref) => NotificationService(
      androidSender: Platform.isAndroid
          ? ({
              required int id,
              required String title,
              required String body,
              required bool openApp,
              required bool highPriority,
            }) => ref
                .read(autofillSyncProvider)
                .showNotification(
                  id: id,
                  title: title,
                  body: body,
                  openApp: openApp,
                  highPriority: highPriority,
                )
          : null,
    ),
  ),

  // Vault-repositories.
  historyRepositoryProvider.overrideWith(_historyFactory),
  passwordsRepositoryProvider.overrideWith(_passwordsFactory),
  cardsRepositoryProvider.overrideWith(_cardsFactory),
  notesRepositoryProvider.overrideWith(_notesFactory),
  identitiesRepositoryProvider.overrideWith(_identitiesFactory),
  otpRepositoryProvider.overrideWith(_otpFactory),
  vaultRepositoryProvider.overrideWith(_vaultFactory),

  // Plain-JSON repositories, audit.
  auditLogRepositoryProvider.overrideWith(
    (ref) => AuditLoggerImpl(appSupportDir: ref.watch(appSupportDirProvider)),
  ),
  emergencyAccessRepositoryProvider.overrideWith(
    (ref) => EmergencyAccessRepositoryImpl(
      configPath:
          '${ref.watch(appSupportDirProvider).path}${Platform.pathSeparator}emergency_access.json',
      audit: ref.watch(auditLogRepositoryProvider),
    ),
  ),
  settingsRepositoryProvider.overrideWithValue(
    SettingsRepositoryImpl(
      storage: PlainJsonStorage(fileName: 'app_settings.json'),
    ),
  ),
  biometricsRepositoryProvider.overrideWith(
    (ref) => BiometricsRepositoryImpl(
      masterKey: ref.read(masterKeyServiceProvider),
      audit: ref.read(auditLogRepositoryProvider),
    ),
  ),
  appResetRepositoryProvider.overrideWith(
    (ref) => AppResetRepositoryImpl(
      directory: ref.watch(appSupportDirProvider),
      secureStorage: const FlutterSecureStorage(),
    ),
  ),

  // Cloud Backup.
  fullVaultBackupWriterProvider.overrideWithValue(
    const FullVaultBackupWriterImpl(),
  ),
  fullVaultBackupReaderProvider.overrideWithValue(
    const FullVaultBackupReaderImpl(),
  ),
  cloudBackupServiceProvider.overrideWith(
    (ref) => CloudBackupService(
      passwords: ref.watch(passwordsRepositoryProvider),
      cards: ref.watch(cardsRepositoryProvider),
      notes: ref.watch(notesRepositoryProvider),
      identities: ref.watch(identitiesRepositoryProvider),
      otp: ref.watch(otpRepositoryProvider),
      history: ref.watch(historyRepositoryProvider),
      settings: ref.watch(settingsRepositoryProvider),
      audit: ref.watch(auditLogRepositoryProvider),
      writer: ref.watch(fullVaultBackupWriterProvider),
      reader: ref.watch(fullVaultBackupReaderProvider),
    ),
  ),

  // Autofill.
  autofillMutationProvider.overrideWith((ref) {
    final sync = ref.read(autofillSyncProvider);
    return () => unawaited(sync.invalidateCache());
  }),
  crossDeviceAutofillLookupProvider.overrideWith((ref) {
    final service = CrossDeviceAutofillService(
      settings: ref.watch(settingsRepositoryProvider),
      paired: ref.watch(pairedDevicesRepositoryProvider),
      registry: ref.watch(syncSessionRegistryProvider),
      client: ref.watch(syncHttpClientProvider),
      crypto: ref.watch(syncCryptoProvider),
      audit: ref.watch(auditLogRepositoryProvider),
      pairing: ref.watch(pairingServiceProvider) as PairingServiceImpl,
      discovery: ref.watch(discoveryServiceProvider),
      isUnlocked: () => ref.read(sessionControllerProvider) is SessionUnlocked,
      onStatus: (status) =>
          ref.read(crossDeviceAutofillStatusProvider.notifier).set(status),
    );
    ref.onDispose(service.dispose);
    return service;
  }),

  // Export / Import.
  exportServiceProvider.overrideWith(
    (ref) => ExportServiceImpl(
      fileSaver: ref.watch(fileSaveServiceProvider),
      passwords: ref.watch(passwordsRepositoryProvider),
      cards: ref.watch(cardsRepositoryProvider),
      notes: ref.watch(notesRepositoryProvider),
      identities: ref.watch(identitiesRepositoryProvider),
      otp: ref.watch(otpRepositoryProvider),
    ),
  ),
  importServiceProvider.overrideWith(
    (ref) => ImportServiceImpl(
      passwords: ref.watch(passwordsRepositoryProvider),
      cards: ref.watch(cardsRepositoryProvider),
      notes: ref.watch(notesRepositoryProvider),
      identities: ref.watch(identitiesRepositoryProvider),
      otp: ref.watch(otpRepositoryProvider),
    ),
  ),
  encryptedArchiveWriterProvider.overrideWithValue(
    const EncryptedArchiveWriterImpl(),
  ),
  encryptedArchiveReaderProvider.overrideWithValue(
    const EncryptedArchiveReaderImpl(),
  ),
  settingsBackupServiceProvider.overrideWith(
    (ref) => SettingsBackupServiceImpl(
      settings: ref.watch(settingsRepositoryProvider),
    ),
  ),
  recoveryKitPdfWriterProvider.overrideWithValue(
    const RecoveryKitPdfWriterImpl(),
  ),

  // Share.
  shareRepositoryProvider.overrideWith(
    (ref) => ShareRepositoryImpl(
      passwords: ref.watch(passwordsRepositoryProvider),
      cards: ref.watch(cardsRepositoryProvider),
      notes: ref.watch(notesRepositoryProvider),
      identities: ref.watch(identitiesRepositoryProvider),
      otp: ref.watch(otpRepositoryProvider),
      shareService: ShareService(
        cipher: ref.watch(vaultCipherProvider),
        random: ref.watch(randomServiceProvider),
      ),
      random: ref.watch(randomServiceProvider),
    ),
  ),

  // Security / Scanner / Platform.
  hibpCheckerProvider.overrideWith(
    (ref) => HibpCheckerImpl(
      client: ref.watch(hibpClientProvider),
      cache: ref.watch(hibpCacheProvider),
    ),
  ),
  qrPayloadClassifierProvider.overrideWithValue(
    const QrPayloadClassifierImpl(),
  ),
  qrDecoderProvider.overrideWithValue(const QrDecoderImpl()),
  screenshotProtectionProvider.overrideWithValue(ScreenshotProtectionImpl()),
  qrImageDecoderPortProvider.overrideWithValue(const QrImageDecoderAdapter()),

  // Integrity: recreate on lock/unlock — key from actual session.
  vaultIntegrityServiceProvider.overrideWith((ref) {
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

  // Sync.
  pairedDevicesRepositoryProvider.overrideWith(
    (ref) => PairedDevicesRepositoryImpl(
      storage: PlainJsonStorage(fileName: 'paired_devices.json'),
    ),
  ),
  discoveryServiceProvider.overrideWith((ref) {
    final service = DiscoveryServiceImpl(
      crypto: ref.watch(syncCryptoProvider),
      paired: ref.watch(pairedDevicesRepositoryProvider),
      alias: () => ref.read(syncDeviceAliasProvider),
      deviceIcon: () => ref.read(syncDeviceIconProvider),
      port: () => ref.read(syncServerPortProvider).value,
    );
    ref.onDispose(service.dispose);
    return service;
  }),
  pairingServiceProvider.overrideWith((ref) {
    final service = PairingServiceImpl(
      crypto: ref.watch(syncCryptoProvider),
      registry: ref.watch(syncSessionRegistryProvider),
      client: ref.watch(syncHttpClientProvider),
      paired: ref.watch(pairedDevicesRepositoryProvider),
      alias: () => ref.read(syncDeviceAliasProvider),
      deviceIcon: () => ref.read(syncDeviceIconProvider),
      port: () => ref.read(syncServerPortProvider).value,
    );
    ref.onDispose(service.dispose);
    return service;
  }),
  syncServiceProvider.overrideWith(
    (ref) => SyncServiceImpl(
      crypto: ref.watch(syncCryptoProvider),
      server: ref.watch(syncServerProvider),
      discovery: ref.watch(discoveryServiceProvider),
      pairing: ref.watch(pairingServiceProvider),
      registry: ref.watch(syncSessionRegistryProvider),
      client: ref.watch(syncHttpClientProvider),
      state: ref.watch(syncStateRepositoryProvider),
      settings: ref.watch(settingsRepositoryProvider),
      collector: ref.watch(syncChangeCollectorProvider),
      engine: ref.watch(syncMergeEngineProvider),
      mapper: ref.watch(syncPayloadMapperProvider),
      serverPort: ref.watch(syncServerPortProvider),
      exchangeHandler: ref.watch(syncExchangeHandlerProvider),
    ),
  ),
  syncRepositoryProvider.overrideWith(
    (ref) => SyncRepositoryImpl(
      sync: ref.watch(syncServiceProvider),
      discovery: ref.watch(discoveryServiceProvider),
    ),
  ),
  syncStateRepositoryProvider.overrideWith(
    (ref) => SyncStateRepositoryImpl(
      storage: PlainJsonStorage(fileName: 'sync_state.json'),
    ),
  ),
];

// ── Session-scoped data invalidation ───────────────────────────────────────

void invalidateAllDataProviders(WidgetRef ref) {
  ref.invalidate(historyRepositoryProvider);
  ref.invalidate(passwordsRepositoryProvider);
  ref.invalidate(cardsRepositoryProvider);
  ref.invalidate(notesRepositoryProvider);
  ref.invalidate(identitiesRepositoryProvider);
  ref.invalidate(otpRepositoryProvider);
  ref.invalidate(vaultRepositoryProvider);
  ref.invalidate(syncRepositoryProvider);
  ref.invalidate(vaultRevisionProvider);
  ref.invalidate(syncStateRepositoryProvider);
}
