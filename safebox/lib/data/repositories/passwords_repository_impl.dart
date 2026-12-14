import 'package:safebox/data/mappers/password_item_dto.dart';
import 'package:safebox/data/repositories/vault_item_repository_base.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';

final class PasswordsRepositoryImpl
    extends VaultItemRepositoryBase<PasswordItem>
    implements PasswordsRepository {
  PasswordsRepositoryImpl({
    required super.storage,
    required super.history,
    super.onMutated,
  });

  @override
  VaultEntityType get entityType => VaultEntityType.password;

  @override
  PasswordItem fromJson(Map<String, dynamic> json) =>
      PasswordItemMapper.toEntity(PasswordItemDto.fromJson(json));

  @override
  Map<String, dynamic> toJson(PasswordItem item) =>
      PasswordItemMapper.fromEntity(item).toJson();

  @override
  HistorySnapshot snapshotOf(PasswordItem item) =>
      HistorySnapshot.password(item);

  @override
  String titleOf(PasswordItem item) {
    if (item.title.isNotEmpty) return item.title;
    if (item.login.isNotEmpty) return item.login;
    if (item.url.isNotEmpty) return item.url;
    return item.id;
  }

  @override
  PasswordItem stampUpdated(PasswordItem item, DateTime now) =>
      item.copyWith(updatedAt: now);

  @override
  PasswordItem stampDeleted(PasswordItem item, DateTime now) =>
      item.copyWith(deletedAt: now, updatedAt: now);

  @override
  PasswordItem stampRestored(PasswordItem item, DateTime now) =>
      item.copyWith(deletedAt: null, updatedAt: now);
}
