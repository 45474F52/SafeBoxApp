import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/domain/usecases/export_to_encrypted_archive.dart';
import 'package:safebox/domain/usecases/generate_recovery_kit.dart';
import 'package:safebox/domain/usecases/import_from_encrypted_archive.dart';
import 'package:safebox/domain/usecases/import_passwords.dart';
import 'package:safebox/domain/usecases/restore_from_mnemonic.dart';
import 'package:safebox/domain/usecases/restore_from_shares.dart';

final generateRecoveryKitProvider = Provider<GenerateRecoveryKit>(
  (ref) => GenerateRecoveryKit(ref.watch(recoveryCryptoProvider)),
);

final restoreFromMnemonicProvider = Provider<RestoreFromMnemonic>(
  (ref) => RestoreFromMnemonic(
    ref.watch(recoveryCryptoProvider),
    ref.watch(auditLogRepositoryProvider),
  ),
);

final restoreFromSharesProvider = Provider<RestoreFromShares>(
  (ref) => RestoreFromShares(
    ref.watch(recoveryCryptoProvider),
    ref.watch(masterKeyServiceProvider),
    ref.watch(auditLogRepositoryProvider),
  ),
);

final importPasswordsUseCaseProvider = Provider<ImportPasswords>(
  (ref) => ImportPasswords(ref.watch(importServiceProvider)),
);

final exportToEncryptedArchiveProvider = Provider<ExportToEncryptedArchive>(
  (ref) => ExportToEncryptedArchive(
    writer: ref.watch(encryptedArchiveWriterProvider),
    audit: ref.watch(auditLogRepositoryProvider),
  ),
);

final importFromEncryptedArchiveProvider = Provider<ImportFromEncryptedArchive>(
  (ref) => ImportFromEncryptedArchive(
    reader: ref.watch(encryptedArchiveReaderProvider),
    passwords: ref.watch(passwordsRepositoryProvider),
    cards: ref.watch(cardsRepositoryProvider),
    notes: ref.watch(notesRepositoryProvider),
    identities: ref.watch(identitiesRepositoryProvider),
    otp: ref.watch(otpRepositoryProvider),
  ),
);
