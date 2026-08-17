import 'package:safebox/domain/vault/entities/password_item.dart';
import 'package:safebox/services/export_import/import_status.dart';

final class ImportItem {
  final PasswordItem item;
  ImportStatus status;
  String? error;

  ImportItem({required this.item, this.status = ImportStatus.waiting, this.error});
}