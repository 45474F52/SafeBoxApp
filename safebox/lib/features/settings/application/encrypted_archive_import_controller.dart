import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/export_import/import_result.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/domain/usecases/import_from_encrypted_archive.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:share_plus/share_plus.dart';

sealed class ArchiveImportState {
  const ArchiveImportState();
}

final class ArchiveImportIdle extends ArchiveImportState {
  const ArchiveImportIdle();
}

/// Файл выбран, ждём пароль. [errorKey] — ошибка прошлой попытки
/// (неверный пароль / несовпадение типа); файл сохранён для повтора.
final class ArchiveImportPassword extends ArchiveImportState {
  const ArchiveImportPassword({this.errorKey});
  final String? errorKey;
}

final class ArchiveImportSuccess extends ArchiveImportState {
  const ArchiveImportSuccess(this.result);
  final ImportResult result;
}

final class ArchiveImportFailure extends ArchiveImportState {
  const ArchiveImportFailure(this.messageKey);
  final String messageKey;
}

/// Screen-scoped: живёт, пока открыт диалог импорта.
final encryptedArchiveImportControllerProvider =
    AsyncNotifierProvider.autoDispose<
      EncryptedArchiveImportController,
      ArchiveImportState
    >(EncryptedArchiveImportController.new);

final class EncryptedArchiveImportController
    extends AsyncNotifier<ArchiveImportState> {
  Uint8List? _pending;

  @override
  Future<ArchiveImportState> build() async {
    ref.onDispose(_zeroPending);
    return const ArchiveImportIdle();
  }

  void _zeroPending() {
    _pending?.fillRange(0, _pending!.length, 0);
    _pending = null;
  }

  void reset() {
    _zeroPending();
    state = const AsyncData(ArchiveImportIdle());
  }

  Future<void> pickFile() async {
    if (state.isLoading) return;
    // Системный file-picker уводит приложение в фон — авто-lock глушим.
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      final List<PlatformFile> picked;
      try {
        picked = await FilePickerPlatform.instance.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['zip'],
        );
      } catch (e) {
        AppLogger.error('Archive pick failed (${e.runtimeType})');
        if (ref.mounted) {
          state = const AsyncData(ArchiveImportFailure('import_failed'));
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
        AppLogger.error('Archive read failed (${e.runtimeType})');
        if (ref.mounted) {
          state = const AsyncData(ArchiveImportFailure('import_failed'));
        }
        return;
      }
      if (!ref.mounted || bytes.isEmpty) return;
      _zeroPending();
      _pending = bytes;
      state = const AsyncData(ArchiveImportPassword());
    } finally {
      busy.end();
    }
  }

  Future<void> dragAndDrop(XFile file) async {
    if (state.isLoading) return;
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      final Uint8List bytes;
      try {
        bytes = await file.readAsBytes();
      } catch (e) {
        AppLogger.error('Archive drop read failed (${e.runtimeType})');
        if (ref.mounted) {
          state = const AsyncData(ArchiveImportFailure('import_failed'));
        }
        return;
      }
      if (!ref.mounted || bytes.isEmpty) return;
      _zeroPending();
      _pending = bytes;
      state = const AsyncData(ArchiveImportPassword());
    } finally {
      busy.end();
    }
  }

  Future<void> importArchive(
    VaultEntityType entityType,
    String password,
  ) async {
    if (state.isLoading || _pending == null) return;
    final bytes = _pending!;
    state = const AsyncLoading();
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      final outcome = await ref.read(importFromEncryptedArchiveProvider)(
        bytes: bytes,
        password: password,
        entityType: entityType,
      );
      if (!ref.mounted) return;

      if (outcome.typeMismatch) {
        // Файл оставляем: пользователь сменит тип и повторит.
        state = const AsyncData(
          ArchiveImportPassword(errorKey: 'importArchiveTypeMismatch'),
        );
        return;
      }

      _zeroPending();
      for (final type in outcome.changed) {
        // addAll журнал не пишет — withHistory: false.
        ref
            .read(vaultRevisionProvider.notifier)
            .touch(type, withHistory: false);
      }
      if (outcome.result.total == 0) {
        state = const AsyncData(ArchiveImportFailure('import_empty'));
        return;
      }
      state = AsyncData(ArchiveImportSuccess(outcome.result));
    } on AuthException {
      // Неверный пароль: файл оставляем для повторной попытки.
      if (ref.mounted) {
        state = const AsyncData(
          ArchiveImportPassword(errorKey: 'importArchiveWrongPassword'),
        );
      }
    } on VaultException {
      _zeroPending();
      if (ref.mounted) {
        state = const AsyncData(ArchiveImportFailure('importArchiveCorrupt'));
      }
    } catch (e) {
      _zeroPending();
      AppLogger.error('Archive import failed (${e.runtimeType})');
      if (ref.mounted) {
        state = const AsyncData(ArchiveImportFailure('import_failed'));
      }
    } finally {
      busy.end();
    }
  }

  /// Сброс ошибки прошлой попытки при вводе (файл остаётся для повтора).
  void clearError() {
    final current = state.value;
    if (current is ArchiveImportPassword && current.errorKey != null) {
      state = const AsyncData(ArchiveImportPassword());
    }
  }
}
