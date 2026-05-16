import 'package:safebox/models/database/bank_card.dart';
import 'package:safebox/services/storage/repository_base.dart';

final class BankCardsRepository extends RepositoryBase<BankCard> {
  BankCardsRepository({required super.storage, required super.history});
}