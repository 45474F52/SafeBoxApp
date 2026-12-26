import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/core/crypto/random_service.dart';
import 'package:safebox/core/crypto/recovery_crypto.dart';
import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/core/platform/screenshot_protection.dart';
import 'package:safebox/core/services/clipboard_service.dart';
import 'package:safebox/core/services/file_save_service.dart';
import 'package:safebox/core/utils/qr_image_decoder_port.dart';
import 'package:safebox/data/services/cloud_backup_service.dart';
import 'package:safebox/domain/autofill/cross_device_autofill_contracts.dart';
import 'package:safebox/domain/export_import/encrypted_archive_reader.dart';
import 'package:safebox/domain/export_import/encrypted_archive_writer.dart';
import 'package:safebox/domain/export_import/export_service.dart';
import 'package:safebox/domain/export_import/full_vault_backup_reader.dart';
import 'package:safebox/domain/export_import/full_vault_backup_writer.dart';
import 'package:safebox/domain/export_import/import_service.dart';
import 'package:safebox/domain/export_import/recovery_kit_pdf_writer.dart';
import 'package:safebox/domain/export_import/settings_backup.dart';
import 'package:safebox/domain/repositories/app_reset_repository.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';
import 'package:safebox/domain/repositories/history_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/paired_devices_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox/domain/repositories/share_repository.dart';
import 'package:safebox/domain/repositories/sync_repository.dart';
import 'package:safebox/domain/repositories/sync_state_repository.dart';
import 'package:safebox/domain/repositories/vault_repository.dart';
import 'package:safebox/domain/scanner/qr_decoder.dart';
import 'package:safebox/domain/scanner/qr_payload_classifier.dart';
import 'package:safebox/domain/security/hibp_checker.dart';
import 'package:safebox/domain/sync/discovery_service.dart';
import 'package:safebox/domain/sync/pairing_service.dart';
import 'package:safebox/domain/sync/sync_service.dart';
import 'package:safebox/domain/vault/vault_integrity_service.dart';

final appSupportDirProvider = Provider<Directory>(
  (ref) => throw UnimplementedError(
    'appSupportDirProvider must be overridden in main',
  ),
);

// ── Crypto ──────────────────────────────────────────────────────────────────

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

// ── Session ──────────────────────────────────────────────────────────────────

final sessionMasterKeyProvider = Provider<MasterKeyService>(
  (ref) => throw UnimplementedError(
    'MasterKeyService: override is needed in app/providers',
  ),
);

// ── Repositories ─────────────────────────────────────────────────────────────

final appResetRepositoryProvider = Provider<AppResetRepository>(
  (ref) => throw UnimplementedError(
    'AppResetRepository: override is needed in app/providers',
  ),
);

final auditLogRepositoryProvider = Provider<AuditLogRepository>(
  (ref) => throw UnimplementedError('auditLogRepositoryProvider'),
);

final biometricsRepositoryProvider = Provider<BiometricsRepository>(
  (ref) => throw UnimplementedError(
    'BiometricsRepository: override is needed in app/providers',
  ),
);

final cardsRepositoryProvider = Provider<CardsRepository>(
  (ref) => throw UnimplementedError(
    'CardsRepository: override is needed in app/providers',
  ),
);

final emergencyAccessRepositoryProvider = Provider<EmergencyAccessRepository>(
  (ref) =>
      throw UnimplementedError('EmergencyAccessRepository binding is missing'),
);

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => throw UnimplementedError(
    'HistoryRepository: override is needed in app/providers',
  ),
);

final identitiesRepositoryProvider = Provider<IdentitiesRepository>(
  (ref) => throw UnimplementedError(
    'IdentitiesRepository: override is needed in app/providers',
  ),
);

final notesRepositoryProvider = Provider<NotesRepository>(
  (ref) => throw UnimplementedError(
    'NotesRepository: override is needed in app/providers',
  ),
);

final otpRepositoryProvider = Provider<OtpRepository>(
  (ref) => throw UnimplementedError(
    'OtpRepository: override is needed in app/providers',
  ),
);

final pairedDevicesRepositoryProvider = Provider<PairedDevicesRepository>(
  (ref) => throw UnimplementedError(
    'PairedDevicesRepository: override is needed in app/providers',
  ),
);

final passwordsRepositoryProvider = Provider<PasswordsRepository>(
  (ref) => throw UnimplementedError(
    'PasswordsRepository: override is needed in app/providers',
  ),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError(
    'SettingsRepository: override is needed in app/providers',
  ),
);

final shareRepositoryProvider = Provider<ShareRepository>(
  (ref) => throw UnimplementedError(),
);

