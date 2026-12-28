import 'dart:io';

import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/data/mappers/dto_utils.dart';
import 'package:safebox/data/mappers/generator_defaults_dto.dart';
import 'package:safebox/data/mappers/hotkey_config_dto.dart';
import 'package:safebox/data/mappers/passphrase_defaults_dto.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/entities/clipboard_clear_mode.dart';
import 'package:safebox/domain/entities/device_icon.dart';
import 'package:safebox/domain/entities/generator_defaults.dart';
import 'package:safebox/domain/entities/hotkey_action.dart';
import 'package:safebox/domain/entities/hotkey_config.dart';
import 'package:safebox/domain/entities/hotkeys_defaults.dart';
import 'package:safebox/domain/entities/nav_section.dart';
import 'package:safebox/domain/entities/passphrase_defaults.dart';
import 'package:safebox/domain/security/master_password_strength.dart';

part 'app_settings_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class AppSettingsDto {
  const AppSettingsDto({
    this.autoLockSeconds,
    this.biometricsEnabled,
    this.theme,
    this.accentColor,
    this.locale,
    this.bottomNavSections,
    this.generatorDefaults,
    this.passphraseDefaults,
    this.lockOnBackground,
    this.closeToTray,
    this.screenshotProtectionEnabled,
    this.privacyCoverEnabled,
    this.secureKeyboardEnabled,
    this.autofillEnabled,
    this.autostartEnabled,
    this.deviceAlias,
    this.deviceIcon,
    this.hotkeys,
    this.isBackupCompleted = false,
    this.lastSyncedRevision,
    this.peerSyncCursors,
    this.masterPasswordStrength,
    this.lastMasterPasswordChange,
    this.masterPasswordReminderDays,
    this.masterPasswordReminderShownAt,
    this.cloudBackupFolderPath,
    this.lastCloudBackupAt,
    this.cloudBackupRetentionCount,
    this.crossDeviceAutofillEnabled,
    this.crossDeviceAutofillRequireConfirmation,
    this.clipboardClearEnabled,
    this.clipboardClearSeconds,
    this.clipboardClearMode,
    this.crossDeviceAutofillBackgroundEnabled,
    this.notificationsEnabled,
    this.securityNotificationsEnabled,
    this.syncNotificationsEnabled,
    this.remindersNotificationsEnabled,
    this.hibpLeakAlertEnabled,
    this.weakReusedAlertEnabled,
    this.masterPasswordReminderEnabled,
    this.pairingRequestAlertEnabled,
    this.legacyInactivityWarningEnabled,
    this.legacyActivationAlertEnabled,
    this.syncCompletedAlertEnabled,
    this.cloudBackupReminderEnabled,
    this.hibpCheckIntervalHours,
    this.weakReusedReminderIntervalHours,
    this.cloudBackupReminderDays,
    this.quietHoursEnabled,
    this.quietHoursStartMinutes,
    this.quietHoursEndMinutes,
    this.securityPreset,
    this.showAdvancedSettings,
  });

  factory AppSettingsDto.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsDtoFromJson(json);

  final int? autoLockSeconds;
  final bool? biometricsEnabled;
  final String? theme;
  final String? accentColor;
  final String? locale;
  final List<String>? bottomNavSections;
  final GeneratorDefaultsDto? generatorDefaults;
  final PassphraseDefaultsDto? passphraseDefaults;
  final bool? lockOnBackground;
  final bool? closeToTray;
  final bool? screenshotProtectionEnabled;
  final bool? privacyCoverEnabled;
  final bool? secureKeyboardEnabled;
  final bool? autofillEnabled;
  final bool? autostartEnabled;
  final String? deviceAlias;
  final String? deviceIcon;
  final Map<String, HotKeyConfigDto>? hotkeys;
  final bool isBackupCompleted;
  final int? lastSyncedRevision;
  final Map<String, int>? peerSyncCursors;
  final String? masterPasswordStrength;
  final String? lastMasterPasswordChange;
  final int? masterPasswordReminderDays;
  final String? masterPasswordReminderShownAt;
  final String? cloudBackupFolderPath;
  final String? lastCloudBackupAt;
  final int? cloudBackupRetentionCount;
  final bool? crossDeviceAutofillEnabled;
  final bool? crossDeviceAutofillRequireConfirmation;
  final bool? clipboardClearEnabled;
  final int? clipboardClearSeconds;
  final String? clipboardClearMode;
  final bool? crossDeviceAutofillBackgroundEnabled;
  final bool? notificationsEnabled;
  final bool? securityNotificationsEnabled;
  final bool? syncNotificationsEnabled;
  final bool? remindersNotificationsEnabled;
  final bool? hibpLeakAlertEnabled;
  final bool? weakReusedAlertEnabled;
  final bool? masterPasswordReminderEnabled;
  final bool? pairingRequestAlertEnabled;
  final bool? legacyInactivityWarningEnabled;
  final bool? legacyActivationAlertEnabled;
  final bool? syncCompletedAlertEnabled;
  final bool? cloudBackupReminderEnabled;
  final int? hibpCheckIntervalHours;
  final int? weakReusedReminderIntervalHours;
  final int? cloudBackupReminderDays;
  final bool? quietHoursEnabled;
  final int? quietHoursStartMinutes;
  final int? quietHoursEndMinutes;
  final String? securityPreset;
  final bool? showAdvancedSettings;

  Map<String, dynamic> toJson() => _$AppSettingsDtoToJson(this);
}

