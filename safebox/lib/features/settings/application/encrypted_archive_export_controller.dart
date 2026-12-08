import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/export_archive_providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/services/file_save_service.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/domain/usecases/export_to_encrypted_archive.dart';

typedef EncryptedArchiveExportOutcome = ({
  int exported,
  bool cancelled,
  String? errorKey,
  String? fileName,
});

/// Состояние — isExporting.
final encryptedArchiveExportControllerProvider =
    NotifierProvider<EncryptedArchiveExportController, bool>(
      EncryptedArchiveExportController.new,
    );

final class EncryptedArchiveExportController extends Notifier<bool> {
  @override
  bool build() => false;

  /// null = валидно, иначе ключ ARB-строки.
  String? validate({required String password, required String repeat}) {
    if (password.isEmpty) return 'fieldRequired';
    if (password.length < ExportToEncryptedArchive.minPasswordLength) {
      return 'passwordTooShort';
    }
    if (password != repeat) return 'passwordsDoNotMatch';
    return null;
  }

  Future<EncryptedArchiveExportOutcome> export({
    required String password,
  }) async {
    if (state) {
      return (exported: 0, cancelled: true, errorKey: null, fileName: null);
    }
    state = true;
    // Системный диалог уводит приложение в фон — авто-lock глушим.
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    Uint8List? bytes;
    try {
      final items = (await ref.read(passwordsRepositoryProvider).getAll())
          .where((item) => item.deletedAt == null)
          .toList(growable: false);
      if (items.isEmpty) {
        return (
          exported: 0,
          cancelled: false,
          errorKey: 'exportEmpty',
          fileName: null,
        );
      }

      bytes = await ref.read(exportToEncryptedArchiveProvider)(
        items: items,
        password: password,
      );

      final name = _fileName();
      final saved = await ref
          .read(fileSaveServiceProvider)
          .saveFile(
            suggestedName: name, // без расширения: impl добавляет .$extension
            extension: 'zip',
            bytes: bytes,
          );
      if (!saved) {
        return (exported: 0, cancelled: true, errorKey: null, fileName: null);
      }
      return (
        exported: items.length,
        cancelled: false,
        errorKey: null,
        fileName: '$name.zip',
      );
    } catch (e) {
      AppLogger.error('Archive export failed (${e.runtimeType})');
      return (
        exported: 0,
        cancelled: false,
        errorKey: 'exportFailed',
        fileName: null,
      );
    } finally {
      bytes?.fillRange(0, bytes.length, 0);
      busy.end();
      state = false;
    }
  }

  String _fileName() {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'safebox-passwords-${now.year}${two(now.month)}${two(now.day)}'
        '-${two(now.hour)}${two(now.minute)}';
  }
}
