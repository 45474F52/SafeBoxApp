import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/domain/repositories/vault_item_repository.dart';

abstract interface class NotesRepository
    implements VaultItemRepository<SecureNote> {}

final notesRepositoryProvider = Provider<NotesRepository>(
  (ref) => throw UnimplementedError(
    'NotesRepository: нужен override в app/providers',
  ),
);
