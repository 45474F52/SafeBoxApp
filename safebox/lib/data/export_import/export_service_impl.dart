import 'dart:convert';
import 'dart:typed_data';

import 'package:safebox/core/services/file_save_service.dart';
import 'package:safebox/data/export_import/transfer_mappers.dart';
import 'package:safebox/core/utils/csv_codec.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/export_import/export_service.dart';
import 'package:safebox/domain/export_import/transfer_entity_type.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';

final class ExportServiceImpl implements ExportService {
  ExportServiceImpl({
    required FileSaveService fileSaver,
    required PasswordsRepository passwords,
    required CardsRepository cards,
    required NotesRepository notes,
    required IdentitiesRepository identities,
    required OtpRepository otp,
  }) : _fileSaver = fileSaver,
       _passwords = passwords,
       _cards = cards,
       _notes = notes,
       _identities = identities,
       _otp = otp;

  final FileSaveService _fileSaver;
  final PasswordsRepository _passwords;
  final CardsRepository _cards;
  final NotesRepository _notes;
  final IdentitiesRepository _identities;
  final OtpRepository _otp;

  @override
  Future<bool> exportToCsv({
    required List<Map<String, dynamic>> rows,
    required List<String> headers,
    required String fileName,
    String fieldDelimiter = ',',
    bool withBom = true,
  }) async {
    final csv = CsvCodec.encode(
      header: headers,
      rows: [
        for (final row in rows)
          [for (final h in headers) row[h]?.toString() ?? ''],
      ],
      fieldDelimiter: fieldDelimiter,
      withBom: withBom,
    );
    final bytes = Uint8List.fromList(utf8.encode(csv));
    try {
      return await _fileSaver.saveFile(
        suggestedName: fileName,
        extension: 'csv',
        bytes: bytes,
      );
    } finally {
      bytes.fillRange(0, bytes.length, 0);
    }
  }

  @override
  Future<({int exported, bool saved})> exportEntityCsv(
    VaultEntityType entityType, {
    String fieldDelimiter = ',',
    bool withBom = true,
  }) async {
    final tagSeparator = fieldDelimiter.contains(';') ? ',' : ';';

    final (headers, rows, kind) = switch (entityType) {
      VaultEntityType.password => (
        PasswordCsvMapper.headers,
        (await _passwords.getAll())
            .map((e) => PasswordCsvMapper.toRow(e, tagSeparator))
            .toList(),
        TransferEntityType.passwords,
      ),
      VaultEntityType.card => (
        CardCsvMapper.headers,
        (await _cards.getAll())
            .map((e) => CardCsvMapper.toRow(e, tagSeparator))
            .toList(),
        TransferEntityType.cards,
      ),
      VaultEntityType.note => (
        NoteCsvMapper.headers,
        (await _notes.getAll())
            .map((e) => NoteCsvMapper.toRow(e, tagSeparator))
            .toList(),
        TransferEntityType.notes,
      ),
      VaultEntityType.identity => (
        IdentityCsvMapper.headers,
        (await _identities.getAll())
            .map((e) => IdentityCsvMapper.toRow(e, tagSeparator))
            .toList(),
        TransferEntityType.identities,
      ),
      VaultEntityType.otp => (
        OtpCsvMapper.headers,
        (await _otp.getAll())
            .map((e) => OtpCsvMapper.toRow(e, tagSeparator))
            .toList(),
        TransferEntityType.otp,
      ),
    };
    if (rows.isEmpty) return (exported: 0, saved: false);
    final saved = await exportToCsv(
      rows: rows,
      headers: headers,
      fileName: _fileName(kind),
      fieldDelimiter: fieldDelimiter,
      withBom: withBom,
    );
    return (exported: rows.length, saved: saved);
  }

  String _fileName(String kind) {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'safebox-$kind-${now.year}${two(now.month)}${two(now.day)}'
        '-${two(now.hour)}${two(now.minute)}';
  }
}
