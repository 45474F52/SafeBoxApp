import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/export_import/import_result.dart';
import 'package:safebox/domain/export_import/import_service.dart';
import 'package:safebox/domain/export_import/transfer_entity_type.dart';
import 'package:safebox/domain/session/vault_busy.dart';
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
final importControllerProvider =
    AsyncNotifierProvider.autoDispose<ImportController, ImportState>(
      ImportController.new,
    );

final class ImportController extends AsyncNotifier<ImportState> {
  @override
  Future<ImportState> build() async => const ImportIdle();

  String _transferType(VaultEntityType type) => switch (type) {
    VaultEntityType.password => TransferEntityType.passwords,
    VaultEntityType.card => TransferEntityType.cards,
    VaultEntityType.note => TransferEntityType.notes,
    VaultEntityType.identity => TransferEntityType.identities,
    VaultEntityType.otp => TransferEntityType.otp,
  };

  Future<void> pickAndImport(VaultEntityType entityType) async {
    if (state.isLoading) return;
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
      if (!ref.mounted || picked.isEmpty) return;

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
      await _import(bytes, entityType);
    } finally {
      busy.end();
    }
  }

  Future<void> dragAndDropImport(XFile file, VaultEntityType entityType) async {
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
      await _import(bytes, entityType);
    } finally {
      busy.end();
    }
  }

  Future<void> _import(Uint8List bytes, VaultEntityType entityType) async {
    state = const AsyncLoading();
    try {
      final result = await ref
          .read(importServiceProvider)
          .importFromCsv(
            fileBytes: bytes,
            entityType: _transferType(entityType),
          );
      if (!ref.mounted) return;

      if (result.total == 0) {
        state = const AsyncData(ImportFailure('import_empty'));
        return;
      }
      if (result.imported > 0) {
        // addAll журнал не пишет — withHistory: false.
        ref
            .read(vaultRevisionProvider.notifier)
            .touch(entityType, withHistory: false);
      }
      state = AsyncData(ImportSuccess(result));
    } catch (e) {
      AppLogger.error('CSV import failed (${e.runtimeType})');
      if (ref.mounted) {
        state = const AsyncData(ImportFailure('import_failed'));
      }
    } finally {
      bytes.fillRange(0, bytes.length, 0);
    }
  }
}
