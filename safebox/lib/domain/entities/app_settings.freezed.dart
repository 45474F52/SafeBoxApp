// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppSettings {

 Duration? get autoLockTimeout; bool get biometricsEnabled; AppThemeMode get theme; AppAccentColor get accentColor; String? get locale; List<NavSection> get bottomNavSections; bool get lockOnBackground; bool get closeToTray; bool get screenshotProtectionEnabled; bool get privacyCoverEnabled; bool get secureKeyboardEnabled; bool get autofillEnabled; bool get autostartEnabled; String get deviceAlias; DeviceIcon get deviceIcon; Map<HotkeyAction, HotKeyConfig> get hotkeys; GeneratorDefaults get generatorDefaults; PassphraseDefaults get passphraseDefaults; bool get isBackupCompleted; int get lastSyncedRevision; Map<String, int> get peerSyncCursors; MasterPasswordStrength? get masterPasswordStrength; DateTime? get lastMasterPasswordChange; int get masterPasswordReminderDays; DateTime? get masterPasswordReminderShownAt; String? get cloudBackupFolderPath; DateTime? get lastCloudBackupAt; int get cloudBackupRetentionCount; bool get crossDeviceAutofillEnabled; bool get crossDeviceAutofillRequireConfirmation; bool get clipboardClearEnabled; int get clipboardClearSeconds; ClipboardClearMode get clipboardClearMode; bool get crossDeviceAutofillBackgroundEnabled; bool get notificationsEnabled; bool get securityNotificationsEnabled; bool get syncNotificationsEnabled; bool get remindersNotificationsEnabled; bool get hibpLeakAlertEnabled; bool get weakReusedAlertEnabled; bool get masterPasswordReminderEnabled; bool get pairingRequestAlertEnabled; bool get legacyInactivityWarningEnabled; bool get legacyActivationAlertEnabled; bool get syncCompletedAlertEnabled; bool get cloudBackupReminderEnabled; int get hibpCheckIntervalHours; int get weakReusedReminderIntervalHours; int get cloudBackupReminderDays; bool get quietHoursEnabled; int? get quietHoursStartMinutes; int? get quietHoursEndMinutes; SecurityPreset get securityPreset; bool get showAdvancedSettings;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.autoLockTimeout, _this.autoLockTimeout) || other.autoLockTimeout == _this.autoLockTimeout)&&(identical(other.biometricsEnabled, _this.biometricsEnabled) || other.biometricsEnabled == _this.biometricsEnabled)&&(identical(other.theme, _this.theme) || other.theme == _this.theme)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.locale, _this.locale) || other.locale == _this.locale)&&const DeepCollectionEquality().equals(other.bottomNavSections, _this.bottomNavSections)&&(identical(other.lockOnBackground, _this.lockOnBackground) || other.lockOnBackground == _this.lockOnBackground)&&(identical(other.closeToTray, _this.closeToTray) || other.closeToTray == _this.closeToTray)&&(identical(other.screenshotProtectionEnabled, _this.screenshotProtectionEnabled) || other.screenshotProtectionEnabled == _this.screenshotProtectionEnabled)&&(identical(other.privacyCoverEnabled, _this.privacyCoverEnabled) || other.privacyCoverEnabled == _this.privacyCoverEnabled)&&(identical(other.secureKeyboardEnabled, _this.secureKeyboardEnabled) || other.secureKeyboardEnabled == _this.secureKeyboardEnabled)&&(identical(other.autofillEnabled, _this.autofillEnabled) || other.autofillEnabled == _this.autofillEnabled)&&(identical(other.autostartEnabled, _this.autostartEnabled) || other.autostartEnabled == _this.autostartEnabled)&&(identical(other.deviceAlias, _this.deviceAlias) || other.deviceAlias == _this.deviceAlias)&&(identical(other.deviceIcon, _this.deviceIcon) || other.deviceIcon == _this.deviceIcon)&&const DeepCollectionEquality().equals(other.hotkeys, _this.hotkeys)&&(identical(other.generatorDefaults, _this.generatorDefaults) || other.generatorDefaults == _this.generatorDefaults)&&(identical(other.passphraseDefaults, _this.passphraseDefaults) || other.passphraseDefaults == _this.passphraseDefaults)&&(identical(other.isBackupCompleted, _this.isBackupCompleted) || other.isBackupCompleted == _this.isBackupCompleted)&&(identical(other.lastSyncedRevision, _this.lastSyncedRevision) || other.lastSyncedRevision == _this.lastSyncedRevision)&&const DeepCollectionEquality().equals(other.peerSyncCursors, _this.peerSyncCursors)&&(identical(other.masterPasswordStrength, _this.masterPasswordStrength) || other.masterPasswordStrength == _this.masterPasswordStrength)&&(identical(other.lastMasterPasswordChange, _this.lastMasterPasswordChange) || other.lastMasterPasswordChange == _this.lastMasterPasswordChange)&&(identical(other.masterPasswordReminderDays, _this.masterPasswordReminderDays) || other.masterPasswordReminderDays == _this.masterPasswordReminderDays)&&(identical(other.masterPasswordReminderShownAt, _this.masterPasswordReminderShownAt) || other.masterPasswordReminderShownAt == _this.masterPasswordReminderShownAt)&&(identical(other.cloudBackupFolderPath, _this.cloudBackupFolderPath) || other.cloudBackupFolderPath == _this.cloudBackupFolderPath)&&(identical(other.lastCloudBackupAt, _this.lastCloudBackupAt) || other.lastCloudBackupAt == _this.lastCloudBackupAt)&&(identical(other.cloudBackupRetentionCount, _this.cloudBackupRetentionCount) || other.cloudBackupRetentionCount == _this.cloudBackupRetentionCount)&&(identical(other.crossDeviceAutofillEnabled, _this.crossDeviceAutofillEnabled) || other.crossDeviceAutofillEnabled == _this.crossDeviceAutofillEnabled)&&(identical(other.crossDeviceAutofillRequireConfirmation, _this.crossDeviceAutofillRequireConfirmation) || other.crossDeviceAutofillRequireConfirmation == _this.crossDeviceAutofillRequireConfirmation)&&(identical(other.clipboardClearEnabled, _this.clipboardClearEnabled) || other.clipboardClearEnabled == _this.clipboardClearEnabled)&&(identical(other.clipboardClearSeconds, _this.clipboardClearSeconds) || other.clipboardClearSeconds == _this.clipboardClearSeconds)&&(identical(other.clipboardClearMode, _this.clipboardClearMode) || other.clipboardClearMode == _this.clipboardClearMode)&&(identical(other.crossDeviceAutofillBackgroundEnabled, _this.crossDeviceAutofillBackgroundEnabled) || other.crossDeviceAutofillBackgroundEnabled == _this.crossDeviceAutofillBackgroundEnabled)&&(identical(other.notificationsEnabled, _this.notificationsEnabled) || other.notificationsEnabled == _this.notificationsEnabled)&&(identical(other.securityNotificationsEnabled, _this.securityNotificationsEnabled) || other.securityNotificationsEnabled == _this.securityNotificationsEnabled)&&(identical(other.syncNotificationsEnabled, _this.syncNotificationsEnabled) || other.syncNotificationsEnabled == _this.syncNotificationsEnabled)&&(identical(other.remindersNotificationsEnabled, _this.remindersNotificationsEnabled) || other.remindersNotificationsEnabled == _this.remindersNotificationsEnabled)&&(identical(other.hibpLeakAlertEnabled, _this.hibpLeakAlertEnabled) || other.hibpLeakAlertEnabled == _this.hibpLeakAlertEnabled)&&(identical(other.weakReusedAlertEnabled, _this.weakReusedAlertEnabled) || other.weakReusedAlertEnabled == _this.weakReusedAlertEnabled)&&(identical(other.masterPasswordReminderEnabled, _this.masterPasswordReminderEnabled) || other.masterPasswordReminderEnabled == _this.masterPasswordReminderEnabled)&&(identical(other.pairingRequestAlertEnabled, _this.pairingRequestAlertEnabled) || other.pairingRequestAlertEnabled == _this.pairingRequestAlertEnabled)&&(identical(other.legacyInactivityWarningEnabled, _this.legacyInactivityWarningEnabled) || other.legacyInactivityWarningEnabled == _this.legacyInactivityWarningEnabled)&&(identical(other.legacyActivationAlertEnabled, _this.legacyActivationAlertEnabled) || other.legacyActivationAlertEnabled == _this.legacyActivationAlertEnabled)&&(identical(other.syncCompletedAlertEnabled, _this.syncCompletedAlertEnabled) || other.syncCompletedAlertEnabled == _this.syncCompletedAlertEnabled)&&(identical(other.cloudBackupReminderEnabled, _this.cloudBackupReminderEnabled) || other.cloudBackupReminderEnabled == _this.cloudBackupReminderEnabled)&&(identical(other.hibpCheckIntervalHours, _this.hibpCheckIntervalHours) || other.hibpCheckIntervalHours == _this.hibpCheckIntervalHours)&&(identical(other.weakReusedReminderIntervalHours, _this.weakReusedReminderIntervalHours) || other.weakReusedReminderIntervalHours == _this.weakReusedReminderIntervalHours)&&(identical(other.cloudBackupReminderDays, _this.cloudBackupReminderDays) || other.cloudBackupReminderDays == _this.cloudBackupReminderDays)&&(identical(other.quietHoursEnabled, _this.quietHoursEnabled) || other.quietHoursEnabled == _this.quietHoursEnabled)&&(identical(other.quietHoursStartMinutes, _this.quietHoursStartMinutes) || other.quietHoursStartMinutes == _this.quietHoursStartMinutes)&&(identical(other.quietHoursEndMinutes, _this.quietHoursEndMinutes) || other.quietHoursEndMinutes == _this.quietHoursEndMinutes)&&(identical(other.securityPreset, _this.securityPreset) || other.securityPreset == _this.securityPreset)&&(identical(other.showAdvancedSettings, _this.showAdvancedSettings) || other.showAdvancedSettings == _this.showAdvancedSettings));
}


