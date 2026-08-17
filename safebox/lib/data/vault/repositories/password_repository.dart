import 'package:safebox/domain/vault/entities/password_item.dart';
import 'package:safebox/data/vault/repositories/repository_base.dart';

final class PasswordsRepository extends RepositoryBase<PasswordItem> {
  PasswordsRepository({required super.storage, required super.history});
}