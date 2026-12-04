import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/domain/usecases/import_passwords.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:share_plus/share_plus.dart';

sealed class ImportState {
  const ImportState();
}

final class ImportIdle extends ImportState {
  const ImportIdle();
}

final class ImportSuccess extends ImportState {
  const ImportSuccess(this.result);
  final ImportResult result;
}

final class ImportFailure extends ImportState {
  const ImportFailure(this.messageKey);
  final String messageKey;
}

/// Screen-scoped: живёт, пока открыт диалог импорта.
final passwordsImportControllerProvider =
    AsyncNotifierProvider.autoDispose<PasswordsImportController, ImportState>(
      PasswordsImportController.new,
    );

final class PasswordsImportController extends AsyncNotifier<ImportState> {
  @override
  Future<ImportState> build() async => const ImportIdle();

  Future<void> pickAndImport() async {
    if (state.isLoading) return;
    // Системный file-picker уводит приложение в фон — авто-lock глушим.
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      final List<PlatformFile> picked;
      try {
        picked = await FilePickerPlatform.instance.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['csv'],
        );
      } catch (e) {
        AppLogger.error('CSV pick failed (${e.runtimeType})');
        if (ref.mounted) {
          state = const AsyncData(ImportFailure('import_failed'));
        }
        return;
      }
      if (!ref.mounted || picked.isEmpty) return; // отмена — не ошибка

      final path = picked.first.path;
      if (path == null) return;

      final Uint8List bytes;
      try {
        bytes = await XFile(path).readAsBytes();
      } catch (e) {
        AppLogger.error('CSV read failed (${e.runtimeType})');
        if (ref.mounted) {
          state = const AsyncData(ImportFailure('import_failed'));
        }
        return;
      }
      if (!ref.mounted || bytes.isEmpty) return;
      await _import(bytes);
    } finally {
      busy.end();
    }
  }

  Future<void> dragAndDropImport(XFile file) async {
    if (state.isLoading) return;
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      final Uint8List bytes;
      try {
        bytes = await file.readAsBytes();
      } catch (e) {
        AppLogger.error('CSV drop read failed (${e.runtimeType})');
        if (ref.mounted) {
          state = const AsyncData(ImportFailure('import_failed'));
        }
        return;
      }
      if (!ref.mounted || bytes.isEmpty) return;
      await _import(bytes);
    } finally {
      busy.end();
    }
  }

  Future<void> _import(Uint8List bytes) async {
    state = const AsyncLoading();
    try {
      final result = await ref.read(importPasswordsUseCaseProvider)(bytes);
      if (!ref.mounted) return;

      if (result.total == 0) {
        state = const AsyncData(ImportFailure('import_empty'));
        return;
      }
      if (result.imported > 0) {
        // addAll журнал не пишет — withHistory: false.
        ref
            .read(vaultRevisionProvider.notifier)
            .touch(VaultEntityType.password, withHistory: false);
      }
      state = AsyncData(ImportSuccess(result));
    } catch (e) {
      AppLogger.error('CSV import failed (${e.runtimeType})');
      if (ref.mounted) {
        state = const AsyncData(ImportFailure('import_failed'));
      }
    } finally {
      bytes.fillRange(0, bytes.length, 0); // plaintext-буфер не оставляем
    }
  }
}