@override
int get hashCode {
  final _this = this as AppSettings;
  return Object.hashAll([runtimeType,_this.autoLockTimeout,_this.biometricsEnabled,_this.theme,_this.accentColor,_this.locale,const DeepCollectionEquality().hash(_this.bottomNavSections),_this.lockOnBackground,_this.closeToTray,_this.screenshotProtectionEnabled,_this.privacyCoverEnabled,_this.secureKeyboardEnabled,_this.autofillEnabled,_this.autostartEnabled,_this.deviceAlias,_this.deviceIcon,const DeepCollectionEquality().hash(_this.hotkeys),_this.generatorDefaults,_this.passphraseDefaults,_this.isBackupCompleted,_this.lastSyncedRevision,const DeepCollectionEquality().hash(_this.peerSyncCursors),_this.masterPasswordStrength,_this.lastMasterPasswordChange,_this.masterPasswordReminderDays,_this.masterPasswordReminderShownAt,_this.cloudBackupFolderPath,_this.lastCloudBackupAt,_this.cloudBackupRetentionCount,_this.crossDeviceAutofillEnabled,_this.crossDeviceAutofillRequireConfirmation,_this.clipboardClearEnabled,_this.clipboardClearSeconds,_this.clipboardClearMode,_this.crossDeviceAutofillBackgroundEnabled,_this.notificationsEnabled,_this.securityNotificationsEnabled,_this.syncNotificationsEnabled,_this.remindersNotificationsEnabled,_this.hibpLeakAlertEnabled,_this.weakReusedAlertEnabled,_this.masterPasswordReminderEnabled,_this.pairingRequestAlertEnabled,_this.legacyInactivityWarningEnabled,_this.legacyActivationAlertEnabled,_this.syncCompletedAlertEnabled,_this.cloudBackupReminderEnabled,_this.hibpCheckIntervalHours,_this.weakReusedReminderIntervalHours,_this.cloudBackupReminderDays,_this.quietHoursEnabled,_this.quietHoursStartMinutes,_this.quietHoursEndMinutes,_this.securityPreset,_this.showAdvancedSettings]);
}

@override
String toString() {
  final _this = this as AppSettings;
  return 'AppSettings(autoLockTimeout: ${_this.autoLockTimeout}, biometricsEnabled: ${_this.biometricsEnabled}, theme: ${_this.theme}, accentColor: ${_this.accentColor}, locale: ${_this.locale}, bottomNavSections: ${_this.bottomNavSections}, lockOnBackground: ${_this.lockOnBackground}, closeToTray: ${_this.closeToTray}, screenshotProtectionEnabled: ${_this.screenshotProtectionEnabled}, privacyCoverEnabled: ${_this.privacyCoverEnabled}, secureKeyboardEnabled: ${_this.secureKeyboardEnabled}, autofillEnabled: ${_this.autofillEnabled}, autostartEnabled: ${_this.autostartEnabled}, deviceAlias: ${_this.deviceAlias}, deviceIcon: ${_this.deviceIcon}, hotkeys: ${_this.hotkeys}, generatorDefaults: ${_this.generatorDefaults}, passphraseDefaults: ${_this.passphraseDefaults}, isBackupCompleted: ${_this.isBackupCompleted}, lastSyncedRevision: ${_this.lastSyncedRevision}, peerSyncCursors: ${_this.peerSyncCursors}, masterPasswordStrength: ${_this.masterPasswordStrength}, lastMasterPasswordChange: ${_this.lastMasterPasswordChange}, masterPasswordReminderDays: ${_this.masterPasswordReminderDays}, masterPasswordReminderShownAt: ${_this.masterPasswordReminderShownAt}, cloudBackupFolderPath: ${_this.cloudBackupFolderPath}, lastCloudBackupAt: ${_this.lastCloudBackupAt}, cloudBackupRetentionCount: ${_this.cloudBackupRetentionCount}, crossDeviceAutofillEnabled: ${_this.crossDeviceAutofillEnabled}, crossDeviceAutofillRequireConfirmation: ${_this.crossDeviceAutofillRequireConfirmation}, clipboardClearEnabled: ${_this.clipboardClearEnabled}, clipboardClearSeconds: ${_this.clipboardClearSeconds}, clipboardClearMode: ${_this.clipboardClearMode}, crossDeviceAutofillBackgroundEnabled: ${_this.crossDeviceAutofillBackgroundEnabled}, notificationsEnabled: ${_this.notificationsEnabled}, securityNotificationsEnabled: ${_this.securityNotificationsEnabled}, syncNotificationsEnabled: ${_this.syncNotificationsEnabled}, remindersNotificationsEnabled: ${_this.remindersNotificationsEnabled}, hibpLeakAlertEnabled: ${_this.hibpLeakAlertEnabled}, weakReusedAlertEnabled: ${_this.weakReusedAlertEnabled}, masterPasswordReminderEnabled: ${_this.masterPasswordReminderEnabled}, pairingRequestAlertEnabled: ${_this.pairingRequestAlertEnabled}, legacyInactivityWarningEnabled: ${_this.legacyInactivityWarningEnabled}, legacyActivationAlertEnabled: ${_this.legacyActivationAlertEnabled}, syncCompletedAlertEnabled: ${_this.syncCompletedAlertEnabled}, cloudBackupReminderEnabled: ${_this.cloudBackupReminderEnabled}, hibpCheckIntervalHours: ${_this.hibpCheckIntervalHours}, weakReusedReminderIntervalHours: ${_this.weakReusedReminderIntervalHours}, cloudBackupReminderDays: ${_this.cloudBackupReminderDays}, quietHoursEnabled: ${_this.quietHoursEnabled}, quietHoursStartMinutes: ${_this.quietHoursStartMinutes}, quietHoursEndMinutes: ${_this.quietHoursEndMinutes}, securityPreset: ${_this.securityPreset}, showAdvancedSettings: ${_this.showAdvancedSettings})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 Duration? autoLockTimeout, bool biometricsEnabled, AppThemeMode theme, AppAccentColor accentColor, String? locale, List<NavSection> bottomNavSections, bool lockOnBackground, bool closeToTray, bool screenshotProtectionEnabled, bool privacyCoverEnabled, bool secureKeyboardEnabled, bool autofillEnabled, bool autostartEnabled, String deviceAlias, DeviceIcon deviceIcon, Map<HotkeyAction, HotKeyConfig> hotkeys, GeneratorDefaults generatorDefaults, PassphraseDefaults passphraseDefaults, bool isBackupCompleted, int lastSyncedRevision, Map<String, int> peerSyncCursors, MasterPasswordStrength? masterPasswordStrength, DateTime? lastMasterPasswordChange, int masterPasswordReminderDays, DateTime? masterPasswordReminderShownAt, String? cloudBackupFolderPath, DateTime? lastCloudBackupAt, int cloudBackupRetentionCount, bool crossDeviceAutofillEnabled, bool crossDeviceAutofillRequireConfirmation, bool clipboardClearEnabled, int clipboardClearSeconds, ClipboardClearMode clipboardClearMode, bool crossDeviceAutofillBackgroundEnabled, bool notificationsEnabled, bool securityNotificationsEnabled, bool syncNotificationsEnabled, bool remindersNotificationsEnabled, bool hibpLeakAlertEnabled, bool weakReusedAlertEnabled, bool masterPasswordReminderEnabled, bool pairingRequestAlertEnabled, bool legacyInactivityWarningEnabled, bool legacyActivationAlertEnabled, bool syncCompletedAlertEnabled, bool cloudBackupReminderEnabled, int hibpCheckIntervalHours, int weakReusedReminderIntervalHours, int cloudBackupReminderDays, bool quietHoursEnabled, int? quietHoursStartMinutes, int? quietHoursEndMinutes, SecurityPreset securityPreset, bool showAdvancedSettings
});