final syncRepositoryProvider = Provider<SyncRepository>(
  (ref) => throw UnimplementedError(
    'SyncRepository: override is needed in app/providers',
  ),
);

final syncStateRepositoryProvider = Provider<SyncStateRepository>(
  (ref) => throw UnimplementedError(
    'SyncStateRepository: override is needed in app/providers',
  ),
);

final vaultRepositoryProvider = Provider<VaultRepository>(
  (ref) => throw UnimplementedError(
    'VaultRepository: override is needed in app/providers',
  ),
);

// ── Services ─────────────────────────────────────────────────────────────────

final fileSaveServiceProvider = Provider<FileSaveService>(
  (ref) => throw UnimplementedError(
    'FileSaveService: override is needed in app/providers',
  ),
);

final clipboardServiceProvider = Provider<ClipboardService>(
  (ref) => throw UnimplementedError(
    'ClipboardService: override is needed in app/providers',
  ),
);

final screenshotProtectionProvider = Provider<ScreenshotProtection>(
  (ref) => throw UnimplementedError('screenshotProtectionProvider'),
);

final qrImageDecoderPortProvider = Provider<QrImageDecoderPort>(
  (ref) => throw UnimplementedError(
    'QrImageDecoderPort: override is needed in app/providers',
  ),
);

final vaultIntegrityServiceProvider = Provider<VaultIntegrityService>(
  (ref) => throw UnimplementedError(
    'VaultIntegrityService: override is needed in app/providers',
  ),
);

// ── Autofill ────────────────────────────────────────────────────────────────

/// Cross-device fallback поверх существующего sync-транспорта.
final crossDeviceAutofillLookupProvider = Provider<CrossDeviceAutofillLookup>(
  (ref) => throw UnimplementedError(
    'CrossDeviceAutofillLookup: override is needed in app/providers',
  ),
);

// ── Export / Import ─────────────────────────────────────────────────────────

final exportServiceProvider = Provider<ExportService>(
  (ref) => throw UnimplementedError(
    'ExportService: override is needed in app/providers',
  ),
);

final importServiceProvider = Provider<ImportService>(
  (ref) => throw UnimplementedError(
    'ImportService: override is needed in app/providers',
  ),
);

final encryptedArchiveReaderProvider = Provider<EncryptedArchiveReader>(
  (ref) => throw UnimplementedError(
    'EncryptedArchiveReader: override is needed in app/providers',
  ),
);

final encryptedArchiveWriterProvider = Provider<EncryptedArchiveWriter>(
  (ref) => throw UnimplementedError(
    'EncryptedArchiveWriter: override is needed in app/providers',
  ),
);

final settingsBackupServiceProvider = Provider<SettingsBackupService>(
  (ref) => throw UnimplementedError('settingsBackupServiceProvider'),
);

final recoveryKitPdfWriterProvider = Provider<RecoveryKitPdfWriter>(
  (ref) => throw UnimplementedError(
    'RecoveryKitPdfWriter: override is needed in app/providers',
  ),
);

// ── Cloud Backup ────────────────────────────────────────────────────────────

final fullVaultBackupWriterProvider = Provider<FullVaultBackupWriter>(
  (ref) => throw UnimplementedError(
    'FullVaultBackupWriter: override is needed in app/providers',
  ),
);

final fullVaultBackupReaderProvider = Provider<FullVaultBackupReader>(
  (ref) => throw UnimplementedError(
    'FullVaultBackupReader: override is needed in app/providers',
  ),
);

final cloudBackupServiceProvider = Provider<CloudBackupService>(
  (ref) => throw UnimplementedError(
    'CloudBackupService: override is needed in app/providers',
  ),
);

// ── Security / Scanner ──────────────────────────────────────────────────────

final hibpCheckerProvider = Provider<HibpChecker>(
  (ref) => throw UnimplementedError(
    'HibpChecker: override is needed in app/providers',
  ),
);

final qrDecoderProvider = Provider<QrDecoder>(
  (ref) => throw UnimplementedError('bind QrDecoderImpl in app/providers'),
);

final qrPayloadClassifierProvider = Provider<QrPayloadClassifier>(
  (ref) =>
      throw UnimplementedError('bind QrPayloadClassifierImpl in app/providers'),
);

// ── Sync ────────────────────────────────────────────────────────────────────

final discoveryServiceProvider = Provider<DiscoveryService>(
  (ref) => throw UnimplementedError(
    'DiscoveryService: override is needed in app/providers',
  ),
);

final pairingServiceProvider = Provider<PairingService>(
  (ref) => throw UnimplementedError(
    'PairingService: override is needed in app/providers',
  ),
);

final syncServiceProvider = Provider<SyncService>(
  (ref) => throw UnimplementedError('SyncService: override is needed'),
);
