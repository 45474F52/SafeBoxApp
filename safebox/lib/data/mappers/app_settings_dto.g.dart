// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppSettingsDto _$AppSettingsDtoFromJson(
  Map<String, dynamic> json,
) => AppSettingsDto(
  autoLockSeconds: (json['autoLockSeconds'] as num?)?.toInt(),
  biometricsEnabled: json['biometricsEnabled'] as bool?,
  theme: json['theme'] as String?,
  accentColor: json['accentColor'] as String?,
  locale: json['locale'] as String?,
  bottomNavSections: (json['bottomNavSections'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  generatorDefaults: json['generatorDefaults'] == null
      ? null
      : GeneratorDefaultsDto.fromJson(
          json['generatorDefaults'] as Map<String, dynamic>,
        ),
  passphraseDefaults: json['passphraseDefaults'] == null
      ? null
      : PassphraseDefaultsDto.fromJson(
          json['passphraseDefaults'] as Map<String, dynamic>,
        ),
  lockOnBackground: json['lockOnBackground'] as bool?,
  closeToTray: json['closeToTray'] as bool?,
  screenshotProtectionEnabled: json['screenshotProtectionEnabled'] as bool?,
  privacyCoverEnabled: json['privacyCoverEnabled'] as bool?,
  secureKeyboardEnabled: json['secureKeyboardEnabled'] as bool?,
  autofillEnabled: json['autofillEnabled'] as bool?,
  autostartEnabled: json['autostartEnabled'] as bool?,
  deviceAlias: json['deviceAlias'] as String?,
  deviceIcon: json['deviceIcon'] as String?,
  hotkeys: (json['hotkeys'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, HotKeyConfigDto.fromJson(e as Map<String, dynamic>)),
  ),
  isBackupCompleted: json['isBackupCompleted'] as bool? ?? false,
  lastSyncedRevision: (json['lastSyncedRevision'] as num?)?.toInt(),
  peerSyncCursors: (json['peerSyncCursors'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, (e as num).toInt()),
  ),
  masterPasswordStrength: json['masterPasswordStrength'] as String?,
  lastMasterPasswordChange: json['lastMasterPasswordChange'] as String?,
  masterPasswordReminderDays: (json['masterPasswordReminderDays'] as num?)
      ?.toInt(),
  masterPasswordReminderShownAt:
      json['masterPasswordReminderShownAt'] as String?,
  cloudBackupFolderPath: json['cloudBackupFolderPath'] as String?,
  lastCloudBackupAt: json['lastCloudBackupAt'] as String?,
  cloudBackupRetentionCount: (json['cloudBackupRetentionCount'] as num?)
      ?.toInt(),
  crossDeviceAutofillEnabled: json['crossDeviceAutofillEnabled'] as bool?,
  crossDeviceAutofillRequireConfirmation:
      json['crossDeviceAutofillRequireConfirmation'] as bool?,
  clipboardClearEnabled: json['clipboardClearEnabled'] as bool?,
  clipboardClearSeconds: (json['clipboardClearSeconds'] as num?)?.toInt(),
  clipboardClearMode: json['clipboardClearMode'] as String?,
  crossDeviceAutofillBackgroundEnabled:
      json['crossDeviceAutofillBackgroundEnabled'] as bool?,
  notificationsEnabled: json['notificationsEnabled'] as bool?,
  securityNotificationsEnabled: json['securityNotificationsEnabled'] as bool?,
  syncNotificationsEnabled: json['syncNotificationsEnabled'] as bool?,
  remindersNotificationsEnabled: json['remindersNotificationsEnabled'] as bool?,
  hibpLeakAlertEnabled: json['hibpLeakAlertEnabled'] as bool?,
  weakReusedAlertEnabled: json['weakReusedAlertEnabled'] as bool?,
  masterPasswordReminderEnabled: json['masterPasswordReminderEnabled'] as bool?,
  pairingRequestAlertEnabled: json['pairingRequestAlertEnabled'] as bool?,
  legacyInactivityWarningEnabled:
      json['legacyInactivityWarningEnabled'] as bool?,
  legacyActivationAlertEnabled: json['legacyActivationAlertEnabled'] as bool?,
  syncCompletedAlertEnabled: json['syncCompletedAlertEnabled'] as bool?,
  cloudBackupReminderEnabled: json['cloudBackupReminderEnabled'] as bool?,
  hibpCheckIntervalHours: (json['hibpCheckIntervalHours'] as num?)?.toInt(),
  weakReusedReminderIntervalHours:
      (json['weakReusedReminderIntervalHours'] as num?)?.toInt(),
  cloudBackupReminderDays: (json['cloudBackupReminderDays'] as num?)?.toInt(),
  quietHoursEnabled: json['quietHoursEnabled'] as bool?,
  quietHoursStartMinutes: (json['quietHoursStartMinutes'] as num?)?.toInt(),
  quietHoursEndMinutes: (json['quietHoursEndMinutes'] as num?)?.toInt(),
  securityPreset: json['securityPreset'] as String?,
  showAdvancedSettings: json['showAdvancedSettings'] as bool?,
);

Map<String, dynamic> _$AppSettingsDtoToJson(
  AppSettingsDto instance,
) => <String, dynamic>{
  'autoLockSeconds': ?instance.autoLockSeconds,
  'biometricsEnabled': ?instance.biometricsEnabled,
  'theme': ?instance.theme,
  'accentColor': ?instance.accentColor,
  'locale': ?instance.locale,
  'bottomNavSections': ?instance.bottomNavSections,
  'generatorDefaults': ?instance.generatorDefaults?.toJson(),
  'passphraseDefaults': ?instance.passphraseDefaults?.toJson(),
  'lockOnBackground': ?instance.lockOnBackground,
  'closeToTray': ?instance.closeToTray,
  'screenshotProtectionEnabled': ?instance.screenshotProtectionEnabled,
  'privacyCoverEnabled': ?instance.privacyCoverEnabled,
  'secureKeyboardEnabled': ?instance.secureKeyboardEnabled,
  'autofillEnabled': ?instance.autofillEnabled,
  'autostartEnabled': ?instance.autostartEnabled,
  'deviceAlias': ?instance.deviceAlias,
  'deviceIcon': ?instance.deviceIcon,
  'hotkeys': ?instance.hotkeys?.map((k, e) => MapEntry(k, e.toJson())),
  'isBackupCompleted': instance.isBackupCompleted,
  'lastSyncedRevision': ?instance.lastSyncedRevision,
  'peerSyncCursors': ?instance.peerSyncCursors,
  'masterPasswordStrength': ?instance.masterPasswordStrength,
  'lastMasterPasswordChange': ?instance.lastMasterPasswordChange,
  'masterPasswordReminderDays': ?instance.masterPasswordReminderDays,
  'masterPasswordReminderShownAt': ?instance.masterPasswordReminderShownAt,
  'cloudBackupFolderPath': ?instance.cloudBackupFolderPath,
  'lastCloudBackupAt': ?instance.lastCloudBackupAt,
  'cloudBackupRetentionCount': ?instance.cloudBackupRetentionCount,
  'crossDeviceAutofillEnabled': ?instance.crossDeviceAutofillEnabled,
  'crossDeviceAutofillRequireConfirmation':
      ?instance.crossDeviceAutofillRequireConfirmation,
  'clipboardClearEnabled': ?instance.clipboardClearEnabled,
  'clipboardClearSeconds': ?instance.clipboardClearSeconds,
  'clipboardClearMode': ?instance.clipboardClearMode,
  'crossDeviceAutofillBackgroundEnabled':
      ?instance.crossDeviceAutofillBackgroundEnabled,
  'notificationsEnabled': ?instance.notificationsEnabled,
  'securityNotificationsEnabled': ?instance.securityNotificationsEnabled,
  'syncNotificationsEnabled': ?instance.syncNotificationsEnabled,
  'remindersNotificationsEnabled': ?instance.remindersNotificationsEnabled,
  'hibpLeakAlertEnabled': ?instance.hibpLeakAlertEnabled,
  'weakReusedAlertEnabled': ?instance.weakReusedAlertEnabled,
  'masterPasswordReminderEnabled': ?instance.masterPasswordReminderEnabled,
  'pairingRequestAlertEnabled': ?instance.pairingRequestAlertEnabled,
  'legacyInactivityWarningEnabled': ?instance.legacyInactivityWarningEnabled,
  'legacyActivationAlertEnabled': ?instance.legacyActivationAlertEnabled,
  'syncCompletedAlertEnabled': ?instance.syncCompletedAlertEnabled,
  'cloudBackupReminderEnabled': ?instance.cloudBackupReminderEnabled,
  'hibpCheckIntervalHours': ?instance.hibpCheckIntervalHours,
  'weakReusedReminderIntervalHours': ?instance.weakReusedReminderIntervalHours,
  'cloudBackupReminderDays': ?instance.cloudBackupReminderDays,
  'quietHoursEnabled': ?instance.quietHoursEnabled,
  'quietHoursStartMinutes': ?instance.quietHoursStartMinutes,
  'quietHoursEndMinutes': ?instance.quietHoursEndMinutes,
  'securityPreset': ?instance.securityPreset,
  'showAdvancedSettings': ?instance.showAdvancedSettings,
};
