import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/repositories/vault_item_repository.dart';

abstract interface class CardsRepository
    implements VaultItemRepository<BankCard> {}

final cardsRepositoryProvider = Provider<CardsRepository>(
  (ref) => throw UnimplementedError(
    'CardsRepository: нужен override в app/providers',
  ),
);
