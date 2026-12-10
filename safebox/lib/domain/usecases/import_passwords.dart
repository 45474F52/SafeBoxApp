import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/export_import/import_result.dart';
import 'package:safebox/domain/export_import/import_service.dart';
import 'package:safebox/domain/export_import/transfer_entity_type.dart';

export 'package:safebox/domain/export_import/import_result.dart'
    show ImportResult;

final importPasswordsUseCaseProvider = Provider<ImportPasswords>(
  (ref) => ImportPasswords(ref.watch(importServiceProvider)),
);

final class ImportPasswords {
  const ImportPasswords(this._importService);

  final ImportService _importService;

  Future<ImportResult> call(List<int> fileBytes) =>
      _importService.importFromCsv(
        fileBytes: fileBytes,
        entityType: TransferEntityType.passwords,
      );
}
