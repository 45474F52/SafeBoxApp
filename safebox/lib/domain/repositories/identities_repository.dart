import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/domain/repositories/vault_item_repository.dart';

abstract interface class IdentitiesRepository
    implements VaultItemRepository<Identity> {}

final identitiesRepositoryProvider = Provider<IdentitiesRepository>(
  (ref) => throw UnimplementedError(
    'IdentitiesRepository: нужен override в app/providers',
  ),
);
