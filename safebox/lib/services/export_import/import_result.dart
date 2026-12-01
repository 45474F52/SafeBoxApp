import 'package:safebox/domain/entities/password_item.dart';

class ImportResult {
  final List<PasswordItem> items;
  final String message;

  const ImportResult(this.items, this.message);
}
