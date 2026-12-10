import 'dart:isolate';

import 'package:safebox/data/export_import/csv_table.dart';
import 'package:safebox/data/export_import/transfer_mappers.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:safebox/domain/export_import/import_result.dart';
import 'package:safebox/domain/export_import/import_service.dart';
import 'package:safebox/domain/export_import/transfer_entity_type.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/repositories/vault_item_repository.dart';

final class ImportServiceImpl implements ImportService {
  ImportServiceImpl({
    required PasswordsRepository passwords,
    required CardsRepository cards,
    required NotesRepository notes,
    required IdentitiesRepository identities,
    required OtpRepository otp,
  }) {
    _specs = {
      TransferEntityType.passwords: _CsvSpec(
        keywords: PasswordCsvMapper.columnKeywords,
        requiredAll: PasswordCsvMapper.requiredAll,
        requiredAny: PasswordCsvMapper.requiredAny,
        fromRow: PasswordCsvMapper.fromRow,
        save: _saver(passwords),
      ),
      TransferEntityType.cards: _CsvSpec(
        keywords: CardCsvMapper.columnKeywords,
        requiredAll: CardCsvMapper.requiredAll,
        requiredAny: CardCsvMapper.requiredAny,
        fromRow: CardCsvMapper.fromRow,
        save: _saver(cards),
      ),
      TransferEntityType.notes: _CsvSpec(
        keywords: NoteCsvMapper.columnKeywords,
        requiredAll: NoteCsvMapper.requiredAll,
        requiredAny: NoteCsvMapper.requiredAny,
        fromRow: NoteCsvMapper.fromRow,
        save: _saver(notes),
      ),
      TransferEntityType.identities: _CsvSpec(
        keywords: IdentityCsvMapper.columnKeywords,
        requiredAll: IdentityCsvMapper.requiredAll,
        requiredAny: IdentityCsvMapper.requiredAny,
        fromRow: IdentityCsvMapper.fromRow,
        save: _saver(identities),
      ),
      TransferEntityType.otp: _CsvSpec(
        keywords: OtpCsvMapper.columnKeywords,
        requiredAll: OtpCsvMapper.requiredAll,
        requiredAny: OtpCsvMapper.requiredAny,
        fromRow: OtpCsvMapper.fromRow,
        save: _saver(otp),
      ),
    };
  }

  static const _isolateRowThreshold = 500;

  late final Map<String, _CsvSpec> _specs;

  @override
  Future<ImportResult> importFromCsv({
    required List<int> fileBytes,
    required String entityType,
  }) async {
    final spec = _specs[entityType];
    if (spec == null) {
      throw ArgumentError.value(
        entityType,
        'entityType',
        'unknown entity type',
      );
    }

    final keywords = spec.keywords;
    final requiredAll = spec.requiredAll;
    final requiredAny = spec.requiredAny;
    final parsed = csvLineCount(fileBytes) > _isolateRowThreshold
        ? await Isolate.run(
            () => parseCsvTable(
              fileBytes,
              columnKeywords: keywords,
              requiredAll: requiredAll,
              requiredAny: requiredAny,
            ),
          )
        : await parseCsvTable(
            fileBytes,
            columnKeywords: keywords,
            requiredAll: requiredAll,
            requiredAny: requiredAny,
          );

    if (parsed.headerError != null) {
      return ImportResult(
        total: parsed.dataRowCount,
        imported: 0,
        skipped: parsed.dataRowCount,
        errors: [parsed.headerError!],
      );
    }

    final items = <VaultItem>[];
    final errors = <String>[];
    for (var i = 0; i < parsed.rows.length; i++) {
      try {
        items.add(spec.fromRow(parsed.rows[i]));
      } on FormatException catch (e) {
        errors.add('Row ${i + 2}: ${e.message}'); // строка 1 — заголовок
      }
    }

    if (items.isNotEmpty) await spec.save(items); // addAll — без истории
    return ImportResult(
      total: parsed.dataRowCount,
      imported: items.length,
      skipped: parsed.dataRowCount - items.length,
      errors: errors,
    );
  }

  Future<void> Function(List<VaultItem>) _saver<T extends VaultItem>(
    VaultItemRepository<T> repository,
  ) =>
      (items) => repository.addAll(items.cast<T>());
}

final class _CsvSpec {
  const _CsvSpec({
    required this.keywords,
    required this.requiredAll,
    required this.requiredAny,
    required this.fromRow,
    required this.save,
  });

  final Map<String, List<String>> keywords;
  final List<String> requiredAll;
  final List<String> requiredAny;
  final VaultItem Function(Map<String, String> row) fromRow;
  final Future<void> Function(List<VaultItem> items) save;
}