abstract final class AppSettingsMapper {
  static AppSettings toEntity(AppSettingsDto dto) => AppSettings(
    autoLockTimeout: dto.autoLockSeconds == null
        ? null
        : Duration(seconds: dto.autoLockSeconds!),
    biometricsEnabled: dto.biometricsEnabled ?? false,
    theme: DtoUtils.enumOr(AppThemeMode.values, dto.theme, AppThemeMode.system),
    accentColor: DtoUtils.enumOr(
      AppAccentColor.values,
      dto.accentColor,
      AppAccentColor.purple,
    ),
    locale: dto.locale,
    bottomNavSections: _navSectionsFromNames(dto.bottomNavSections),
    generatorDefaults: dto.generatorDefaults == null
        ? const GeneratorDefaults()
        : GeneratorDefaultsMapper.toEntity(dto.generatorDefaults!),
    passphraseDefaults: dto.passphraseDefaults == null
        ? const PassphraseDefaults()
        : PassphraseDefaultsMapper.toEntity(dto.passphraseDefaults!),
    lockOnBackground: dto.lockOnBackground ?? PlatformExtensions.isMobile,
    closeToTray: dto.closeToTray ?? PlatformExtensions.isDesktop,
    screenshotProtectionEnabled:
        dto.screenshotProtectionEnabled ?? PlatformExtensions.isMobile,
    privacyCoverEnabled: dto.privacyCoverEnabled ?? true,
    secureKeyboardEnabled:
        dto.secureKeyboardEnabled ?? PlatformExtensions.isMobile,
    autofillEnabled: dto.autofillEnabled ?? false,
    autostartEnabled: dto.autostartEnabled ?? false,
    deviceAlias: dto.deviceAlias ?? Platform.localHostname,
    deviceIcon: DtoUtils.enumOr(
      DeviceIcon.values,
      dto.deviceIcon,
      DeviceIcon.auto,
    ),
    hotkeys: _hotkeysFromDto(dto.hotkeys),
    isBackupCompleted: dto.isBackupCompleted,
    lastSyncedRevision: dto.lastSyncedRevision ?? 0,
    peerSyncCursors: dto.peerSyncCursors ?? const {},
    masterPasswordStrength: _strengthOrNull(dto.masterPasswordStrength),
    lastMasterPasswordChange: _dateOrNull(dto.lastMasterPasswordChange),
    masterPasswordReminderDays: dto.masterPasswordReminderDays ?? 180,
    masterPasswordReminderShownAt: _dateOrNull(
      dto.masterPasswordReminderShownAt,
    ),
    cloudBackupFolderPath: dto.cloudBackupFolderPath,
    lastCloudBackupAt: _dateOrNull(dto.lastCloudBackupAt),
    cloudBackupRetentionCount: dto.cloudBackupRetentionCount ?? 5,
    crossDeviceAutofillEnabled: dto.crossDeviceAutofillEnabled ?? false,
    crossDeviceAutofillRequireConfirmation:
        dto.crossDeviceAutofillRequireConfirmation ?? true,
    clipboardClearEnabled: dto.clipboardClearEnabled ?? false,
    clipboardClearSeconds: dto.clipboardClearSeconds ?? 30,
    clipboardClearMode: DtoUtils.enumOr(
      ClipboardClearMode.values,
      dto.clipboardClearMode,
      ClipboardClearMode.safe,
    ),
    crossDeviceAutofillBackgroundEnabled:
        dto.crossDeviceAutofillBackgroundEnabled ?? false,
    notificationsEnabled: dto.notificationsEnabled ?? true,
    securityNotificationsEnabled: dto.securityNotificationsEnabled ?? true,
    syncNotificationsEnabled: dto.syncNotificationsEnabled ?? true,
    remindersNotificationsEnabled: dto.remindersNotificationsEnabled ?? true,
    hibpLeakAlertEnabled: dto.hibpLeakAlertEnabled ?? true,
    weakReusedAlertEnabled: dto.weakReusedAlertEnabled ?? true,
    masterPasswordReminderEnabled: dto.masterPasswordReminderEnabled ?? true,
    pairingRequestAlertEnabled: dto.pairingRequestAlertEnabled ?? true,
    legacyInactivityWarningEnabled: dto.legacyInactivityWarningEnabled ?? true,
    legacyActivationAlertEnabled: dto.legacyActivationAlertEnabled ?? true,
    syncCompletedAlertEnabled: dto.syncCompletedAlertEnabled ?? true,
    cloudBackupReminderEnabled: dto.cloudBackupReminderEnabled ?? true,
    hibpCheckIntervalHours: dto.hibpCheckIntervalHours ?? 0,
    weakReusedReminderIntervalHours: dto.weakReusedReminderIntervalHours ?? 168,
    cloudBackupReminderDays: dto.cloudBackupReminderDays ?? 30,
    quietHoursEnabled: dto.quietHoursEnabled ?? false,
    quietHoursStartMinutes: dto.quietHoursStartMinutes,
    quietHoursEndMinutes: dto.quietHoursEndMinutes,
    securityPreset: DtoUtils.enumOr(
      SecurityPreset.values,
      dto.securityPreset,
      SecurityPreset.custom,
    ),
    showAdvancedSettings: dto.showAdvancedSettings ?? false,
  );

