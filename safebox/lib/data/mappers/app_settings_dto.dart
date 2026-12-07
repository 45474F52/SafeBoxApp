import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/data/mappers/dto_utils.dart';
import 'package:safebox/data/mappers/generator_defaults_dto.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/entities/generator_defaults.dart';

part 'app_settings_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class AppSettingsDto {
  const AppSettingsDto({
    this.autoLockSeconds,
    this.biometricsEnabled,
    this.theme,
    this.accentColor,
    this.locale,
    this.generatorDefaults,
    this.clipboardClearSeconds,
    this.lockOnBackground,
    this.closeToTray,
    this.screenshotProtectionEnabled,
    this.isBackupCompleted = false,
    this.lastSyncedRevision,
    this.peerSyncCursors,
  });

  factory AppSettingsDto.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsDtoFromJson(json);

  final int? autoLockSeconds;
  final bool? biometricsEnabled;
  final String? theme;
  final String? accentColor;
  final String? locale;
  final GeneratorDefaultsDto? generatorDefaults;
  final int? clipboardClearSeconds;
  final bool? lockOnBackground;
  final bool? closeToTray;
  final bool? screenshotProtectionEnabled;
  final bool isBackupCompleted;
  final int? lastSyncedRevision;
  final Map<String, int>? peerSyncCursors;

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
    generatorDefaults: dto.generatorDefaults == null
        ? const GeneratorDefaults()
        : GeneratorDefaultsMapper.toEntity(dto.generatorDefaults!),
    clipboardClearSeconds: dto.clipboardClearSeconds ?? 30,
    lockOnBackground: dto.lockOnBackground ?? PlatformExtensions.isMobile,
    closeToTray: dto.closeToTray ?? PlatformExtensions.isDesktop,
    screenshotProtectionEnabled:
        dto.screenshotProtectionEnabled ?? PlatformExtensions.isMobile,
    isBackupCompleted: dto.isBackupCompleted,
    lastSyncedRevision: dto.lastSyncedRevision ?? 0,
    peerSyncCursors: dto.peerSyncCursors ?? const {},
  );

  static AppSettingsDto fromEntity(AppSettings settings) => AppSettingsDto(
    autoLockSeconds: settings.autoLockTimeout?.inSeconds,
    biometricsEnabled: settings.biometricsEnabled,
    theme: settings.theme.name,
    accentColor: settings.accentColor.name,
    locale: settings.locale,
    generatorDefaults: GeneratorDefaultsMapper.fromEntity(
      settings.generatorDefaults,
    ),
    clipboardClearSeconds: settings.clipboardClearSeconds,
    lockOnBackground: settings.lockOnBackground,
    closeToTray: settings.closeToTray,
    screenshotProtectionEnabled: settings.screenshotProtectionEnabled,
    isBackupCompleted: settings.isBackupCompleted,
    lastSyncedRevision: settings.lastSyncedRevision,
    peerSyncCursors: settings.peerSyncCursors,
  );
}
