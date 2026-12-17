enum SettingsBackupExportResult { saved, cancelled, failed }

enum SettingsBackupImportResult {
  restored,
  restoredOlderVersion,
  unsupportedVersion,
  invalidFormat,
  ioError,
}

/// Резервная копия настроек: plain JSON (секретов в AppSettings нет).
/// Файловый ввод/вывод и версионирование — в data-реализации.
abstract class SettingsBackupService {
  Future<SettingsBackupExportResult> exportToFile({String? dialogTitle});

  /// null = пользователь отменил выбор файла.
  Future<SettingsBackupImportResult?> importFromFile({String? dialogTitle});
}
