import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/export_archive_providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/services/file_save_service.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/domain/usecases/export_to_encrypted_archive.dart';

typedef EncryptedArchiveExportOutcome = ({
  int exported,
  bool cancelled,
  String? errorKey,
  String? fileName,
});

final encryptedArchiveExportControllerProvider =
    NotifierProvider<EncryptedArchiveExportController, bool>(
      EncryptedArchiveExportController.new,
    );

final class EncryptedArchiveExportController extends Notifier<bool> {
  @override
  bool build() => false;

  String? validate({required String password, required String repeat}) {
    if (password.isEmpty) return 'fieldRequired';
    if (password.length < ExportToEncryptedArchive.minPasswordLength) {
      return 'passwordTooShort';
    }
    if (password != repeat) return 'passwordsDoNotMatch';
    return null;
  }

  Future<EncryptedArchiveExportOutcome> export({
    required VaultEntityType entityType,
    required String password,
  }) async {
    if (state) {
      return (exported: 0, cancelled: true, errorKey: null, fileName: null);
    }
    state = true;
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    Uint8List? bytes;
    try {
      final List<VaultItem> items = switch (entityType) {
        VaultEntityType.password =>
          await ref.read(passwordsRepositoryProvider).getAll(),
        VaultEntityType.card =>
          await ref.read(cardsRepositoryProvider).getAll(),
        VaultEntityType.note =>
          await ref.read(notesRepositoryProvider).getAll(),
        VaultEntityType.identity =>
          await ref.read(identitiesRepositoryProvider).getAll(),
        VaultEntityType.otp => await ref.read(otpRepositoryProvider).getAll(),
      };
      if (items.isEmpty) {
        return (
          exported: 0,
          cancelled: false,
          errorKey: 'exportEmpty',
          fileName: null,
        );
      }

      bytes = await ref.read(exportToEncryptedArchiveProvider)(
        entityType: entityType,
        items: items,
        password: password,
      );

      final name = _fileName(entityType);
      final saved = await ref
          .read(fileSaveServiceProvider)
          .saveFile(suggestedName: name, extension: 'zip', bytes: bytes);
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

  String _fileName(VaultEntityType type) {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'safebox-${type.name}-${now.year}${two(now.month)}${two(now.day)}'
        '-${two(now.hour)}${two(now.minute)}';
  }
}
