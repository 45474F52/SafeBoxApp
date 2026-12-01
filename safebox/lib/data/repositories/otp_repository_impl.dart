import 'package:safebox/data/mappers/otp_account_dto.dart';
import 'package:safebox/data/repositories/vault_item_repository_base.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';

final class OtpRepositoryImpl extends VaultItemRepositoryBase<OtpAccount>
    implements OtpRepository {
  OtpRepositoryImpl({required super.storage, required super.history});

  @override
  VaultEntityType get entityType => VaultEntityType.otp;

  @override
  OtpAccount fromJson(Map<String, dynamic> json) =>
      OtpAccountMapper.toEntity(OtpAccountDto.fromJson(json));

  @override
  Map<String, dynamic> toJson(OtpAccount item) =>
      OtpAccountMapper.fromEntity(item).toJson();

  @override
  HistorySnapshot snapshotOf(OtpAccount item) => HistorySnapshot.otp(item);

  @override
  String titleOf(OtpAccount item) {
    if (item.issuer.isNotEmpty) return item.issuer;
    if (item.account.isNotEmpty) return item.account;
    return '';
  }

  @override
  OtpAccount stampUpdated(OtpAccount item, DateTime now) =>
      item.copyWith(updatedAt: now);

  @override
  OtpAccount stampDeleted(OtpAccount item, DateTime now) =>
      item.copyWith(deletedAt: now, updatedAt: now);

  @override
  OtpAccount stampRestored(OtpAccount item, DateTime now) =>
      item.copyWith(deletedAt: null, updatedAt: now);
}
