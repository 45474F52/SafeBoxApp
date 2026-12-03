import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/usecases/import_passwords.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:share_plus/share_plus.dart';

import 'import_state.dart';

final importControllerProvider =
    AsyncNotifierProvider.autoDispose<ImportController, ImportState>(
      ImportController.new,
    );

class ImportController extends AsyncNotifier<ImportState> {
  @override
  Future<ImportState> build() async => const ImportState.idle();

  Future<void> pickAndImport() async {
    if (state.isLoading) return;

    final List<PlatformFile> picked;
    try {
      picked = await FilePickerPlatform.instance.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['csv'],
      );
    } catch (_) {
      state = const AsyncData(ImportState.failure(messageKey: 'import_failed'));
      return;
    }

    if (!ref.mounted) return;

    // Отмена диалога — не ошибка.
    final files = picked;
    if (files.isEmpty) return;

    final List<int> bytes;
    try {
      bytes = await XFile(files.first.path!).readAsBytes();
    } catch (_) {
      state = const AsyncData(ImportState.failure(messageKey: 'import_failed'));
      return;
    }

    if (!ref.mounted) return;
    if (bytes.isEmpty) return;

    await _import(bytes);
  }

  Future<void> dragAndDropImport(XFile file) async {
    if (state.isLoading) return;

    final List<int> bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (_) {
      state = const AsyncData(ImportState.failure(messageKey: 'import_failed'));
      return;
    }

    if (!ref.mounted) return;
    await _import(bytes);
  }

  Future<void> _import(List<int> bytes) async {
    state = const AsyncLoading();

    try {
      final result = await ref.read(importPasswordsUseCaseProvider)(bytes);
      if (!ref.mounted) return;

      if (result.total == 0) {
        state = const AsyncData(
          ImportState.failure(messageKey: 'import_empty'),
        );
        return;
      }

      if (result.imported > 0) {
        // saveAll/addAll журнал не пишут — withHistory: false.
        ref
            .read(vaultRevisionProvider.notifier)
            .touch(VaultEntityType.password, withHistory: false);
      }

      state = AsyncData(ImportState.success(result));
    } catch (_) {
      state = const AsyncData(ImportState.failure(messageKey: 'import_failed'));
    }
  }
}
