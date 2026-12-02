import 'package:safebox/data/mappers/identity_dto.dart';
import 'package:safebox/data/repositories/vault_item_repository_base.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';

final class IdentitiesRepositoryImpl extends VaultItemRepositoryBase<Identity>
    implements IdentitiesRepository {
  IdentitiesRepositoryImpl({required super.storage, required super.history});

  @override
  VaultEntityType get entityType => VaultEntityType.identity;

  @override
  Identity fromJson(Map<String, dynamic> json) =>
      IdentityMapper.toEntity(IdentityDto.fromJson(json));

  @override
  Map<String, dynamic> toJson(Identity item) =>
      IdentityMapper.fromEntity(item).toJson();

  @override
  HistorySnapshot snapshotOf(Identity item) => HistorySnapshot.identity(item);

  @override
  String titleOf(Identity item) {
    final name = [
      item.lastName,
      item.firstName,
      item.middleName,
    ].where((s) => s.isNotEmpty).join(' ');

    if (name.isNotEmpty) return name;
    if (item.email.isNotEmpty) return item.email;
    return item.id;
  }

  @override
  Identity stampUpdated(Identity item, DateTime now) =>
      item.copyWith(updatedAt: now);

  @override
  Identity stampDeleted(Identity item, DateTime now) =>
      item.copyWith(deletedAt: now, updatedAt: now);

  @override
  Identity stampRestored(Identity item, DateTime now) =>
      item.copyWith(deletedAt: null, updatedAt: now);
}