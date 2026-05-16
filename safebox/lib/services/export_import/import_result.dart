import 'package:safebox/models/database/password_item.dart';

class ImportResult {
  final List<PasswordItem> items;
  final String message;

  const ImportResult(this.items, this.message);
}
