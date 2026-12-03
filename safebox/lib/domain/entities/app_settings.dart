import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/generator_defaults.dart';

part 'app_settings.freezed.dart';

/// Собственный enum: Flutter ThemeMode в domain запрещён.
enum AppThemeMode { system, light, dark }

/// [autoLockTimeout] null = не блокировать автоматически.
/// [locale] — language tag ('ru', 'en'), null = системный.
/// [clipboardClearSeconds] 0 = не очищать.
/// [biometricsEnabled] — UI-preference; source of truth = MasterKeyService.
@freezed
abstract class AppSettings with _$AppSettings {
  @Assert('clipboardClearSeconds >= 0')
  const factory AppSettings({
    Duration? autoLockTimeout,
    @Default(false) bool biometricsEnabled,
    @Default(AppThemeMode.system) AppThemeMode theme,
    String? locale,
    @Default(GeneratorDefaults()) GeneratorDefaults generatorDefaults,
    @Default(30) int clipboardClearSeconds,
    @Default(true) bool lockOnBackground,
    @Default(false) bool isBackupCompleted,
  }) = _AppSettings;
}
