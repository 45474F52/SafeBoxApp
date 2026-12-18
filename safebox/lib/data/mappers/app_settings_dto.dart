import 'dart:io';

import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/data/mappers/dto_utils.dart';
import 'package:safebox/data/mappers/generator_defaults_dto.dart';
import 'package:safebox/data/mappers/passphrase_defaults_dto.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/entities/generator_defaults.dart';
import 'package:safebox/domain/entities/passphrase_defaults.dart';
import 'package:safebox/domain/security/master_password_strength.dart';

part 'app_settings_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class AppSettingsDto {
  const AppSettingsDto({
    this.autoLockSeconds,
    this.biometricsEnabled,
    this.enableHibpCheck = true,
    this.theme,
    this.accentColor,
    this.locale,
    this.generatorDefaults,
    this.passphraseDefaults,
    this.lockOnBackground,
    this.closeToTray,
    this.screenshotProtectionEnabled,
    this.secureKeyboardEnabled,
    this.autofillEnabled,
    this.autostartEnabled,
    this.deviceAlias,
    this.isBackupCompleted = false,
    this.lastSyncedRevision,
    this.peerSyncCursors,
    this.masterPasswordStrength,
    this.lastMasterPasswordChange,
    this.masterPasswordReminderDays,
    this.masterPasswordReminderShownAt,
  });

  factory AppSettingsDto.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsDtoFromJson(json);

  final int? autoLockSeconds;
  final bool? biometricsEnabled;
  final bool? enableHibpCheck;
  final String? theme;
  final String? accentColor;
  final String? locale;
  final GeneratorDefaultsDto? generatorDefaults;
  final PassphraseDefaultsDto? passphraseDefaults;
  final bool? lockOnBackground;
  final bool? closeToTray;
  final bool? screenshotProtectionEnabled;
  final bool? secureKeyboardEnabled;
  final bool? autofillEnabled;
  final bool? autostartEnabled;
  final String? deviceAlias;
  final bool isBackupCompleted;
  final int? lastSyncedRevision;
  final Map<String, int>? peerSyncCursors;
  final String? masterPasswordStrength;
  final String? lastMasterPasswordChange; // ISO-8601 UTC
  final int? masterPasswordReminderDays;
  final String? masterPasswordReminderShownAt; // ISO-8601 UTC

  Map<String, dynamic> toJson() => _$AppSettingsDtoToJson(this);
}

abstract final class AppSettingsMapper {
  static AppSettings toEntity(AppSettingsDto dto) => AppSettings(
    autoLockTimeout: dto.autoLockSeconds == null
        ? null
        : Duration(seconds: dto.autoLockSeconds!),
    biometricsEnabled: dto.biometricsEnabled ?? false,
    enableHibpCheck: dto.enableHibpCheck ?? false,
    theme: DtoUtils.enumOr(AppThemeMode.values, dto.theme, AppThemeMode.system),
    accentColor: DtoUtils.enumOr(
      AppAccentColor.values,
      dto.accentColor,
      AppAccentColor.purple,
    ),
    locale: dto.locale,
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
    secureKeyboardEnabled:
        dto.secureKeyboardEnabled ?? PlatformExtensions.isMobile,
    autofillEnabled: dto.autofillEnabled ?? false,
    autostartEnabled: dto.autostartEnabled ?? false,
    deviceAlias: dto.deviceAlias ?? Platform.localHostname,
    isBackupCompleted: dto.isBackupCompleted,
    lastSyncedRevision: dto.lastSyncedRevision ?? 0,
    peerSyncCursors: dto.peerSyncCursors ?? const {},
    masterPasswordStrength: _strengthOrNull(dto.masterPasswordStrength),
    lastMasterPasswordChange: _dateOrNull(dto.lastMasterPasswordChange),
    masterPasswordReminderDays: dto.masterPasswordReminderDays ?? 180,
    masterPasswordReminderShownAt: _dateOrNull(
      dto.masterPasswordReminderShownAt,
    ),
  );

  static AppSettingsDto fromEntity(AppSettings settings) => AppSettingsDto(
    autoLockSeconds: settings.autoLockTimeout?.inSeconds,
    biometricsEnabled: settings.biometricsEnabled,
    enableHibpCheck: settings.enableHibpCheck,
    theme: settings.theme.name,
    accentColor: settings.accentColor.name,
    locale: settings.locale,
    generatorDefaults: GeneratorDefaultsMapper.fromEntity(
      settings.generatorDefaults,
    ),
    passphraseDefaults: PassphraseDefaultsMapper.fromEntity(
      settings.passphraseDefaults,
    ),
    lockOnBackground: settings.lockOnBackground,
    closeToTray: settings.closeToTray,
    screenshotProtectionEnabled: settings.screenshotProtectionEnabled,
    secureKeyboardEnabled: settings.secureKeyboardEnabled,
    autofillEnabled: settings.autofillEnabled,
    autostartEnabled: settings.autostartEnabled,
    deviceAlias: settings.deviceAlias,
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
  );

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
}
