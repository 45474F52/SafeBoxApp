import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/export_import/import_result.dart';

/// Импорт CSV. Best-effort: валидные строки импортируются, невалидные — в errors.
/// В History не пишет (addAll). Инвалидацию списков делает контроллер.
abstract interface class ImportService {
  /// [entityType] — TransferEntityType.* ('passwords', 'cards', ...).
  Future<ImportResult> importFromCsv({
    required List<int> fileBytes,
    required String entityType,
  });
}

final importServiceProvider = Provider<ImportService>(
  (ref) =>
      throw UnimplementedError('ImportService: нужен override в app/providers'),
);