$GeneratorDefaultsCopyWith<$Res> get generatorDefaults;$PassphraseDefaultsCopyWith<$Res> get passphraseDefaults;

}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? autoLockTimeout = freezed,Object? biometricsEnabled = null,Object? theme = null,Object? accentColor = null,Object? locale = freezed,Object? bottomNavSections = null,Object? lockOnBackground = null,Object? closeToTray = null,Object? screenshotProtectionEnabled = null,Object? privacyCoverEnabled = null,Object? secureKeyboardEnabled = null,Object? autofillEnabled = null,Object? autostartEnabled = null,Object? deviceAlias = null,Object? deviceIcon = null,Object? hotkeys = null,Object? generatorDefaults = null,Object? passphraseDefaults = null,Object? isBackupCompleted = null,Object? lastSyncedRevision = null,Object? peerSyncCursors = null,Object? masterPasswordStrength = freezed,Object? lastMasterPasswordChange = freezed,Object? masterPasswordReminderDays = null,Object? masterPasswordReminderShownAt = freezed,Object? cloudBackupFolderPath = freezed,Object? lastCloudBackupAt = freezed,Object? cloudBackupRetentionCount = null,Object? crossDeviceAutofillEnabled = null,Object? crossDeviceAutofillRequireConfirmation = null,Object? clipboardClearEnabled = null,Object? clipboardClearSeconds = null,Object? clipboardClearMode = null,Object? crossDeviceAutofillBackgroundEnabled = null,Object? notificationsEnabled = null,Object? securityNotificationsEnabled = null,Object? syncNotificationsEnabled = null,Object? remindersNotificationsEnabled = null,Object? hibpLeakAlertEnabled = null,Object? weakReusedAlertEnabled = null,Object? masterPasswordReminderEnabled = null,Object? pairingRequestAlertEnabled = null,Object? legacyInactivityWarningEnabled = null,Object? legacyActivationAlertEnabled = null,Object? syncCompletedAlertEnabled = null,Object? cloudBackupReminderEnabled = null,Object? hibpCheckIntervalHours = null,Object? weakReusedReminderIntervalHours = null,Object? cloudBackupReminderDays = null,Object? quietHoursEnabled = null,Object? quietHoursStartMinutes = freezed,Object? quietHoursEndMinutes = freezed,Object? securityPreset = null,Object? showAdvancedSettings = null,}) {
  return _then(AppSettings(
autoLockTimeout: freezed == autoLockTimeout ? _self.autoLockTimeout : autoLockTimeout // ignore: cast_nullable_to_non_nullable
as Duration?,biometricsEnabled: null == biometricsEnabled ? _self.biometricsEnabled : biometricsEnabled // ignore: cast_nullable_to_non_nullable
as bool,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as AppThemeMode,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as AppAccentColor,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,bottomNavSections: null == bottomNavSections ? _self.bottomNavSections : bottomNavSections // ignore: cast_nullable_to_non_nullable
as List<NavSection>,lockOnBackground: null == lockOnBackground ? _self.lockOnBackground : lockOnBackground // ignore: cast_nullable_to_non_nullable
as bool,closeToTray: null == closeToTray ? _self.closeToTray : closeToTray // ignore: cast_nullable_to_non_nullable
as bool,screenshotProtectionEnabled: null == screenshotProtectionEnabled ? _self.screenshotProtectionEnabled : screenshotProtectionEnabled // ignore: cast_nullable_to_non_nullable
as bool,privacyCoverEnabled: null == privacyCoverEnabled ? _self.privacyCoverEnabled : privacyCoverEnabled // ignore: cast_nullable_to_non_nullable
as bool,secureKeyboardEnabled: null == secureKeyboardEnabled ? _self.secureKeyboardEnabled : secureKeyboardEnabled // ignore: cast_nullable_to_non_nullable
as bool,autofillEnabled: null == autofillEnabled ? _self.autofillEnabled : autofillEnabled // ignore: cast_nullable_to_non_nullable
as bool,autostartEnabled: null == autostartEnabled ? _self.autostartEnabled : autostartEnabled // ignore: cast_nullable_to_non_nullable
as bool,deviceAlias: null == deviceAlias ? _self.deviceAlias : deviceAlias // ignore: cast_nullable_to_non_nullable
as String,deviceIcon: null == deviceIcon ? _self.deviceIcon : deviceIcon // ignore: cast_nullable_to_non_nullable
as DeviceIcon,hotkeys: null == hotkeys ? _self.hotkeys : hotkeys // ignore: cast_nullable_to_non_nullable
as Map<HotkeyAction, HotKeyConfig>,generatorDefaults: null == generatorDefaults ? _self.generatorDefaults : generatorDefaults // ignore: cast_nullable_to_non_nullable
as GeneratorDefaults,passphraseDefaults: null == passphraseDefaults ? _self.passphraseDefaults : passphraseDefaults // ignore: cast_nullable_to_non_nullable
as PassphraseDefaults,isBackupCompleted: null == isBackupCompleted ? _self.isBackupCompleted : isBackupCompleted // ignore: cast_nullable_to_non_nullable
as bool,lastSyncedRevision: null == lastSyncedRevision ? _self.lastSyncedRevision : lastSyncedRevision // ignore: cast_nullable_to_non_nullable
as int,peerSyncCursors: null == peerSyncCursors ? _self.peerSyncCursors : peerSyncCursors // ignore: cast_nullable_to_non_nullable
as Map<String, int>,masterPasswordStrength: freezed == masterPasswordStrength ? _self.masterPasswordStrength : masterPasswordStrength // ignore: cast_nullable_to_non_nullable
as MasterPasswordStrength?,lastMasterPasswordChange: freezed == lastMasterPasswordChange ? _self.lastMasterPasswordChange : lastMasterPasswordChange // ignore: cast_nullable_to_non_nullable
as DateTime?,masterPasswordReminderDays: null == masterPasswordReminderDays ? _self.masterPasswordReminderDays : masterPasswordReminderDays // ignore: cast_nullable_to_non_nullable
as int,masterPasswordReminderShownAt: freezed == masterPasswordReminderShownAt ? _self.masterPasswordReminderShownAt : masterPasswordReminderShownAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cloudBackupFolderPath: freezed == cloudBackupFolderPath ? _self.cloudBackupFolderPath : cloudBackupFolderPath // ignore: cast_nullable_to_non_nullable
as String?,lastCloudBackupAt: freezed == lastCloudBackupAt ? _self.lastCloudBackupAt : lastCloudBackupAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cloudBackupRetentionCount: null == cloudBackupRetentionCount ? _self.cloudBackupRetentionCount : cloudBackupRetentionCount // ignore: cast_nullable_to_non_nullable
as int,crossDeviceAutofillEnabled: null == crossDeviceAutofillEnabled ? _self.crossDeviceAutofillEnabled : crossDeviceAutofillEnabled // ignore: cast_nullable_to_non_nullable
as bool,crossDeviceAutofillRequireConfirmation: null == crossDeviceAutofillRequireConfirmation ? _self.crossDeviceAutofillRequireConfirmation : crossDeviceAutofillRequireConfirmation // ignore: cast_nullable_to_non_nullable
as bool,clipboardClearEnabled: null == clipboardClearEnabled ? _self.clipboardClearEnabled : clipboardClearEnabled // ignore: cast_nullable_to_non_nullable
as bool,clipboardClearSeconds: null == clipboardClearSeconds ? _self.clipboardClearSeconds : clipboardClearSeconds // ignore: cast_nullable_to_non_nullable
as int,clipboardClearMode: null == clipboardClearMode ? _self.clipboardClearMode : clipboardClearMode // ignore: cast_nullable_to_non_nullable
as ClipboardClearMode,crossDeviceAutofillBackgroundEnabled: null == crossDeviceAutofillBackgroundEnabled ? _self.crossDeviceAutofillBackgroundEnabled : crossDeviceAutofillBackgroundEnabled // ignore: cast_nullable_to_non_nullable
as bool,notificationsEnabled: null == notificationsEnabled ? _self.notificationsEnabled : notificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,securityNotificationsEnabled: null == securityNotificationsEnabled ? _self.securityNotificationsEnabled : securityNotificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,syncNotificationsEnabled: null == syncNotificationsEnabled ? _self.syncNotificationsEnabled : syncNotificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,remindersNotificationsEnabled: null == remindersNotificationsEnabled ? _self.remindersNotificationsEnabled : remindersNotificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,hibpLeakAlertEnabled: null == hibpLeakAlertEnabled ? _self.hibpLeakAlertEnabled : hibpLeakAlertEnabled // ignore: cast_nullable_to_non_nullable
as bool,weakReusedAlertEnabled: null == weakReusedAlertEnabled ? _self.weakReusedAlertEnabled : weakReusedAlertEnabled // ignore: cast_nullable_to_non_nullable
as bool,masterPasswordReminderEnabled: null == masterPasswordReminderEnabled ? _self.masterPasswordReminderEnabled : masterPasswordReminderEnabled // ignore: cast_nullable_to_non_nullable
as bool,pairingRequestAlertEnabled: null == pairingRequestAlertEnabled ? _self.pairingRequestAlertEnabled : pairingRequestAlertEnabled // ignore: cast_nullable_to_non_nullable
as bool,legacyInactivityWarningEnabled: null == legacyInactivityWarningEnabled ? _self.legacyInactivityWarningEnabled : legacyInactivityWarningEnabled // ignore: cast_nullable_to_non_nullable
as bool,legacyActivationAlertEnabled: null == legacyActivationAlertEnabled ? _self.legacyActivationAlertEnabled : legacyActivationAlertEnabled // ignore: cast_nullable_to_non_nullable
as bool,syncCompletedAlertEnabled: null == syncCompletedAlertEnabled ? _self.syncCompletedAlertEnabled : syncCompletedAlertEnabled // ignore: cast_nullable_to_non_nullable
as bool,cloudBackupReminderEnabled: null == cloudBackupReminderEnabled ? _self.cloudBackupReminderEnabled : cloudBackupReminderEnabled // ignore: cast_nullable_to_non_nullable
as bool,hibpCheckIntervalHours: null == hibpCheckIntervalHours ? _self.hibpCheckIntervalHours : hibpCheckIntervalHours // ignore: cast_nullable_to_non_nullable
as int,weakReusedReminderIntervalHours: null == weakReusedReminderIntervalHours ? _self.weakReusedReminderIntervalHours : weakReusedReminderIntervalHours // ignore: cast_nullable_to_non_nullable
as int,cloudBackupReminderDays: null == cloudBackupReminderDays ? _self.cloudBackupReminderDays : cloudBackupReminderDays // ignore: cast_nullable_to_non_nullable
as int,quietHoursEnabled: null == quietHoursEnabled ? _self.quietHoursEnabled : quietHoursEnabled // ignore: cast_nullable_to_non_nullable
as bool,quietHoursStartMinutes: freezed == quietHoursStartMinutes ? _self.quietHoursStartMinutes : quietHoursStartMinutes // ignore: cast_nullable_to_non_nullable
as int?,quietHoursEndMinutes: freezed == quietHoursEndMinutes ? _self.quietHoursEndMinutes : quietHoursEndMinutes // ignore: cast_nullable_to_non_nullable
as int?,securityPreset: null == securityPreset ? _self.securityPreset : securityPreset // ignore: cast_nullable_to_non_nullable
as SecurityPreset,showAdvancedSettings: null == showAdvancedSettings ? _self.showAdvancedSettings : showAdvancedSettings // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeneratorDefaultsCopyWith<$Res> get generatorDefaults {
  
  return $GeneratorDefaultsCopyWith<$Res>(_self.generatorDefaults, (value) {
    return _then(_self.copyWith(generatorDefaults: value));
  });
}/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PassphraseDefaultsCopyWith<$Res> get passphraseDefaults {
  
  return $PassphraseDefaultsCopyWith<$Res>(_self.passphraseDefaults, (value) {
    return _then(_self.copyWith(passphraseDefaults: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Duration? autoLockTimeout,  bool biometricsEnabled,  AppThemeMode theme,  AppAccentColor accentColor,  String? locale,  List<NavSection> bottomNavSections,  bool lockOnBackground,  bool closeToTray,  bool screenshotProtectionEnabled,  bool privacyCoverEnabled,  bool secureKeyboardEnabled,  bool autofillEnabled,  bool autostartEnabled,  String deviceAlias,  DeviceIcon deviceIcon,  Map<HotkeyAction, HotKeyConfig> hotkeys,  GeneratorDefaults generatorDefaults,  PassphraseDefaults passphraseDefaults,  bool isBackupCompleted,  int lastSyncedRevision,  Map<String, int> peerSyncCursors,  MasterPasswordStrength? masterPasswordStrength,  DateTime? lastMasterPasswordChange,  int masterPasswordReminderDays,  DateTime? masterPasswordReminderShownAt,  String? cloudBackupFolderPath,  DateTime? lastCloudBackupAt,  int cloudBackupRetentionCount,  bool crossDeviceAutofillEnabled,  bool crossDeviceAutofillRequireConfirmation,  bool clipboardClearEnabled,  int clipboardClearSeconds,  ClipboardClearMode clipboardClearMode,  bool crossDeviceAutofillBackgroundEnabled,  bool notificationsEnabled,  bool securityNotificationsEnabled,  bool syncNotificationsEnabled,  bool remindersNotificationsEnabled,  bool hibpLeakAlertEnabled,  bool weakReusedAlertEnabled,  bool masterPasswordReminderEnabled,  bool pairingRequestAlertEnabled,  bool legacyInactivityWarningEnabled,  bool legacyActivationAlertEnabled,  bool syncCompletedAlertEnabled,  bool cloudBackupReminderEnabled,  int hibpCheckIntervalHours,  int weakReusedReminderIntervalHours,  int cloudBackupReminderDays,  bool quietHoursEnabled,  int? quietHoursStartMinutes,  int? quietHoursEndMinutes,  SecurityPreset securityPreset,  bool showAdvancedSettings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.autoLockTimeout,_that.biometricsEnabled,_that.theme,_that.accentColor,_that.locale,_that.bottomNavSections,_that.lockOnBackground,_that.closeToTray,_that.screenshotProtectionEnabled,_that.privacyCoverEnabled,_that.secureKeyboardEnabled,_that.autofillEnabled,_that.autostartEnabled,_that.deviceAlias,_that.deviceIcon,_that.hotkeys,_that.generatorDefaults,_that.passphraseDefaults,_that.isBackupCompleted,_that.lastSyncedRevision,_that.peerSyncCursors,_that.masterPasswordStrength,_that.lastMasterPasswordChange,_that.masterPasswordReminderDays,_that.masterPasswordReminderShownAt,_that.cloudBackupFolderPath,_that.lastCloudBackupAt,_that.cloudBackupRetentionCount,_that.crossDeviceAutofillEnabled,_that.crossDeviceAutofillRequireConfirmation,_that.clipboardClearEnabled,_that.clipboardClearSeconds,_that.clipboardClearMode,_that.crossDeviceAutofillBackgroundEnabled,_that.notificationsEnabled,_that.securityNotificationsEnabled,_that.syncNotificationsEnabled,_that.remindersNotificationsEnabled,_that.hibpLeakAlertEnabled,_that.weakReusedAlertEnabled,_that.masterPasswordReminderEnabled,_that.pairingRequestAlertEnabled,_that.legacyInactivityWarningEnabled,_that.legacyActivationAlertEnabled,_that.syncCompletedAlertEnabled,_that.cloudBackupReminderEnabled,_that.hibpCheckIntervalHours,_that.weakReusedReminderIntervalHours,_that.cloudBackupReminderDays,_that.quietHoursEnabled,_that.quietHoursStartMinutes,_that.quietHoursEndMinutes,_that.securityPreset,_that.showAdvancedSettings);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Duration? autoLockTimeout,  bool biometricsEnabled,  AppThemeMode theme,  AppAccentColor accentColor,  String? locale,  List<NavSection> bottomNavSections,  bool lockOnBackground,  bool closeToTray,  bool screenshotProtectionEnabled,  bool privacyCoverEnabled,  bool secureKeyboardEnabled,  bool autofillEnabled,  bool autostartEnabled,  String deviceAlias,  DeviceIcon deviceIcon,  Map<HotkeyAction, HotKeyConfig> hotkeys,  GeneratorDefaults generatorDefaults,  PassphraseDefaults passphraseDefaults,  bool isBackupCompleted,  int lastSyncedRevision,  Map<String, int> peerSyncCursors,  MasterPasswordStrength? masterPasswordStrength,  DateTime? lastMasterPasswordChange,  int masterPasswordReminderDays,  DateTime? masterPasswordReminderShownAt,  String? cloudBackupFolderPath,  DateTime? lastCloudBackupAt,  int cloudBackupRetentionCount,  bool crossDeviceAutofillEnabled,  bool crossDeviceAutofillRequireConfirmation,  bool clipboardClearEnabled,  int clipboardClearSeconds,  ClipboardClearMode clipboardClearMode,  bool crossDeviceAutofillBackgroundEnabled,  bool notificationsEnabled,  bool securityNotificationsEnabled,  bool syncNotificationsEnabled,  bool remindersNotificationsEnabled,  bool hibpLeakAlertEnabled,  bool weakReusedAlertEnabled,  bool masterPasswordReminderEnabled,  bool pairingRequestAlertEnabled,  bool legacyInactivityWarningEnabled,  bool legacyActivationAlertEnabled,  bool syncCompletedAlertEnabled,  bool cloudBackupReminderEnabled,  int hibpCheckIntervalHours,  int weakReusedReminderIntervalHours,  int cloudBackupReminderDays,  bool quietHoursEnabled,  int? quietHoursStartMinutes,  int? quietHoursEndMinutes,  SecurityPreset securityPreset,  bool showAdvancedSettings)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.autoLockTimeout,_that.biometricsEnabled,_that.theme,_that.accentColor,_that.locale,_that.bottomNavSections,_that.lockOnBackground,_that.closeToTray,_that.screenshotProtectionEnabled,_that.privacyCoverEnabled,_that.secureKeyboardEnabled,_that.autofillEnabled,_that.autostartEnabled,_that.deviceAlias,_that.deviceIcon,_that.hotkeys,_that.generatorDefaults,_that.passphraseDefaults,_that.isBackupCompleted,_that.lastSyncedRevision,_that.peerSyncCursors,_that.masterPasswordStrength,_that.lastMasterPasswordChange,_that.masterPasswordReminderDays,_that.masterPasswordReminderShownAt,_that.cloudBackupFolderPath,_that.lastCloudBackupAt,_that.cloudBackupRetentionCount,_that.crossDeviceAutofillEnabled,_that.crossDeviceAutofillRequireConfirmation,_that.clipboardClearEnabled,_that.clipboardClearSeconds,_that.clipboardClearMode,_that.crossDeviceAutofillBackgroundEnabled,_that.notificationsEnabled,_that.securityNotificationsEnabled,_that.syncNotificationsEnabled,_that.remindersNotificationsEnabled,_that.hibpLeakAlertEnabled,_that.weakReusedAlertEnabled,_that.masterPasswordReminderEnabled,_that.pairingRequestAlertEnabled,_that.legacyInactivityWarningEnabled,_that.legacyActivationAlertEnabled,_that.syncCompletedAlertEnabled,_that.cloudBackupReminderEnabled,_that.hibpCheckIntervalHours,_that.weakReusedReminderIntervalHours,_that.cloudBackupReminderDays,_that.quietHoursEnabled,_that.quietHoursStartMinutes,_that.quietHoursEndMinutes,_that.securityPreset,_that.showAdvancedSettings);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Duration? autoLockTimeout,  bool biometricsEnabled,  AppThemeMode theme,  AppAccentColor accentColor,  String? locale,  List<NavSection> bottomNavSections,  bool lockOnBackground,  bool closeToTray,  bool screenshotProtectionEnabled,  bool privacyCoverEnabled,  bool secureKeyboardEnabled,  bool autofillEnabled,  bool autostartEnabled,  String deviceAlias,  DeviceIcon deviceIcon,  Map<HotkeyAction, HotKeyConfig> hotkeys,  GeneratorDefaults generatorDefaults,  PassphraseDefaults passphraseDefaults,  bool isBackupCompleted,  int lastSyncedRevision,  Map<String, int> peerSyncCursors,  MasterPasswordStrength? masterPasswordStrength,  DateTime? lastMasterPasswordChange,  int masterPasswordReminderDays,  DateTime? masterPasswordReminderShownAt,  String? cloudBackupFolderPath,  DateTime? lastCloudBackupAt,  int cloudBackupRetentionCount,  bool crossDeviceAutofillEnabled,  bool crossDeviceAutofillRequireConfirmation,  bool clipboardClearEnabled,  int clipboardClearSeconds,  ClipboardClearMode clipboardClearMode,  bool crossDeviceAutofillBackgroundEnabled,  bool notificationsEnabled,  bool securityNotificationsEnabled,  bool syncNotificationsEnabled,  bool remindersNotificationsEnabled,  bool hibpLeakAlertEnabled,  bool weakReusedAlertEnabled,  bool masterPasswordReminderEnabled,  bool pairingRequestAlertEnabled,  bool legacyInactivityWarningEnabled,  bool legacyActivationAlertEnabled,  bool syncCompletedAlertEnabled,  bool cloudBackupReminderEnabled,  int hibpCheckIntervalHours,  int weakReusedReminderIntervalHours,  int cloudBackupReminderDays,  bool quietHoursEnabled,  int? quietHoursStartMinutes,  int? quietHoursEndMinutes,  SecurityPreset securityPreset,  bool showAdvancedSettings)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.autoLockTimeout,_that.biometricsEnabled,_that.theme,_that.accentColor,_that.locale,_that.bottomNavSections,_that.lockOnBackground,_that.closeToTray,_that.screenshotProtectionEnabled,_that.privacyCoverEnabled,_that.secureKeyboardEnabled,_that.autofillEnabled,_that.autostartEnabled,_that.deviceAlias,_that.deviceIcon,_that.hotkeys,_that.generatorDefaults,_that.passphraseDefaults,_that.isBackupCompleted,_that.lastSyncedRevision,_that.peerSyncCursors,_that.masterPasswordStrength,_that.lastMasterPasswordChange,_that.masterPasswordReminderDays,_that.masterPasswordReminderShownAt,_that.cloudBackupFolderPath,_that.lastCloudBackupAt,_that.cloudBackupRetentionCount,_that.crossDeviceAutofillEnabled,_that.crossDeviceAutofillRequireConfirmation,_that.clipboardClearEnabled,_that.clipboardClearSeconds,_that.clipboardClearMode,_that.crossDeviceAutofillBackgroundEnabled,_that.notificationsEnabled,_that.securityNotificationsEnabled,_that.syncNotificationsEnabled,_that.remindersNotificationsEnabled,_that.hibpLeakAlertEnabled,_that.weakReusedAlertEnabled,_that.masterPasswordReminderEnabled,_that.pairingRequestAlertEnabled,_that.legacyInactivityWarningEnabled,_that.legacyActivationAlertEnabled,_that.syncCompletedAlertEnabled,_that.cloudBackupReminderEnabled,_that.hibpCheckIntervalHours,_that.weakReusedReminderIntervalHours,_that.cloudBackupReminderDays,_that.quietHoursEnabled,_that.quietHoursStartMinutes,_that.quietHoursEndMinutes,_that.securityPreset,_that.showAdvancedSettings);case _:
  return null;

}
}

}

