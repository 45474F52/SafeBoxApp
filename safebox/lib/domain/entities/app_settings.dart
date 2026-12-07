import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/generator_defaults.dart';

part 'app_settings.freezed.dart';

enum AppThemeMode { system, light, dark }

enum AppAccentColor { purple, indigo, blue, teal, green, orange, red, pink }

@freezed
abstract class AppSettings with _$AppSettings {
  @Assert('clipboardClearSeconds >= 0')
  const factory AppSettings({
    Duration? autoLockTimeout,
    @Default(false) bool biometricsEnabled,
    @Default(AppThemeMode.system) AppThemeMode theme,
    @Default(AppAccentColor.purple) AppAccentColor accentColor,
    String? locale,
    @Default(GeneratorDefaults()) GeneratorDefaults generatorDefaults,
    @Default(30) int clipboardClearSeconds,
    @Default(true) bool lockOnBackground,
    @Default(true) bool closeToTray,
    @Default(true) bool screenshotProtectionEnabled,
    @Default(false) bool isBackupCompleted,
    @Default(0) int lastSyncedRevision,
    @Default(<String, int>{}) Map<String, int> peerSyncCursors,
  }) = _AppSettings;
}
