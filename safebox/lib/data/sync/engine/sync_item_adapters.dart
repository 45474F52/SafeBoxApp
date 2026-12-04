import 'package:safebox/data/mappers/bank_card_dto.dart';
import 'package:safebox/data/mappers/identity_dto.dart';
import 'package:safebox/data/mappers/otp_account_dto.dart';
import 'package:safebox/data/mappers/password_item_dto.dart';
import 'package:safebox/data/mappers/secure_note_dto.dart';
import 'package:safebox/data/sync/engine/sync_item_adapter.dart';
import 'package:safebox/data/sync/repositories/sync_aware_repositories.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

abstract final class SyncItemAdapters {
  static Map<VaultEntityType, SyncItemAdapter> build({
    required SyncAwarePasswordsRepository passwords,
    required SyncAwareCardsRepository cards,
    required SyncAwareNotesRepository notes,
    required SyncAwareIdentitiesRepository identities,
    required SyncAwareOtpRepository otp,
  }) => {
    VaultEntityType.password: SyncItemAdapter.of(
      type: VaultEntityType.password,
      repository: passwords,
      decode: (json) =>
          PasswordItemMapper.toEntity(PasswordItemDto.fromJson(json)),
      encode: (item) => PasswordItemMapper.fromEntity(item).toJson(),
      withClock: (item, clock) => item.copyWith(vectorClock: clock),
      snapshotOf: HistorySnapshot.password,
      titleOf: (item) => item.title.isNotEmpty
          ? item.title
          : (item.login.isNotEmpty ? item.login : item.id),
    ),
    VaultEntityType.card: SyncItemAdapter.of(
      type: VaultEntityType.card,
      repository: cards,
      decode: (json) => BankCardMapper.toEntity(BankCardDto.fromJson(json)),
      encode: (item) => BankCardMapper.fromEntity(item).toJson(),
      withClock: (item, clock) => item.copyWith(vectorClock: clock),
      snapshotOf: HistorySnapshot.card,
      titleOf: (item) => item.bank.isNotEmpty
          ? item.bank
          : (item.holderName.isNotEmpty ? item.holderName : item.id),
    ),
    VaultEntityType.note: SyncItemAdapter.of(
      type: VaultEntityType.note,
      repository: notes,
      decode: (json) => SecureNoteMapper.toEntity(SecureNoteDto.fromJson(json)),
      encode: (item) => SecureNoteMapper.fromEntity(item).toJson(),
      withClock: (item, clock) => item.copyWith(vectorClock: clock),
      snapshotOf: HistorySnapshot.note,
      titleOf: (item) => item.title.isNotEmpty ? item.title : item.id,
    ),
    VaultEntityType.identity: SyncItemAdapter.of(
      type: VaultEntityType.identity,
      repository: identities,
      decode: (json) => IdentityMapper.toEntity(IdentityDto.fromJson(json)),
      encode: (item) => IdentityMapper.fromEntity(item).toJson(),
      withClock: (item, clock) => item.copyWith(vectorClock: clock),
      snapshotOf: HistorySnapshot.identity,
      titleOf: (item) {
        final name = [
          item.lastName,
          item.firstName,
          item.middleName,
        ].where((s) => s.isNotEmpty).join(' ');
        return name.isNotEmpty ? name : item.id;
      },
    ),
    VaultEntityType.otp: SyncItemAdapter.of(
      type: VaultEntityType.otp,
      repository: otp,
      decode: (json) => OtpAccountMapper.toEntity(OtpAccountDto.fromJson(json)),
      encode: (item) => OtpAccountMapper.fromEntity(item).toJson(),
      withClock: (item, clock) => item.copyWith(vectorClock: clock),
      snapshotOf: HistorySnapshot.otp,
      titleOf: (item) => item.issuer.isNotEmpty
          ? item.issuer
          : (item.account.isNotEmpty ? item.account : item.id),
    ),
  };
}