/// @nodoc


class _AppSettings implements AppSettings {
  const _AppSettings({this.autoLockTimeout = const Duration(minutes: 5), this.biometricsEnabled = false, this.theme = AppThemeMode.system, this.accentColor = AppAccentColor.purple, this.locale,  List<NavSection> bottomNavSections = NavSection.defaultBottomBar, this.lockOnBackground = true, this.closeToTray = true, this.screenshotProtectionEnabled = true, this.privacyCoverEnabled = true, this.secureKeyboardEnabled = true, this.autofillEnabled = false, this.autostartEnabled = false, this.deviceAlias = "localhost", this.deviceIcon = DeviceIcon.auto,  Map<HotkeyAction, HotKeyConfig> hotkeys = HotkeysDefaults.configs, this.generatorDefaults = const GeneratorDefaults(), this.passphraseDefaults = const PassphraseDefaults(), this.isBackupCompleted = false, this.lastSyncedRevision = 0,  Map<String, int> peerSyncCursors = const <String, int>{}, this.masterPasswordStrength, this.lastMasterPasswordChange, this.masterPasswordReminderDays = 180, this.masterPasswordReminderShownAt, this.cloudBackupFolderPath, this.lastCloudBackupAt, this.cloudBackupRetentionCount = 5, this.crossDeviceAutofillEnabled = false, this.crossDeviceAutofillRequireConfirmation = true, this.clipboardClearEnabled = false, this.clipboardClearSeconds = 30, this.clipboardClearMode = ClipboardClearMode.safe, this.crossDeviceAutofillBackgroundEnabled = false, this.notificationsEnabled = true, this.securityNotificationsEnabled = true, this.syncNotificationsEnabled = true, this.remindersNotificationsEnabled = true, this.hibpLeakAlertEnabled = true, this.weakReusedAlertEnabled = true, this.masterPasswordReminderEnabled = true, this.pairingRequestAlertEnabled = true, this.legacyInactivityWarningEnabled = true, this.legacyActivationAlertEnabled = true, this.syncCompletedAlertEnabled = true, this.cloudBackupReminderEnabled = true, this.hibpCheckIntervalHours = 0, this.weakReusedReminderIntervalHours = 168, this.cloudBackupReminderDays = 30, this.quietHoursEnabled = false, this.quietHoursStartMinutes, this.quietHoursEndMinutes, this.securityPreset = SecurityPreset.custom, this.showAdvancedSettings = false}): _bottomNavSections = bottomNavSections,_hotkeys = hotkeys,_peerSyncCursors = peerSyncCursors;
  

@override@JsonKey() final  Duration? autoLockTimeout;
@override@JsonKey() final  bool biometricsEnabled;
@override@JsonKey() final  AppThemeMode theme;
@override@JsonKey() final  AppAccentColor accentColor;
@override final  String? locale;
 final  List<NavSection> _bottomNavSections;
@override@JsonKey() List<NavSection> get bottomNavSections {
  if (_bottomNavSections is EqualUnmodifiableListView) return _bottomNavSections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bottomNavSections);
}

