import 'package:safebox/domain/vault/entities/password_item.dart';

class ImportResult {
  final List<PasswordItem> items;
  final String message;

  const ImportResult(this.items, this.message);
}
