import 'package:safebox/data/mappers/secure_note_dto.dart';
import 'package:safebox/data/repositories/vault_item_repository_base.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';

final class NotesRepositoryImpl extends VaultItemRepositoryBase<SecureNote>
    implements NotesRepository {
  NotesRepositoryImpl({required super.storage, required super.history});

  @override
  VaultEntityType get entityType => VaultEntityType.note;

  @override
  SecureNote fromJson(Map<String, dynamic> json) =>
      SecureNoteMapper.toEntity(SecureNoteDto.fromJson(json));

  @override
  Map<String, dynamic> toJson(SecureNote item) =>
      SecureNoteMapper.fromEntity(item).toJson();

  @override
  HistorySnapshot snapshotOf(SecureNote item) => HistorySnapshot.note(item);

  @override
  String titleOf(SecureNote item) =>
      item.title.isNotEmpty ? item.title : item.id;

  @override
  SecureNote stampUpdated(SecureNote item, DateTime now) =>
      item.copyWith(updatedAt: now);

  @override
  SecureNote stampDeleted(SecureNote item, DateTime now) =>
      item.copyWith(deletedAt: now, updatedAt: now);

  @override
  SecureNote stampRestored(SecureNote item, DateTime now) =>
      item.copyWith(deletedAt: null, updatedAt: now);
}