@override@JsonKey() final  bool lockOnBackground;
@override@JsonKey() final  bool closeToTray;
@override@JsonKey() final  bool screenshotProtectionEnabled;
@override@JsonKey() final  bool privacyCoverEnabled;
@override@JsonKey() final  bool secureKeyboardEnabled;
@override@JsonKey() final  bool autofillEnabled;
@override@JsonKey() final  bool autostartEnabled;
@override@JsonKey() final  String deviceAlias;
@override@JsonKey() final  DeviceIcon deviceIcon;
 final  Map<HotkeyAction, HotKeyConfig> _hotkeys;
@override@JsonKey() Map<HotkeyAction, HotKeyConfig> get hotkeys {
  if (_hotkeys is EqualUnmodifiableMapView) return _hotkeys;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_hotkeys);
}

@override@JsonKey() final  GeneratorDefaults generatorDefaults;
@override@JsonKey() final  PassphraseDefaults passphraseDefaults;
@override@JsonKey() final  bool isBackupCompleted;
@override@JsonKey() final  int lastSyncedRevision;
 final  Map<String, int> _peerSyncCursors;
@override@JsonKey() Map<String, int> get peerSyncCursors {
  if (_peerSyncCursors is EqualUnmodifiableMapView) return _peerSyncCursors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_peerSyncCursors);
}

