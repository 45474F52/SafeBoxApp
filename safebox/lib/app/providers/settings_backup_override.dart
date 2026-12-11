import 'package:safebox/data/export_import/settings_backup_service.dart';
import 'package:safebox/domain/export_import/settings_backup.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';

final settingsBackupOverride = settingsBackupServiceProvider.overrideWith(
  (ref) => SettingsBackupServiceImpl(
    settings: ref.watch(settingsRepositoryProvider),
  ),
);