  static AppSettingsDto fromEntity(AppSettings settings) => AppSettingsDto(
    autoLockSeconds: settings.autoLockTimeout?.inSeconds,
    biometricsEnabled: settings.biometricsEnabled,
    theme: settings.theme.name,
    accentColor: settings.accentColor.name,
    locale: settings.locale,
    bottomNavSections: settings.bottomNavSections.map((s) => s.name).toList(),
    generatorDefaults: GeneratorDefaultsMapper.fromEntity(
      settings.generatorDefaults,
    ),
    passphraseDefaults: PassphraseDefaultsMapper.fromEntity(
      settings.passphraseDefaults,
    ),
    lockOnBackground: settings.lockOnBackground,
    closeToTray: settings.closeToTray,
    screenshotProtectionEnabled: settings.screenshotProtectionEnabled,
    privacyCoverEnabled: settings.privacyCoverEnabled,
    secureKeyboardEnabled: settings.secureKeyboardEnabled,
    autofillEnabled: settings.autofillEnabled,
    autostartEnabled: settings.autostartEnabled,
    deviceAlias: settings.deviceAlias,
    deviceIcon: settings.deviceIcon.name,
    hotkeys: {
      for (final entry in settings.hotkeys.entries)
        entry.key.name: HotKeyConfigMapper.fromEntity(entry.value),
    },
    isBackupCompleted: settings.isBackupCompleted,
    lastSyncedRevision: settings.lastSyncedRevision,
    peerSyncCursors: settings.peerSyncCursors,
    masterPasswordStrength: settings.masterPasswordStrength?.name,
    lastMasterPasswordChange: settings.lastMasterPasswordChange
        ?.toUtc()
        .toIso8601String(),
    masterPasswordReminderDays: settings.masterPasswordReminderDays,
    masterPasswordReminderShownAt: settings.masterPasswordReminderShownAt
        ?.toUtc()
        .toIso8601String(),
    cloudBackupFolderPath: settings.cloudBackupFolderPath,
    lastCloudBackupAt: settings.lastCloudBackupAt?.toUtc().toIso8601String(),
    cloudBackupRetentionCount: settings.cloudBackupRetentionCount,
    crossDeviceAutofillEnabled: settings.crossDeviceAutofillEnabled,
    crossDeviceAutofillRequireConfirmation:
        settings.crossDeviceAutofillRequireConfirmation,
    clipboardClearEnabled: settings.clipboardClearEnabled,
    clipboardClearSeconds: settings.clipboardClearSeconds,
    clipboardClearMode: settings.clipboardClearMode.name,
    crossDeviceAutofillBackgroundEnabled:
        settings.crossDeviceAutofillBackgroundEnabled,
    notificationsEnabled: settings.notificationsEnabled,
    securityNotificationsEnabled: settings.securityNotificationsEnabled,
    syncNotificationsEnabled: settings.syncNotificationsEnabled,
    remindersNotificationsEnabled: settings.remindersNotificationsEnabled,
    hibpLeakAlertEnabled: settings.hibpLeakAlertEnabled,
    weakReusedAlertEnabled: settings.weakReusedAlertEnabled,
    masterPasswordReminderEnabled: settings.masterPasswordReminderEnabled,
    pairingRequestAlertEnabled: settings.pairingRequestAlertEnabled,
    legacyInactivityWarningEnabled: settings.legacyInactivityWarningEnabled,
    legacyActivationAlertEnabled: settings.legacyActivationAlertEnabled,
    syncCompletedAlertEnabled: settings.syncCompletedAlertEnabled,
    cloudBackupReminderEnabled: settings.cloudBackupReminderEnabled,
    hibpCheckIntervalHours: settings.hibpCheckIntervalHours,
    weakReusedReminderIntervalHours: settings.weakReusedReminderIntervalHours,
    cloudBackupReminderDays: settings.cloudBackupReminderDays,
    quietHoursEnabled: settings.quietHoursEnabled,
    quietHoursStartMinutes: settings.quietHoursStartMinutes,
    quietHoursEndMinutes: settings.quietHoursEndMinutes,
    securityPreset: settings.securityPreset.name,
    showAdvancedSettings: settings.showAdvancedSettings,
  );

