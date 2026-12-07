// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppSettingsDto _$AppSettingsDtoFromJson(Map<String, dynamic> json) =>
    AppSettingsDto(
      autoLockSeconds: (json['autoLockSeconds'] as num?)?.toInt(),
      biometricsEnabled: json['biometricsEnabled'] as bool?,
      theme: json['theme'] as String?,
      accentColor: json['accentColor'] as String?,
      locale: json['locale'] as String?,
      generatorDefaults: json['generatorDefaults'] == null
          ? null
          : GeneratorDefaultsDto.fromJson(
              json['generatorDefaults'] as Map<String, dynamic>,
            ),
      clipboardClearSeconds: (json['clipboardClearSeconds'] as num?)?.toInt(),
      lockOnBackground: json['lockOnBackground'] as bool?,
      closeToTray: json['closeToTray'] as bool?,
      screenshotProtectionEnabled: json['screenshotProtectionEnabled'] as bool?,
      isBackupCompleted: json['isBackupCompleted'] as bool? ?? false,
      lastSyncedRevision: (json['lastSyncedRevision'] as num?)?.toInt(),
      peerSyncCursors: (json['peerSyncCursors'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ),
    );

Map<String, dynamic> _$AppSettingsDtoToJson(AppSettingsDto instance) =>
    <String, dynamic>{
      'autoLockSeconds': ?instance.autoLockSeconds,
      'biometricsEnabled': ?instance.biometricsEnabled,
      'theme': ?instance.theme,
      'accentColor': ?instance.accentColor,
      'locale': ?instance.locale,
      'generatorDefaults': ?instance.generatorDefaults?.toJson(),
      'clipboardClearSeconds': ?instance.clipboardClearSeconds,
      'lockOnBackground': ?instance.lockOnBackground,
      'closeToTray': ?instance.closeToTray,
      'screenshotProtectionEnabled': ?instance.screenshotProtectionEnabled,
      'isBackupCompleted': instance.isBackupCompleted,
      'lastSyncedRevision': ?instance.lastSyncedRevision,
      'peerSyncCursors': ?instance.peerSyncCursors,
    };
