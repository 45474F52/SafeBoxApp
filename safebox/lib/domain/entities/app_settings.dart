import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/device_icon.dart';
import 'package:safebox/domain/entities/generator_defaults.dart';
import 'package:safebox/domain/entities/hotkey_action.dart';
import 'package:safebox/domain/entities/hotkey_config.dart';
import 'package:safebox/domain/entities/nav_section.dart';
import 'package:safebox/domain/entities/passphrase_defaults.dart';
import 'package:safebox/domain/entities/hotkeys_defaults.dart';
import 'package:safebox/domain/security/master_password_strength.dart';

part 'app_settings.freezed.dart';

enum AppThemeMode { system, light, dark }

enum AppAccentColor { purple, indigo, blue, teal, green, orange, red, pink }

@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default(Duration(minutes: 5)) Duration? autoLockTimeout,
    @Default(false) bool biometricsEnabled,
    @Default(AppThemeMode.system) AppThemeMode theme,
    @Default(AppAccentColor.purple) AppAccentColor accentColor,
    String? locale,
    @Default(NavSection.defaultBottomBar) List<NavSection> bottomNavSections,
    @Default(true) bool lockOnBackground,
    @Default(true) bool closeToTray,
    @Default(true) bool screenshotProtectionEnabled,
    @Default(true) bool secureKeyboardEnabled,
    @Default(false) bool autofillEnabled,
    @Default(false) bool autostartEnabled,
    @Default("localhost") String deviceAlias,
    @Default(DeviceIcon.auto) DeviceIcon deviceIcon,
    @Default(HotkeysDefaults.configs) Map<HotkeyAction, HotKeyConfig> hotkeys,
    @Default(GeneratorDefaults()) GeneratorDefaults generatorDefaults,
    @Default(PassphraseDefaults()) PassphraseDefaults passphraseDefaults,
    @Default(false) bool isBackupCompleted,
    @Default(0) int lastSyncedRevision,
    @Default(<String, int>{}) Map<String, int> peerSyncCursors,
    MasterPasswordStrength? masterPasswordStrength,
    DateTime? lastMasterPasswordChange,
    @Default(180) int masterPasswordReminderDays,
    DateTime? masterPasswordReminderShownAt,
    // Cloud Backup Settings
    String? cloudBackupFolderPath,
    DateTime? lastCloudBackupAt,
    @Default(5) int cloudBackupRetentionCount,
    // Cross-device autofill fallback (таймаут зашит в SyncProtocol).
    @Default(false) bool crossDeviceAutofillEnabled,
    @Default(true) bool crossDeviceAutofillRequireConfirmation,
    // Android: foreground-сервис, удерживающий процесс для приёма запросов.
    @Default(false) bool crossDeviceAutofillBackgroundEnabled,
  }) = _AppSettings;
}
