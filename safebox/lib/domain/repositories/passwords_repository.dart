import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/repositories/vault_item_repository.dart';

abstract interface class PasswordsRepository
    implements VaultItemRepository<PasswordItem> {}
