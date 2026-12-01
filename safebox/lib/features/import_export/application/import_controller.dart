import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/usecases/import_passwords.dart';
import 'package:safebox/features/passwords/application/passwords_list_controller.dart';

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

    try {
      final picked = await FilePickerPlatform.instance.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['csv'],
      );

      if (!ref.mounted) return;

      final bytes = await picked.single.readAsBytes();
      if (bytes.isEmpty) return; // отмена диалога

      await _import(bytes);
    } catch (_) {
      state = const AsyncData(ImportState.failure(messageKey: 'import_failed'));
    }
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
        ref.invalidate(passwordsListControllerProvider);
      }
      state = AsyncData(ImportState.success(result));
    } catch (_) {
      state = const AsyncData(ImportState.failure(messageKey: 'import_failed'));
    }
  }
}