@override final  MasterPasswordStrength? masterPasswordStrength;
@override final  DateTime? lastMasterPasswordChange;
@override@JsonKey() final  int masterPasswordReminderDays;
@override final  DateTime? masterPasswordReminderShownAt;
@override final  String? cloudBackupFolderPath;
@override final  DateTime? lastCloudBackupAt;
@override@JsonKey() final  int cloudBackupRetentionCount;
@override@JsonKey() final  bool crossDeviceAutofillEnabled;
@override@JsonKey() final  bool crossDeviceAutofillRequireConfirmation;
@override@JsonKey() final  bool clipboardClearEnabled;
@override@JsonKey() final  int clipboardClearSeconds;
@override@JsonKey() final  ClipboardClearMode clipboardClearMode;
@override@JsonKey() final  bool crossDeviceAutofillBackgroundEnabled;
@override@JsonKey() final  bool notificationsEnabled;
@override@JsonKey() final  bool securityNotificationsEnabled;
@override@JsonKey() final  bool syncNotificationsEnabled;
@override@JsonKey() final  bool remindersNotificationsEnabled;
@override@JsonKey() final  bool hibpLeakAlertEnabled;
@override@JsonKey() final  bool weakReusedAlertEnabled;
@override@JsonKey() final  bool masterPasswordReminderEnabled;
@override@JsonKey() final  bool pairingRequestAlertEnabled;
@override@JsonKey() final  bool legacyInactivityWarningEnabled;
@override@JsonKey() final  bool legacyActivationAlertEnabled;
@override@JsonKey() final  bool syncCompletedAlertEnabled;
@override@JsonKey() final  bool cloudBackupReminderEnabled;
@override@JsonKey() final  int hibpCheckIntervalHours;
@override@JsonKey() final  int weakReusedReminderIntervalHours;
@override@JsonKey() final  int cloudBackupReminderDays;
@override@JsonKey() final  bool quietHoursEnabled;
@override final  int? quietHoursStartMinutes;
@override final  int? quietHoursEndMinutes;
@override@JsonKey() final  SecurityPreset securityPreset;
@override@JsonKey() final  bool showAdvancedSettings;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.autoLockTimeout, autoLockTimeout) || other.autoLockTimeout == autoLockTimeout)&&(identical(other.biometricsEnabled, biometricsEnabled) || other.biometricsEnabled == biometricsEnabled)&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.locale, locale) || other.locale == locale)&&const DeepCollectionEquality().equals(other.bottomNavSections, _bottomNavSections)&&(identical(other.lockOnBackground, lockOnBackground) || other.lockOnBackground == lockOnBackground)&&(identical(other.closeToTray, closeToTray) || other.closeToTray == closeToTray)&&(identical(other.screenshotProtectionEnabled, screenshotProtectionEnabled) || other.screenshotProtectionEnabled == screenshotProtectionEnabled)&&(identical(other.privacyCoverEnabled, privacyCoverEnabled) || other.privacyCoverEnabled == privacyCoverEnabled)&&(identical(other.secureKeyboardEnabled, secureKeyboardEnabled) || other.secureKeyboardEnabled == secureKeyboardEnabled)&&(identical(other.autofillEnabled, autofillEnabled) || other.autofillEnabled == autofillEnabled)&&(identical(other.autostartEnabled, autostartEnabled) || other.autostartEnabled == autostartEnabled)&&(identical(other.deviceAlias, deviceAlias) || other.deviceAlias == deviceAlias)&&(identical(other.deviceIcon, deviceIcon) || other.deviceIcon == deviceIcon)&&const DeepCollectionEquality().equals(other.hotkeys, _hotkeys)&&(identical(other.generatorDefaults, generatorDefaults) || other.generatorDefaults == generatorDefaults)&&(identical(other.passphraseDefaults, passphraseDefaults) || other.passphraseDefaults == passphraseDefaults)&&(identical(other.isBackupCompleted, isBackupCompleted) || other.isBackupCompleted == isBackupCompleted)&&(identical(other.lastSyncedRevision, lastSyncedRevision) || other.lastSyncedRevision == lastSyncedRevision)&&const DeepCollectionEquality().equals(other.peerSyncCursors, _peerSyncCursors)&&(identical(other.masterPasswordStrength, masterPasswordStrength) || other.masterPasswordStrength == masterPasswordStrength)&&(identical(other.lastMasterPasswordChange, lastMasterPasswordChange) || other.lastMasterPasswordChange == lastMasterPasswordChange)&&(identical(other.masterPasswordReminderDays, masterPasswordReminderDays) || other.masterPasswordReminderDays == masterPasswordReminderDays)&&(identical(other.masterPasswordReminderShownAt, masterPasswordReminderShownAt) || other.masterPasswordReminderShownAt == masterPasswordReminderShownAt)&&(identical(other.cloudBackupFolderPath, cloudBackupFolderPath) || other.cloudBackupFolderPath == cloudBackupFolderPath)&&(identical(other.lastCloudBackupAt, lastCloudBackupAt) || other.lastCloudBackupAt == lastCloudBackupAt)&&(identical(other.cloudBackupRetentionCount, cloudBackupRetentionCount) || other.cloudBackupRetentionCount == cloudBackupRetentionCount)&&(identical(other.crossDeviceAutofillEnabled, crossDeviceAutofillEnabled) || other.crossDeviceAutofillEnabled == crossDeviceAutofillEnabled)&&(identical(other.crossDeviceAutofillRequireConfirmation, crossDeviceAutofillRequireConfirmation) || other.crossDeviceAutofillRequireConfirmation == crossDeviceAutofillRequireConfirmation)&&(identical(other.clipboardClearEnabled, clipboardClearEnabled) || other.clipboardClearEnabled == clipboardClearEnabled)&&(identical(other.clipboardClearSeconds, clipboardClearSeconds) || other.clipboardClearSeconds == clipboardClearSeconds)&&(identical(other.clipboardClearMode, clipboardClearMode) || other.clipboardClearMode == clipboardClearMode)&&(identical(other.crossDeviceAutofillBackgroundEnabled, crossDeviceAutofillBackgroundEnabled) || other.crossDeviceAutofillBackgroundEnabled == crossDeviceAutofillBackgroundEnabled)&&(identical(other.notificationsEnabled, notificationsEnabled) || other.notificationsEnabled == notificationsEnabled)&&(identical(other.securityNotificationsEnabled, securityNotificationsEnabled) || other.securityNotificationsEnabled == securityNotificationsEnabled)&&(identical(other.syncNotificationsEnabled, syncNotificationsEnabled) || other.syncNotificationsEnabled == syncNotificationsEnabled)&&(identical(other.remindersNotificationsEnabled, remindersNotificationsEnabled) || other.remindersNotificationsEnabled == remindersNotificationsEnabled)&&(identical(other.hibpLeakAlertEnabled, hibpLeakAlertEnabled) || other.hibpLeakAlertEnabled == hibpLeakAlertEnabled)&&(identical(other.weakReusedAlertEnabled, weakReusedAlertEnabled) || other.weakReusedAlertEnabled == weakReusedAlertEnabled)&&(identical(other.masterPasswordReminderEnabled, masterPasswordReminderEnabled) || other.masterPasswordReminderEnabled == masterPasswordReminderEnabled)&&(identical(other.pairingRequestAlertEnabled, pairingRequestAlertEnabled) || other.pairingRequestAlertEnabled == pairingRequestAlertEnabled)&&(identical(other.legacyInactivityWarningEnabled, legacyInactivityWarningEnabled) || other.legacyInactivityWarningEnabled == legacyInactivityWarningEnabled)&&(identical(other.legacyActivationAlertEnabled, legacyActivationAlertEnabled) || other.legacyActivationAlertEnabled == legacyActivationAlertEnabled)&&(identical(other.syncCompletedAlertEnabled, syncCompletedAlertEnabled) || other.syncCompletedAlertEnabled == syncCompletedAlertEnabled)&&(identical(other.cloudBackupReminderEnabled, cloudBackupReminderEnabled) || other.cloudBackupReminderEnabled == cloudBackupReminderEnabled)&&(identical(other.hibpCheckIntervalHours, hibpCheckIntervalHours) || other.hibpCheckIntervalHours == hibpCheckIntervalHours)&&(identical(other.weakReusedReminderIntervalHours, weakReusedReminderIntervalHours) || other.weakReusedReminderIntervalHours == weakReusedReminderIntervalHours)&&(identical(other.cloudBackupReminderDays, cloudBackupReminderDays) || other.cloudBackupReminderDays == cloudBackupReminderDays)&&(identical(other.quietHoursEnabled, quietHoursEnabled) || other.quietHoursEnabled == quietHoursEnabled)&&(identical(other.quietHoursStartMinutes, quietHoursStartMinutes) || other.quietHoursStartMinutes == quietHoursStartMinutes)&&(identical(other.quietHoursEndMinutes, quietHoursEndMinutes) || other.quietHoursEndMinutes == quietHoursEndMinutes)&&(identical(other.securityPreset, securityPreset) || other.securityPreset == securityPreset)&&(identical(other.showAdvancedSettings, showAdvancedSettings) || other.showAdvancedSettings == showAdvancedSettings));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,autoLockTimeout,biometricsEnabled,theme,accentColor,locale,const DeepCollectionEquality().hash(_bottomNavSections),lockOnBackground,closeToTray,screenshotProtectionEnabled,privacyCoverEnabled,secureKeyboardEnabled,autofillEnabled,autostartEnabled,deviceAlias,deviceIcon,const DeepCollectionEquality().hash(_hotkeys),generatorDefaults,passphraseDefaults,isBackupCompleted,lastSyncedRevision,const DeepCollectionEquality().hash(_peerSyncCursors),masterPasswordStrength,lastMasterPasswordChange,masterPasswordReminderDays,masterPasswordReminderShownAt,cloudBackupFolderPath,lastCloudBackupAt,cloudBackupRetentionCount,crossDeviceAutofillEnabled,crossDeviceAutofillRequireConfirmation,clipboardClearEnabled,clipboardClearSeconds,clipboardClearMode,crossDeviceAutofillBackgroundEnabled,notificationsEnabled,securityNotificationsEnabled,syncNotificationsEnabled,remindersNotificationsEnabled,hibpLeakAlertEnabled,weakReusedAlertEnabled,masterPasswordReminderEnabled,pairingRequestAlertEnabled,legacyInactivityWarningEnabled,legacyActivationAlertEnabled,syncCompletedAlertEnabled,cloudBackupReminderEnabled,hibpCheckIntervalHours,weakReusedReminderIntervalHours,cloudBackupReminderDays,quietHoursEnabled,quietHoursStartMinutes,quietHoursEndMinutes,securityPreset,showAdvancedSettings]);
}