  static Map<HotkeyAction, HotKeyConfig> _hotkeysFromDto(
    Map<String, HotKeyConfigDto>? raw,
  ) {
    final parsed = <HotkeyAction, HotKeyConfig>{};
    if (raw != null) {
      for (final entry in raw.entries) {
        for (final action in HotkeyAction.values) {
          if (action.name != entry.key) continue;
          final config = HotKeyConfigMapper.toEntity(entry.value);
          if (config != null) parsed[action] = config;
        }
      }
    }

    final result = <HotkeyAction, HotKeyConfig>{};
    final used = <String>{};
    for (final action in HotkeyAction.values) {
      final fallback = HotkeysDefaults.configs[action]!;
      final candidate = parsed[action] ?? fallback;
      if (used.add(candidate.signature)) {
        result[action] = candidate;
        continue;
      }
      if (used.add(fallback.signature)) {
        result[action] = fallback;
      }
    }
    return result;
  }

  static MasterPasswordStrength? _strengthOrNull(String? name) {
    if (name == null) return null;
    for (final value in MasterPasswordStrength.values) {
      if (value.name == name) return value;
    }
    return null;
  }

  static DateTime? _dateOrNull(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  static List<NavSection> _navSectionsFromNames(List<String>? names) {
    if (names == null) return NavSection.defaultBottomBar;
    final result = [
      for (final section in NavSection.values)
        if (names.contains(section.name)) section,
    ];
    if (result.length < NavSection.minBottomBar) {
      return NavSection.defaultBottomBar;
    }
    return result.length <= NavSection.maxBottomBar
        ? result
        : result.sublist(0, NavSection.maxBottomBar);
  }
}
