import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/clipboard_clear_mode.dart';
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

/// Активный пресет безопасности. custom — настройки изменены вручную.
enum SecurityPreset { weak, medium, strong, custom }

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
    // Privacy-заглушка в Recents / при потере фокуса (независима от FLAG_SECURE).
    @Default(true) bool privacyCoverEnabled,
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
    String? cloudBackupFolderPath,
    DateTime? lastCloudBackupAt,
    @Default(5) int cloudBackupRetentionCount,
    @Default(false) bool crossDeviceAutofillEnabled,
    @Default(true) bool crossDeviceAutofillRequireConfirmation,
    @Default(false) bool clipboardClearEnabled,
    @Default(30) int clipboardClearSeconds,
    @Default(ClipboardClearMode.safe) ClipboardClearMode clipboardClearMode,
    // Android: foreground-сервис, удерживающий процесс для приёма запросов.
    @Default(false) bool crossDeviceAutofillBackgroundEnabled,
    // ── Уведомления: глобальный → категория → тип ──
    @Default(true) bool notificationsEnabled,
    @Default(true) bool securityNotificationsEnabled,
    @Default(true) bool syncNotificationsEnabled,
    @Default(true) bool remindersNotificationsEnabled,
    @Default(true) bool hibpLeakAlertEnabled,
    @Default(true) bool weakReusedAlertEnabled,
    @Default(true) bool masterPasswordReminderEnabled,
    @Default(true) bool pairingRequestAlertEnabled,
    @Default(true) bool legacyInactivityWarningEnabled,
    @Default(true) bool legacyActivationAlertEnabled,
    @Default(true) bool syncCompletedAlertEnabled,
    @Default(true) bool cloudBackupReminderEnabled,
    // Периоды проверок/напоминаний. 0 = выключено.
    @Default(0) int hibpCheckIntervalHours,
    @Default(168) int weakReusedReminderIntervalHours,
    @Default(30) int cloudBackupReminderDays,
    // Тихие часы (минуты от полуночи). null = 23:00–08:00.
    @Default(false) bool quietHoursEnabled,
    int? quietHoursStartMinutes,
    int? quietHoursEndMinutes,
    // ── Быстрая настройка безопасности / расширенный режим ──
    @Default(SecurityPreset.custom) SecurityPreset securityPreset,
    @Default(false) bool showAdvancedSettings,
  }) = _AppSettings;
}