@override
String toString() {
    return 'AppSettings(autoLockTimeout: $autoLockTimeout, biometricsEnabled: $biometricsEnabled, theme: $theme, accentColor: $accentColor, locale: $locale, bottomNavSections: $bottomNavSections, lockOnBackground: $lockOnBackground, closeToTray: $closeToTray, screenshotProtectionEnabled: $screenshotProtectionEnabled, privacyCoverEnabled: $privacyCoverEnabled, secureKeyboardEnabled: $secureKeyboardEnabled, autofillEnabled: $autofillEnabled, autostartEnabled: $autostartEnabled, deviceAlias: $deviceAlias, deviceIcon: $deviceIcon, hotkeys: $hotkeys, generatorDefaults: $generatorDefaults, passphraseDefaults: $passphraseDefaults, isBackupCompleted: $isBackupCompleted, lastSyncedRevision: $lastSyncedRevision, peerSyncCursors: $peerSyncCursors, masterPasswordStrength: $masterPasswordStrength, lastMasterPasswordChange: $lastMasterPasswordChange, masterPasswordReminderDays: $masterPasswordReminderDays, masterPasswordReminderShownAt: $masterPasswordReminderShownAt, cloudBackupFolderPath: $cloudBackupFolderPath, lastCloudBackupAt: $lastCloudBackupAt, cloudBackupRetentionCount: $cloudBackupRetentionCount, crossDeviceAutofillEnabled: $crossDeviceAutofillEnabled, crossDeviceAutofillRequireConfirmation: $crossDeviceAutofillRequireConfirmation, clipboardClearEnabled: $clipboardClearEnabled, clipboardClearSeconds: $clipboardClearSeconds, clipboardClearMode: $clipboardClearMode, crossDeviceAutofillBackgroundEnabled: $crossDeviceAutofillBackgroundEnabled, notificationsEnabled: $notificationsEnabled, securityNotificationsEnabled: $securityNotificationsEnabled, syncNotificationsEnabled: $syncNotificationsEnabled, remindersNotificationsEnabled: $remindersNotificationsEnabled, hibpLeakAlertEnabled: $hibpLeakAlertEnabled, weakReusedAlertEnabled: $weakReusedAlertEnabled, masterPasswordReminderEnabled: $masterPasswordReminderEnabled, pairingRequestAlertEnabled: $pairingRequestAlertEnabled, legacyInactivityWarningEnabled: $legacyInactivityWarningEnabled, legacyActivationAlertEnabled: $legacyActivationAlertEnabled, syncCompletedAlertEnabled: $syncCompletedAlertEnabled, cloudBackupReminderEnabled: $cloudBackupReminderEnabled, hibpCheckIntervalHours: $hibpCheckIntervalHours, weakReusedReminderIntervalHours: $weakReusedReminderIntervalHours, cloudBackupReminderDays: $cloudBackupReminderDays, quietHoursEnabled: $quietHoursEnabled, quietHoursStartMinutes: $quietHoursStartMinutes, quietHoursEndMinutes: $quietHoursEndMinutes, securityPreset: $securityPreset, showAdvancedSettings: $showAdvancedSettings)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 Duration? autoLockTimeout, bool biometricsEnabled, AppThemeMode theme, AppAccentColor accentColor, String? locale, List<NavSection> bottomNavSections, bool lockOnBackground, bool closeToTray, bool screenshotProtectionEnabled, bool privacyCoverEnabled, bool secureKeyboardEnabled, bool autofillEnabled, bool autostartEnabled, String deviceAlias, DeviceIcon deviceIcon, Map<HotkeyAction, HotKeyConfig> hotkeys, GeneratorDefaults generatorDefaults, PassphraseDefaults passphraseDefaults, bool isBackupCompleted, int lastSyncedRevision, Map<String, int> peerSyncCursors, MasterPasswordStrength? masterPasswordStrength, DateTime? lastMasterPasswordChange, int masterPasswordReminderDays, DateTime? masterPasswordReminderShownAt, String? cloudBackupFolderPath, DateTime? lastCloudBackupAt, int cloudBackupRetentionCount, bool crossDeviceAutofillEnabled, bool crossDeviceAutofillRequireConfirmation, bool clipboardClearEnabled, int clipboardClearSeconds, ClipboardClearMode clipboardClearMode, bool crossDeviceAutofillBackgroundEnabled, bool notificationsEnabled, bool securityNotificationsEnabled, bool syncNotificationsEnabled, bool remindersNotificationsEnabled, bool hibpLeakAlertEnabled, bool weakReusedAlertEnabled, bool masterPasswordReminderEnabled, bool pairingRequestAlertEnabled, bool legacyInactivityWarningEnabled, bool legacyActivationAlertEnabled, bool syncCompletedAlertEnabled, bool cloudBackupReminderEnabled, int hibpCheckIntervalHours, int weakReusedReminderIntervalHours, int cloudBackupReminderDays, bool quietHoursEnabled, int? quietHoursStartMinutes, int? quietHoursEndMinutes, SecurityPreset securityPreset, bool showAdvancedSettings
});


