import 'package:safebox/models/database/password_item.dart';
import 'package:safebox/services/storage/repository_base.dart';

final class PasswordsRepository extends RepositoryBase<PasswordItem> {
  PasswordsRepository({required super.storage, required super.history});
}