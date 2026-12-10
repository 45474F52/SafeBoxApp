import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

/// Экспорт vault-данных в CSV.
/// true/saved — файл сохранён, false — пользователь отменил save-диалог.
/// Бросает StorageException при сбое записи.
abstract interface class ExportService {
  Future<bool> exportToCsv({
    required List<Map<String, dynamic>> rows,
    required List<String> headers,
    required String fileName,
    String fieldDelimiter = ',',
    bool withBom = true,
  });

  /// Экспорт одной сущности. [exported] — число строк (0 = пусто, файл не пишется).
  Future<({int exported, bool saved})> exportEntityCsv(
    VaultEntityType entityType, {
    String fieldDelimiter = ',',
    bool withBom = true,
  });
}

final exportServiceProvider = Provider<ExportService>(
  (ref) =>
      throw UnimplementedError('ExportService: нужен override в app/providers'),
);
