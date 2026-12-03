import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/services/file_save_service.dart';
import 'package:safebox/core/utils/csv_writer.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/session/vault_busy.dart';

typedef PasswordsExportOutcome = ({
  int exported,
  bool cancelled,
  String? errorKey,
});

/// Состояние — isExporting.
final passwordsExportControllerProvider =
    NotifierProvider<PasswordsExportController, bool>(
      PasswordsExportController.new,
    );

final class PasswordsExportController extends Notifier<bool> {
  static const _header = ['title', 'login', 'password', 'url', 'notes', 'tags'];

  @override
  bool build() => false;

  Future<PasswordsExportOutcome> exportCsv({
    required String tagSeparator,
    required bool withBom,
  }) async {
    if (state) return (exported: 0, cancelled: true, errorKey: null);
    state = true;
    // Системный диалог уводит приложение в фон — авто-lock не должен стрелять.
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    Uint8List? bytes;
    try {
      final items = (await ref.read(passwordsRepositoryProvider).getAll())
          .where((item) => item.deletedAt == null)
          .toList(growable: false);
      if (items.isEmpty) {
        return (exported: 0, cancelled: false, errorKey: 'exportEmpty');
      }

      final csv = CsvWriter.encode(
        header: _header,
        rows: [
          for (final item in items)
            [
              item.title,
              item.login,
              item.password.value,
              item.url,
              item.notes?.value ?? '',
              item.tags.join(tagSeparator),
            ],
        ],
        withBom: withBom,
      );
      bytes = Uint8List.fromList(utf8.encode(csv));

      final saved = await ref
          .read(fileSaveServiceProvider)
          .saveFile(suggestedName: _fileName(), extension: 'csv', bytes: bytes);
      if (!saved) return (exported: 0, cancelled: true, errorKey: null);
      return (exported: items.length, cancelled: false, errorKey: null);
    } catch (e) {
      AppLogger.error('CSV export failed (${e.runtimeType})');
      return (exported: 0, cancelled: false, errorKey: 'exportFailed');
    } finally {
      bytes?.fillRange(0, bytes.length, 0); // plaintext-буфер не оставляем
      busy.end();
      state = false;
    }
  }

  String _fileName() {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'safebox-passwords-${now.year}${two(now.month)}${two(now.day)}'
        '-${two(now.hour)}${two(now.minute)}.csv';
  }
}