@override $GeneratorDefaultsCopyWith<$Res> get generatorDefaults;@override $PassphraseDefaultsCopyWith<$Res> get passphraseDefaults;

}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? autoLockTimeout = freezed,Object? biometricsEnabled = null,Object? theme = null,Object? accentColor = null,Object? locale = freezed,Object? bottomNavSections = null,Object? lockOnBackground = null,Object? closeToTray = null,Object? screenshotProtectionEnabled = null,Object? privacyCoverEnabled = null,Object? secureKeyboardEnabled = null,Object? autofillEnabled = null,Object? autostartEnabled = null,Object? deviceAlias = null,Object? deviceIcon = null,Object? hotkeys = null,Object? generatorDefaults = null,Object? passphraseDefaults = null,Object? isBackupCompleted = null,Object? lastSyncedRevision = null,Object? peerSyncCursors = null,Object? masterPasswordStrength = freezed,Object? lastMasterPasswordChange = freezed,Object? masterPasswordReminderDays = null,Object? masterPasswordReminderShownAt = freezed,Object? cloudBackupFolderPath = freezed,Object? lastCloudBackupAt = freezed,Object? cloudBackupRetentionCount = null,Object? crossDeviceAutofillEnabled = null,Object? crossDeviceAutofillRequireConfirmation = null,Object? clipboardClearEnabled = null,Object? clipboardClearSeconds = null,Object? clipboardClearMode = null,Object? crossDeviceAutofillBackgroundEnabled = null,Object? notificationsEnabled = null,Object? securityNotificationsEnabled = null,Object? syncNotificationsEnabled = null,Object? remindersNotificationsEnabled = null,Object? hibpLeakAlertEnabled = null,Object? weakReusedAlertEnabled = null,Object? masterPasswordReminderEnabled = null,Object? pairingRequestAlertEnabled = null,Object? legacyInactivityWarningEnabled = null,Object? legacyActivationAlertEnabled = null,Object? syncCompletedAlertEnabled = null,Object? cloudBackupReminderEnabled = null,Object? hibpCheckIntervalHours = null,Object? weakReusedReminderIntervalHours = null,Object? cloudBackupReminderDays = null,Object? quietHoursEnabled = null,Object? quietHoursStartMinutes = freezed,Object? quietHoursEndMinutes = freezed,Object? securityPreset = null,Object? showAdvancedSettings = null,}) {
  return _then(_AppSettings(
autoLockTimeout: freezed == autoLockTimeout ? _self.autoLockTimeout : autoLockTimeout // ignore: cast_nullable_to_non_nullable
as Duration?,biometricsEnabled: null == biometricsEnabled ? _self.biometricsEnabled : biometricsEnabled // ignore: cast_nullable_to_non_nullable
as bool,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as AppThemeMode,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as AppAccentColor,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,bottomNavSections: null == bottomNavSections ? _self._bottomNavSections : bottomNavSections // ignore: cast_nullable_to_non_nullable
as List<NavSection>,lockOnBackground: null == lockOnBackground ? _self.lockOnBackground : lockOnBackground // ignore: cast_nullable_to_non_nullable
as bool,closeToTray: null == closeToTray ? _self.closeToTray : closeToTray // ignore: cast_nullable_to_non_nullable
as bool,screenshotProtectionEnabled: null == screenshotProtectionEnabled ? _self.screenshotProtectionEnabled : screenshotProtectionEnabled // ignore: cast_nullable_to_non_nullable
as bool,privacyCoverEnabled: null == privacyCoverEnabled ? _self.privacyCoverEnabled : privacyCoverEnabled // ignore: cast_nullable_to_non_nullable
as bool,secureKeyboardEnabled: null == secureKeyboardEnabled ? _self.secureKeyboardEnabled : secureKeyboardEnabled // ignore: cast_nullable_to_non_nullable
as bool,autofillEnabled: null == autofillEnabled ? _self.autofillEnabled : autofillEnabled // ignore: cast_nullable_to_non_nullable
as bool,autostartEnabled: null == autostartEnabled ? _self.autostartEnabled : autostartEnabled // ignore: cast_nullable_to_non_nullable
as bool,deviceAlias: null == deviceAlias ? _self.deviceAlias : deviceAlias // ignore: cast_nullable_to_non_nullable
as String,deviceIcon: null == deviceIcon ? _self.deviceIcon : deviceIcon // ignore: cast_nullable_to_non_nullable
as DeviceIcon,hotkeys: null == hotkeys ? _self._hotkeys : hotkeys // ignore: cast_nullable_to_non_nullable
as Map<HotkeyAction, HotKeyConfig>,generatorDefaults: null == generatorDefaults ? _self.generatorDefaults : generatorDefaults // ignore: cast_nullable_to_non_nullable
as GeneratorDefaults,passphraseDefaults: null == passphraseDefaults ? _self.passphraseDefaults : passphraseDefaults // ignore: cast_nullable_to_non_nullable
as PassphraseDefaults,isBackupCompleted: null == isBackupCompleted ? _self.isBackupCompleted : isBackupCompleted // ignore: cast_nullable_to_non_nullable
as bool,lastSyncedRevision: null == lastSyncedRevision ? _self.lastSyncedRevision : lastSyncedRevision // ignore: cast_nullable_to_non_nullable
as int,peerSyncCursors: null == peerSyncCursors ? _self._peerSyncCursors : peerSyncCursors // ignore: cast_nullable_to_non_nullable
as Map<String, int>,masterPasswordStrength: freezed == masterPasswordStrength ? _self.masterPasswordStrength : masterPasswordStrength // ignore: cast_nullable_to_non_nullable
as MasterPasswordStrength?,lastMasterPasswordChange: freezed == lastMasterPasswordChange ? _self.lastMasterPasswordChange : lastMasterPasswordChange // ignore: cast_nullable_to_non_nullable
as DateTime?,masterPasswordReminderDays: null == masterPasswordReminderDays ? _self.masterPasswordReminderDays : masterPasswordReminderDays // ignore: cast_nullable_to_non_nullable
as int,masterPasswordReminderShownAt: freezed == masterPasswordReminderShownAt ? _self.masterPasswordReminderShownAt : masterPasswordReminderShownAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cloudBackupFolderPath: freezed == cloudBackupFolderPath ? _self.cloudBackupFolderPath : cloudBackupFolderPath // ignore: cast_nullable_to_non_nullable
as String?,lastCloudBackupAt: freezed == lastCloudBackupAt ? _self.lastCloudBackupAt : lastCloudBackupAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cloudBackupRetentionCount: null == cloudBackupRetentionCount ? _self.cloudBackupRetentionCount : cloudBackupRetentionCount // ignore: cast_nullable_to_non_nullable
as int,crossDeviceAutofillEnabled: null == crossDeviceAutofillEnabled ? _self.crossDeviceAutofillEnabled : crossDeviceAutofillEnabled // ignore: cast_nullable_to_non_nullable
as bool,crossDeviceAutofillRequireConfirmation: null == crossDeviceAutofillRequireConfirmation ? _self.crossDeviceAutofillRequireConfirmation : crossDeviceAutofillRequireConfirmation // ignore: cast_nullable_to_non_nullable
as bool,clipboardClearEnabled: null == clipboardClearEnabled ? _self.clipboardClearEnabled : clipboardClearEnabled // ignore: cast_nullable_to_non_nullable
as bool,clipboardClearSeconds: null == clipboardClearSeconds ? _self.clipboardClearSeconds : clipboardClearSeconds // ignore: cast_nullable_to_non_nullable
as int,clipboardClearMode: null == clipboardClearMode ? _self.clipboardClearMode : clipboardClearMode // ignore: cast_nullable_to_non_nullable
as ClipboardClearMode,crossDeviceAutofillBackgroundEnabled: null == crossDeviceAutofillBackgroundEnabled ? _self.crossDeviceAutofillBackgroundEnabled : crossDeviceAutofillBackgroundEnabled // ignore: cast_nullable_to_non_nullable
as bool,notificationsEnabled: null == notificationsEnabled ? _self.notificationsEnabled : notificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,securityNotificationsEnabled: null == securityNotificationsEnabled ? _self.securityNotificationsEnabled : securityNotificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,syncNotificationsEnabled: null == syncNotificationsEnabled ? _self.syncNotificationsEnabled : syncNotificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,remindersNotificationsEnabled: null == remindersNotificationsEnabled ? _self.remindersNotificationsEnabled : remindersNotificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,hibpLeakAlertEnabled: null == hibpLeakAlertEnabled ? _self.hibpLeakAlertEnabled : hibpLeakAlertEnabled // ignore: cast_nullable_to_non_nullable
as bool,weakReusedAlertEnabled: null == weakReusedAlertEnabled ? _self.weakReusedAlertEnabled : weakReusedAlertEnabled // ignore: cast_nullable_to_non_nullable
as bool,masterPasswordReminderEnabled: null == masterPasswordReminderEnabled ? _self.masterPasswordReminderEnabled : masterPasswordReminderEnabled // ignore: cast_nullable_to_non_nullable
as bool,pairingRequestAlertEnabled: null == pairingRequestAlertEnabled ? _self.pairingRequestAlertEnabled : pairingRequestAlertEnabled // ignore: cast_nullable_to_non_nullable
as bool,legacyInactivityWarningEnabled: null == legacyInactivityWarningEnabled ? _self.legacyInactivityWarningEnabled : legacyInactivityWarningEnabled // ignore: cast_nullable_to_non_nullable
as bool,legacyActivationAlertEnabled: null == legacyActivationAlertEnabled ? _self.legacyActivationAlertEnabled : legacyActivationAlertEnabled // ignore: cast_nullable_to_non_nullable
as bool,syncCompletedAlertEnabled: null == syncCompletedAlertEnabled ? _self.syncCompletedAlertEnabled : syncCompletedAlertEnabled // ignore: cast_nullable_to_non_nullable
as bool,cloudBackupReminderEnabled: null == cloudBackupReminderEnabled ? _self.cloudBackupReminderEnabled : cloudBackupReminderEnabled // ignore: cast_nullable_to_non_nullable
as bool,hibpCheckIntervalHours: null == hibpCheckIntervalHours ? _self.hibpCheckIntervalHours : hibpCheckIntervalHours // ignore: cast_nullable_to_non_nullable
as int,weakReusedReminderIntervalHours: null == weakReusedReminderIntervalHours ? _self.weakReusedReminderIntervalHours : weakReusedReminderIntervalHours // ignore: cast_nullable_to_non_nullable
as int,cloudBackupReminderDays: null == cloudBackupReminderDays ? _self.cloudBackupReminderDays : cloudBackupReminderDays // ignore: cast_nullable_to_non_nullable
as int,quietHoursEnabled: null == quietHoursEnabled ? _self.quietHoursEnabled : quietHoursEnabled // ignore: cast_nullable_to_non_nullable
as bool,quietHoursStartMinutes: freezed == quietHoursStartMinutes ? _self.quietHoursStartMinutes : quietHoursStartMinutes // ignore: cast_nullable_to_non_nullable
as int?,quietHoursEndMinutes: freezed == quietHoursEndMinutes ? _self.quietHoursEndMinutes : quietHoursEndMinutes // ignore: cast_nullable_to_non_nullable
as int?,securityPreset: null == securityPreset ? _self.securityPreset : securityPreset // ignore: cast_nullable_to_non_nullable
as SecurityPreset,showAdvancedSettings: null == showAdvancedSettings ? _self.showAdvancedSettings : showAdvancedSettings // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeneratorDefaultsCopyWith<$Res> get generatorDefaults {
  
  return $GeneratorDefaultsCopyWith<$Res>(_self.generatorDefaults, (value) {
    return _then(_self.copyWith(generatorDefaults: value));
  });
}/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PassphraseDefaultsCopyWith<$Res> get passphraseDefaults {
  
  return $PassphraseDefaultsCopyWith<$Res>(_self.passphraseDefaults, (value) {
    return _then(_self.copyWith(passphraseDefaults: value));
  });
}
}

// dart format on
