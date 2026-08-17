import 'package:safebox/domain/vault/entities/bank_card.dart';
import 'package:safebox/data/vault/repositories/repository_base.dart';

final class BankCardsRepository extends RepositoryBase<BankCard> {
  BankCardsRepository({required super.storage, required super.history});
}