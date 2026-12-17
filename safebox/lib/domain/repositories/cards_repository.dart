import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/repositories/vault_item_repository.dart';

abstract interface class CardsRepository
    implements VaultItemRepository<BankCard> {}
