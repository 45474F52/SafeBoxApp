import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

/// Единственный источник темы — SettingsRepository.
/// Читается и на лок-скрине: файл настроек не шифруется.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final mode =
      ref.watch(settingsControllerProvider.select((s) => s.value?.theme)) ??
      AppThemeMode.system;
  return mode.toThemeMode;
});

extension AppThemeModeX on AppThemeMode {
  ThemeMode get toThemeMode => switch (this) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };
}
