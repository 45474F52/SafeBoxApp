import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/domain/export_import/settings_backup.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

/// bool = busy: блокируем повторный запуск и дизейблим пункты в UI.
final settingsBackupControllerProvider =
    NotifierProvider.autoDispose<SettingsBackupController, bool>(
      SettingsBackupController.new,
    );

final class SettingsBackupController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<SettingsBackupExportResult> exportSettings({
    String? dialogTitle,
  }) async {
    if (state) return SettingsBackupExportResult.cancelled;
    state = true;
    try {
      return await ref
          .read(settingsBackupServiceProvider)
          .exportToFile(dialogTitle: dialogTitle);
    } finally {
      state = false;
    }
  }

  /// null = выбор файла отменён.
  Future<SettingsBackupImportResult?> importSettings({
    String? dialogTitle,
  }) async {
    if (state) return null;
    state = true;
    try {
      final result = await ref
          .read(settingsBackupServiceProvider)
          .importFromFile(dialogTitle: dialogTitle);
      if (result == SettingsBackupImportResult.restored ||
          result == SettingsBackupImportResult.restoredOlderVersion) {
        // Тема/язык/таймауты перечитаются через settingsController.
        ref.invalidate(settingsControllerProvider);
      }
      return result;
    } finally {
      state = false;
    }
  }
}
