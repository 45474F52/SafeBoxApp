import 'package:safebox/data/mappers/bank_card_dto.dart';
import 'package:safebox/data/repositories/vault_item_repository_base.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';

final class CardsRepositoryImpl extends VaultItemRepositoryBase<BankCard>
    implements CardsRepository {
  CardsRepositoryImpl({required super.storage, required super.history});

  @override
  VaultEntityType get entityType => VaultEntityType.card;

  @override
  BankCard fromJson(Map<String, dynamic> json) =>
      BankCardMapper.toEntity(BankCardDto.fromJson(json));

  @override
  Map<String, dynamic> toJson(BankCard item) =>
      BankCardMapper.fromEntity(item).toJson();

  @override
  HistorySnapshot snapshotOf(BankCard item) => HistorySnapshot.card(item);

  @override
  String titleOf(BankCard item) {
    if (item.bank.isNotEmpty) return item.bank;
    if (item.holderName.isNotEmpty) return item.holderName;
    return item.id;
  }

  @override
  BankCard stampUpdated(BankCard item, DateTime now) =>
      item.copyWith(updatedAt: now);

  @override
  BankCard stampDeleted(BankCard item, DateTime now) =>
      item.copyWith(deletedAt: now, updatedAt: now);

  @override
  BankCard stampRestored(BankCard item, DateTime now) =>
      item.copyWith(deletedAt: null, updatedAt: now);
}
