import 'dart:typed_data';

import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:safebox/domain/export_import/encrypted_archive_reader.dart';
import 'package:safebox/domain/export_import/import_result.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/repositories/vault_item_repository.dart';

typedef ArchiveImportOutcome = ({
  ImportResult result,
  Set<VaultEntityType> changed,
  bool typeMismatch,
});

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

/// Аддитивный импорт одного типа. Дубликаты id (включая корзину) пропускаются.
final class ImportFromEncryptedArchive {
  const ImportFromEncryptedArchive({
    required EncryptedArchiveReader reader,
    required PasswordsRepository passwords,
    required CardsRepository cards,
    required NotesRepository notes,
    required IdentitiesRepository identities,
    required OtpRepository otp,
  }) : _reader = reader,
       _passwords = passwords,
       _cards = cards,
       _notes = notes,
       _identities = identities,
       _otp = otp;

  final EncryptedArchiveReader _reader;
  final PasswordsRepository _passwords;
  final CardsRepository _cards;
  final NotesRepository _notes;
  final IdentitiesRepository _identities;
  final OtpRepository _otp;

  Future<ArchiveImportOutcome> call({
    required Uint8List bytes,
    required String password,
    required VaultEntityType entityType,
  }) async {
    final read = await _reader.read(bytes: bytes, password: password);

    if (read.entityType != entityType) {
      return (
        result: ImportResult(
          total: read.total,
          imported: 0,
          skipped: read.total,
          errors: const [],
        ),
        changed: const <VaultEntityType>{},
        typeMismatch: true,
      );
    }

    final errors = [...read.errors];
    final changed = <VaultEntityType>{};
    final imported = switch (entityType) {
      VaultEntityType.password => await _add(
        _passwords,
        read.items.cast<PasswordItem>(),
        entityType,
        'passwords',
        errors,
        changed,
      ),
      VaultEntityType.card => await _add(
        _cards,
        read.items.cast<BankCard>(),
        entityType,
        'cards',
        errors,
        changed,
      ),
      VaultEntityType.note => await _add(
        _notes,
        read.items.cast<SecureNote>(),
        entityType,
        'notes',
        errors,
        changed,
      ),
      VaultEntityType.identity => await _add(
        _identities,
        read.items.cast<Identity>(),
        entityType,
        'identities',
        errors,
        changed,
      ),
      VaultEntityType.otp => await _add(
        _otp,
        read.items.cast<OtpAccount>(),
        entityType,
        'otp',
        errors,
        changed,
      ),
    };

    return (
      result: ImportResult(
        total: read.total,
        imported: imported,
        skipped: read.total - imported,
        errors: errors,
      ),
      changed: changed,
      typeMismatch: false,
    );
  }

  Future<int> _add<T extends VaultItem>(
    VaultItemRepository<T> repository,
    List<T> items,
    VaultEntityType type,
    String section,
    List<String> errors,
    Set<VaultEntityType> changed,
  ) async {
    if (items.isEmpty) return 0;
    final known = {
      for (final item in await repository.getAll()) item.id,
      for (final item in await repository.getDeleted()) item.id,
    };
    final fresh = <T>[];
    for (final item in items) {
      if (known.add(item.id)) {
        fresh.add(item);
      } else {
        errors.add('$section: duplicate id skipped');
      }
    }
    if (fresh.isEmpty) return 0;
    await repository.addAll(fresh); // без истории
    changed.add(type);
    return fresh.length;
  }
}
