import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/repositories/vault_item_repository.dart';

/// Поиск/фильтрация/сортировка — в контроллере, не здесь.
abstract interface class PasswordsRepository
    implements VaultItemRepository<PasswordItem> {}

final passwordsRepositoryProvider = Provider<PasswordsRepository>(
  (ref) => throw UnimplementedError(
    'PasswordsRepository: нужен override в app/providers',
  ),
);
