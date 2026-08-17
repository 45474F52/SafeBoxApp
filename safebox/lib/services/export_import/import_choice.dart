import 'package:safebox/domain/vault/entities/password_item.dart';
import 'package:safebox/services/export_import/export_provider.dart';

final class ImportChoice {
  final ExportProvider provider;
  final bool removeFile;
  final List<PasswordItem> importedItems;

  const ImportChoice({
    required this.provider,
    required this.removeFile,
    required this.importedItems,
  });
}
