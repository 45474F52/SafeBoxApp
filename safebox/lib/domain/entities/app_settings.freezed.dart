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

 Duration? get autoLockTimeout; bool get biometricsEnabled; bool get enableHibpCheck; AppThemeMode get theme; AppAccentColor get accentColor; String? get locale; bool get lockOnBackground; bool get closeToTray; bool get screenshotProtectionEnabled; bool get secureKeyboardEnabled; bool get autofillEnabled; bool get autostartEnabled; String get deviceAlias; GeneratorDefaults get generatorDefaults; PassphraseDefaults get passphraseDefaults; bool get isBackupCompleted; int get lastSyncedRevision; Map<String, int> get peerSyncCursors; MasterPasswordStrength? get masterPasswordStrength; DateTime? get lastMasterPasswordChange; int get masterPasswordReminderDays; DateTime? get masterPasswordReminderShownAt;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.autoLockTimeout, _this.autoLockTimeout) || other.autoLockTimeout == _this.autoLockTimeout)&&(identical(other.biometricsEnabled, _this.biometricsEnabled) || other.biometricsEnabled == _this.biometricsEnabled)&&(identical(other.enableHibpCheck, _this.enableHibpCheck) || other.enableHibpCheck == _this.enableHibpCheck)&&(identical(other.theme, _this.theme) || other.theme == _this.theme)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.locale, _this.locale) || other.locale == _this.locale)&&(identical(other.lockOnBackground, _this.lockOnBackground) || other.lockOnBackground == _this.lockOnBackground)&&(identical(other.closeToTray, _this.closeToTray) || other.closeToTray == _this.closeToTray)&&(identical(other.screenshotProtectionEnabled, _this.screenshotProtectionEnabled) || other.screenshotProtectionEnabled == _this.screenshotProtectionEnabled)&&(identical(other.secureKeyboardEnabled, _this.secureKeyboardEnabled) || other.secureKeyboardEnabled == _this.secureKeyboardEnabled)&&(identical(other.autofillEnabled, _this.autofillEnabled) || other.autofillEnabled == _this.autofillEnabled)&&(identical(other.autostartEnabled, _this.autostartEnabled) || other.autostartEnabled == _this.autostartEnabled)&&(identical(other.deviceAlias, _this.deviceAlias) || other.deviceAlias == _this.deviceAlias)&&(identical(other.generatorDefaults, _this.generatorDefaults) || other.generatorDefaults == _this.generatorDefaults)&&(identical(other.passphraseDefaults, _this.passphraseDefaults) || other.passphraseDefaults == _this.passphraseDefaults)&&(identical(other.isBackupCompleted, _this.isBackupCompleted) || other.isBackupCompleted == _this.isBackupCompleted)&&(identical(other.lastSyncedRevision, _this.lastSyncedRevision) || other.lastSyncedRevision == _this.lastSyncedRevision)&&const DeepCollectionEquality().equals(other.peerSyncCursors, _this.peerSyncCursors)&&(identical(other.masterPasswordStrength, _this.masterPasswordStrength) || other.masterPasswordStrength == _this.masterPasswordStrength)&&(identical(other.lastMasterPasswordChange, _this.lastMasterPasswordChange) || other.lastMasterPasswordChange == _this.lastMasterPasswordChange)&&(identical(other.masterPasswordReminderDays, _this.masterPasswordReminderDays) || other.masterPasswordReminderDays == _this.masterPasswordReminderDays)&&(identical(other.masterPasswordReminderShownAt, _this.masterPasswordReminderShownAt) || other.masterPasswordReminderShownAt == _this.masterPasswordReminderShownAt));
}


@override
int get hashCode {
  final _this = this as AppSettings;
  return Object.hashAll([runtimeType,_this.autoLockTimeout,_this.biometricsEnabled,_this.enableHibpCheck,_this.theme,_this.accentColor,_this.locale,_this.lockOnBackground,_this.closeToTray,_this.screenshotProtectionEnabled,_this.secureKeyboardEnabled,_this.autofillEnabled,_this.autostartEnabled,_this.deviceAlias,_this.generatorDefaults,_this.passphraseDefaults,_this.isBackupCompleted,_this.lastSyncedRevision,const DeepCollectionEquality().hash(_this.peerSyncCursors),_this.masterPasswordStrength,_this.lastMasterPasswordChange,_this.masterPasswordReminderDays,_this.masterPasswordReminderShownAt]);
}

@override
String toString() {
  final _this = this as AppSettings;
  return 'AppSettings(autoLockTimeout: ${_this.autoLockTimeout}, biometricsEnabled: ${_this.biometricsEnabled}, enableHibpCheck: ${_this.enableHibpCheck}, theme: ${_this.theme}, accentColor: ${_this.accentColor}, locale: ${_this.locale}, lockOnBackground: ${_this.lockOnBackground}, closeToTray: ${_this.closeToTray}, screenshotProtectionEnabled: ${_this.screenshotProtectionEnabled}, secureKeyboardEnabled: ${_this.secureKeyboardEnabled}, autofillEnabled: ${_this.autofillEnabled}, autostartEnabled: ${_this.autostartEnabled}, deviceAlias: ${_this.deviceAlias}, generatorDefaults: ${_this.generatorDefaults}, passphraseDefaults: ${_this.passphraseDefaults}, isBackupCompleted: ${_this.isBackupCompleted}, lastSyncedRevision: ${_this.lastSyncedRevision}, peerSyncCursors: ${_this.peerSyncCursors}, masterPasswordStrength: ${_this.masterPasswordStrength}, lastMasterPasswordChange: ${_this.lastMasterPasswordChange}, masterPasswordReminderDays: ${_this.masterPasswordReminderDays}, masterPasswordReminderShownAt: ${_this.masterPasswordReminderShownAt})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 Duration? autoLockTimeout, bool biometricsEnabled, bool enableHibpCheck, AppThemeMode theme, AppAccentColor accentColor, String? locale, bool lockOnBackground, bool closeToTray, bool screenshotProtectionEnabled, bool secureKeyboardEnabled, bool autofillEnabled, bool autostartEnabled, String deviceAlias, GeneratorDefaults generatorDefaults, PassphraseDefaults passphraseDefaults, bool isBackupCompleted, int lastSyncedRevision, Map<String, int> peerSyncCursors, MasterPasswordStrength? masterPasswordStrength, DateTime? lastMasterPasswordChange, int masterPasswordReminderDays, DateTime? masterPasswordReminderShownAt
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
@pragma('vm:prefer-inline') @override $Res call({Object? autoLockTimeout = freezed,Object? biometricsEnabled = null,Object? enableHibpCheck = null,Object? theme = null,Object? accentColor = null,Object? locale = freezed,Object? lockOnBackground = null,Object? closeToTray = null,Object? screenshotProtectionEnabled = null,Object? secureKeyboardEnabled = null,Object? autofillEnabled = null,Object? autostartEnabled = null,Object? deviceAlias = null,Object? generatorDefaults = null,Object? passphraseDefaults = null,Object? isBackupCompleted = null,Object? lastSyncedRevision = null,Object? peerSyncCursors = null,Object? masterPasswordStrength = freezed,Object? lastMasterPasswordChange = freezed,Object? masterPasswordReminderDays = null,Object? masterPasswordReminderShownAt = freezed,}) {
  return _then(AppSettings(
autoLockTimeout: freezed == autoLockTimeout ? _self.autoLockTimeout : autoLockTimeout // ignore: cast_nullable_to_non_nullable
as Duration?,biometricsEnabled: null == biometricsEnabled ? _self.biometricsEnabled : biometricsEnabled // ignore: cast_nullable_to_non_nullable
as bool,enableHibpCheck: null == enableHibpCheck ? _self.enableHibpCheck : enableHibpCheck // ignore: cast_nullable_to_non_nullable
as bool,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as AppThemeMode,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as AppAccentColor,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,lockOnBackground: null == lockOnBackground ? _self.lockOnBackground : lockOnBackground // ignore: cast_nullable_to_non_nullable
as bool,closeToTray: null == closeToTray ? _self.closeToTray : closeToTray // ignore: cast_nullable_to_non_nullable
as bool,screenshotProtectionEnabled: null == screenshotProtectionEnabled ? _self.screenshotProtectionEnabled : screenshotProtectionEnabled // ignore: cast_nullable_to_non_nullable
as bool,secureKeyboardEnabled: null == secureKeyboardEnabled ? _self.secureKeyboardEnabled : secureKeyboardEnabled // ignore: cast_nullable_to_non_nullable
as bool,autofillEnabled: null == autofillEnabled ? _self.autofillEnabled : autofillEnabled // ignore: cast_nullable_to_non_nullable
as bool,autostartEnabled: null == autostartEnabled ? _self.autostartEnabled : autostartEnabled // ignore: cast_nullable_to_non_nullable
as bool,deviceAlias: null == deviceAlias ? _self.deviceAlias : deviceAlias // ignore: cast_nullable_to_non_nullable
as String,generatorDefaults: null == generatorDefaults ? _self.generatorDefaults : generatorDefaults // ignore: cast_nullable_to_non_nullable
as GeneratorDefaults,passphraseDefaults: null == passphraseDefaults ? _self.passphraseDefaults : passphraseDefaults // ignore: cast_nullable_to_non_nullable
as PassphraseDefaults,isBackupCompleted: null == isBackupCompleted ? _self.isBackupCompleted : isBackupCompleted // ignore: cast_nullable_to_non_nullable
as bool,lastSyncedRevision: null == lastSyncedRevision ? _self.lastSyncedRevision : lastSyncedRevision // ignore: cast_nullable_to_non_nullable
as int,peerSyncCursors: null == peerSyncCursors ? _self.peerSyncCursors : peerSyncCursors // ignore: cast_nullable_to_non_nullable
as Map<String, int>,masterPasswordStrength: freezed == masterPasswordStrength ? _self.masterPasswordStrength : masterPasswordStrength // ignore: cast_nullable_to_non_nullable
as MasterPasswordStrength?,lastMasterPasswordChange: freezed == lastMasterPasswordChange ? _self.lastMasterPasswordChange : lastMasterPasswordChange // ignore: cast_nullable_to_non_nullable
as DateTime?,masterPasswordReminderDays: null == masterPasswordReminderDays ? _self.masterPasswordReminderDays : masterPasswordReminderDays // ignore: cast_nullable_to_non_nullable
as int,masterPasswordReminderShownAt: freezed == masterPasswordReminderShownAt ? _self.masterPasswordReminderShownAt : masterPasswordReminderShownAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Duration? autoLockTimeout,  bool biometricsEnabled,  bool enableHibpCheck,  AppThemeMode theme,  AppAccentColor accentColor,  String? locale,  bool lockOnBackground,  bool closeToTray,  bool screenshotProtectionEnabled,  bool secureKeyboardEnabled,  bool autofillEnabled,  bool autostartEnabled,  String deviceAlias,  GeneratorDefaults generatorDefaults,  PassphraseDefaults passphraseDefaults,  bool isBackupCompleted,  int lastSyncedRevision,  Map<String, int> peerSyncCursors,  MasterPasswordStrength? masterPasswordStrength,  DateTime? lastMasterPasswordChange,  int masterPasswordReminderDays,  DateTime? masterPasswordReminderShownAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.autoLockTimeout,_that.biometricsEnabled,_that.enableHibpCheck,_that.theme,_that.accentColor,_that.locale,_that.lockOnBackground,_that.closeToTray,_that.screenshotProtectionEnabled,_that.secureKeyboardEnabled,_that.autofillEnabled,_that.autostartEnabled,_that.deviceAlias,_that.generatorDefaults,_that.passphraseDefaults,_that.isBackupCompleted,_that.lastSyncedRevision,_that.peerSyncCursors,_that.masterPasswordStrength,_that.lastMasterPasswordChange,_that.masterPasswordReminderDays,_that.masterPasswordReminderShownAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Duration? autoLockTimeout,  bool biometricsEnabled,  bool enableHibpCheck,  AppThemeMode theme,  AppAccentColor accentColor,  String? locale,  bool lockOnBackground,  bool closeToTray,  bool screenshotProtectionEnabled,  bool secureKeyboardEnabled,  bool autofillEnabled,  bool autostartEnabled,  String deviceAlias,  GeneratorDefaults generatorDefaults,  PassphraseDefaults passphraseDefaults,  bool isBackupCompleted,  int lastSyncedRevision,  Map<String, int> peerSyncCursors,  MasterPasswordStrength? masterPasswordStrength,  DateTime? lastMasterPasswordChange,  int masterPasswordReminderDays,  DateTime? masterPasswordReminderShownAt)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.autoLockTimeout,_that.biometricsEnabled,_that.enableHibpCheck,_that.theme,_that.accentColor,_that.locale,_that.lockOnBackground,_that.closeToTray,_that.screenshotProtectionEnabled,_that.secureKeyboardEnabled,_that.autofillEnabled,_that.autostartEnabled,_that.deviceAlias,_that.generatorDefaults,_that.passphraseDefaults,_that.isBackupCompleted,_that.lastSyncedRevision,_that.peerSyncCursors,_that.masterPasswordStrength,_that.lastMasterPasswordChange,_that.masterPasswordReminderDays,_that.masterPasswordReminderShownAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Duration? autoLockTimeout,  bool biometricsEnabled,  bool enableHibpCheck,  AppThemeMode theme,  AppAccentColor accentColor,  String? locale,  bool lockOnBackground,  bool closeToTray,  bool screenshotProtectionEnabled,  bool secureKeyboardEnabled,  bool autofillEnabled,  bool autostartEnabled,  String deviceAlias,  GeneratorDefaults generatorDefaults,  PassphraseDefaults passphraseDefaults,  bool isBackupCompleted,  int lastSyncedRevision,  Map<String, int> peerSyncCursors,  MasterPasswordStrength? masterPasswordStrength,  DateTime? lastMasterPasswordChange,  int masterPasswordReminderDays,  DateTime? masterPasswordReminderShownAt)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.autoLockTimeout,_that.biometricsEnabled,_that.enableHibpCheck,_that.theme,_that.accentColor,_that.locale,_that.lockOnBackground,_that.closeToTray,_that.screenshotProtectionEnabled,_that.secureKeyboardEnabled,_that.autofillEnabled,_that.autostartEnabled,_that.deviceAlias,_that.generatorDefaults,_that.passphraseDefaults,_that.isBackupCompleted,_that.lastSyncedRevision,_that.peerSyncCursors,_that.masterPasswordStrength,_that.lastMasterPasswordChange,_that.masterPasswordReminderDays,_that.masterPasswordReminderShownAt);case _:
  return null;

}
}

}

/// @nodoc


class _AppSettings implements AppSettings {
  const _AppSettings({this.autoLockTimeout = const Duration(minutes: 5), this.biometricsEnabled = false, this.enableHibpCheck = true, this.theme = AppThemeMode.system, this.accentColor = AppAccentColor.purple, this.locale, this.lockOnBackground = true, this.closeToTray = true, this.screenshotProtectionEnabled = true, this.secureKeyboardEnabled = true, this.autofillEnabled = false, this.autostartEnabled = false, this.deviceAlias = "localhost", this.generatorDefaults = const GeneratorDefaults(), this.passphraseDefaults = const PassphraseDefaults(), this.isBackupCompleted = false, this.lastSyncedRevision = 0,  Map<String, int> peerSyncCursors = const <String, int>{}, this.masterPasswordStrength, this.lastMasterPasswordChange, this.masterPasswordReminderDays = 180, this.masterPasswordReminderShownAt}): _peerSyncCursors = peerSyncCursors;
  

@override@JsonKey() final  Duration? autoLockTimeout;
@override@JsonKey() final  bool biometricsEnabled;
@override@JsonKey() final  bool enableHibpCheck;
@override@JsonKey() final  AppThemeMode theme;
@override@JsonKey() final  AppAccentColor accentColor;
@override final  String? locale;
@override@JsonKey() final  bool lockOnBackground;
@override@JsonKey() final  bool closeToTray;
@override@JsonKey() final  bool screenshotProtectionEnabled;
@override@JsonKey() final  bool secureKeyboardEnabled;
@override@JsonKey() final  bool autofillEnabled;
@override@JsonKey() final  bool autostartEnabled;
@override@JsonKey() final  String deviceAlias;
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

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.autoLockTimeout, autoLockTimeout) || other.autoLockTimeout == autoLockTimeout)&&(identical(other.biometricsEnabled, biometricsEnabled) || other.biometricsEnabled == biometricsEnabled)&&(identical(other.enableHibpCheck, enableHibpCheck) || other.enableHibpCheck == enableHibpCheck)&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.lockOnBackground, lockOnBackground) || other.lockOnBackground == lockOnBackground)&&(identical(other.closeToTray, closeToTray) || other.closeToTray == closeToTray)&&(identical(other.screenshotProtectionEnabled, screenshotProtectionEnabled) || other.screenshotProtectionEnabled == screenshotProtectionEnabled)&&(identical(other.secureKeyboardEnabled, secureKeyboardEnabled) || other.secureKeyboardEnabled == secureKeyboardEnabled)&&(identical(other.autofillEnabled, autofillEnabled) || other.autofillEnabled == autofillEnabled)&&(identical(other.autostartEnabled, autostartEnabled) || other.autostartEnabled == autostartEnabled)&&(identical(other.deviceAlias, deviceAlias) || other.deviceAlias == deviceAlias)&&(identical(other.generatorDefaults, generatorDefaults) || other.generatorDefaults == generatorDefaults)&&(identical(other.passphraseDefaults, passphraseDefaults) || other.passphraseDefaults == passphraseDefaults)&&(identical(other.isBackupCompleted, isBackupCompleted) || other.isBackupCompleted == isBackupCompleted)&&(identical(other.lastSyncedRevision, lastSyncedRevision) || other.lastSyncedRevision == lastSyncedRevision)&&const DeepCollectionEquality().equals(other.peerSyncCursors, _peerSyncCursors)&&(identical(other.masterPasswordStrength, masterPasswordStrength) || other.masterPasswordStrength == masterPasswordStrength)&&(identical(other.lastMasterPasswordChange, lastMasterPasswordChange) || other.lastMasterPasswordChange == lastMasterPasswordChange)&&(identical(other.masterPasswordReminderDays, masterPasswordReminderDays) || other.masterPasswordReminderDays == masterPasswordReminderDays)&&(identical(other.masterPasswordReminderShownAt, masterPasswordReminderShownAt) || other.masterPasswordReminderShownAt == masterPasswordReminderShownAt));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,autoLockTimeout,biometricsEnabled,enableHibpCheck,theme,accentColor,locale,lockOnBackground,closeToTray,screenshotProtectionEnabled,secureKeyboardEnabled,autofillEnabled,autostartEnabled,deviceAlias,generatorDefaults,passphraseDefaults,isBackupCompleted,lastSyncedRevision,const DeepCollectionEquality().hash(_peerSyncCursors),masterPasswordStrength,lastMasterPasswordChange,masterPasswordReminderDays,masterPasswordReminderShownAt]);
}

@override
String toString() {
    return 'AppSettings(autoLockTimeout: $autoLockTimeout, biometricsEnabled: $biometricsEnabled, enableHibpCheck: $enableHibpCheck, theme: $theme, accentColor: $accentColor, locale: $locale, lockOnBackground: $lockOnBackground, closeToTray: $closeToTray, screenshotProtectionEnabled: $screenshotProtectionEnabled, secureKeyboardEnabled: $secureKeyboardEnabled, autofillEnabled: $autofillEnabled, autostartEnabled: $autostartEnabled, deviceAlias: $deviceAlias, generatorDefaults: $generatorDefaults, passphraseDefaults: $passphraseDefaults, isBackupCompleted: $isBackupCompleted, lastSyncedRevision: $lastSyncedRevision, peerSyncCursors: $peerSyncCursors, masterPasswordStrength: $masterPasswordStrength, lastMasterPasswordChange: $lastMasterPasswordChange, masterPasswordReminderDays: $masterPasswordReminderDays, masterPasswordReminderShownAt: $masterPasswordReminderShownAt)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 Duration? autoLockTimeout, bool biometricsEnabled, bool enableHibpCheck, AppThemeMode theme, AppAccentColor accentColor, String? locale, bool lockOnBackground, bool closeToTray, bool screenshotProtectionEnabled, bool secureKeyboardEnabled, bool autofillEnabled, bool autostartEnabled, String deviceAlias, GeneratorDefaults generatorDefaults, PassphraseDefaults passphraseDefaults, bool isBackupCompleted, int lastSyncedRevision, Map<String, int> peerSyncCursors, MasterPasswordStrength? masterPasswordStrength, DateTime? lastMasterPasswordChange, int masterPasswordReminderDays, DateTime? masterPasswordReminderShownAt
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
@override @pragma('vm:prefer-inline') $Res call({Object? autoLockTimeout = freezed,Object? biometricsEnabled = null,Object? enableHibpCheck = null,Object? theme = null,Object? accentColor = null,Object? locale = freezed,Object? lockOnBackground = null,Object? closeToTray = null,Object? screenshotProtectionEnabled = null,Object? secureKeyboardEnabled = null,Object? autofillEnabled = null,Object? autostartEnabled = null,Object? deviceAlias = null,Object? generatorDefaults = null,Object? passphraseDefaults = null,Object? isBackupCompleted = null,Object? lastSyncedRevision = null,Object? peerSyncCursors = null,Object? masterPasswordStrength = freezed,Object? lastMasterPasswordChange = freezed,Object? masterPasswordReminderDays = null,Object? masterPasswordReminderShownAt = freezed,}) {
  return _then(_AppSettings(
autoLockTimeout: freezed == autoLockTimeout ? _self.autoLockTimeout : autoLockTimeout // ignore: cast_nullable_to_non_nullable
as Duration?,biometricsEnabled: null == biometricsEnabled ? _self.biometricsEnabled : biometricsEnabled // ignore: cast_nullable_to_non_nullable
as bool,enableHibpCheck: null == enableHibpCheck ? _self.enableHibpCheck : enableHibpCheck // ignore: cast_nullable_to_non_nullable
as bool,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as AppThemeMode,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as AppAccentColor,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,lockOnBackground: null == lockOnBackground ? _self.lockOnBackground : lockOnBackground // ignore: cast_nullable_to_non_nullable
as bool,closeToTray: null == closeToTray ? _self.closeToTray : closeToTray // ignore: cast_nullable_to_non_nullable
as bool,screenshotProtectionEnabled: null == screenshotProtectionEnabled ? _self.screenshotProtectionEnabled : screenshotProtectionEnabled // ignore: cast_nullable_to_non_nullable
as bool,secureKeyboardEnabled: null == secureKeyboardEnabled ? _self.secureKeyboardEnabled : secureKeyboardEnabled // ignore: cast_nullable_to_non_nullable
as bool,autofillEnabled: null == autofillEnabled ? _self.autofillEnabled : autofillEnabled // ignore: cast_nullable_to_non_nullable
as bool,autostartEnabled: null == autostartEnabled ? _self.autostartEnabled : autostartEnabled // ignore: cast_nullable_to_non_nullable
as bool,deviceAlias: null == deviceAlias ? _self.deviceAlias : deviceAlias // ignore: cast_nullable_to_non_nullable
as String,generatorDefaults: null == generatorDefaults ? _self.generatorDefaults : generatorDefaults // ignore: cast_nullable_to_non_nullable
as GeneratorDefaults,passphraseDefaults: null == passphraseDefaults ? _self.passphraseDefaults : passphraseDefaults // ignore: cast_nullable_to_non_nullable
as PassphraseDefaults,isBackupCompleted: null == isBackupCompleted ? _self.isBackupCompleted : isBackupCompleted // ignore: cast_nullable_to_non_nullable
as bool,lastSyncedRevision: null == lastSyncedRevision ? _self.lastSyncedRevision : lastSyncedRevision // ignore: cast_nullable_to_non_nullable
as int,peerSyncCursors: null == peerSyncCursors ? _self._peerSyncCursors : peerSyncCursors // ignore: cast_nullable_to_non_nullable
as Map<String, int>,masterPasswordStrength: freezed == masterPasswordStrength ? _self.masterPasswordStrength : masterPasswordStrength // ignore: cast_nullable_to_non_nullable
as MasterPasswordStrength?,lastMasterPasswordChange: freezed == lastMasterPasswordChange ? _self.lastMasterPasswordChange : lastMasterPasswordChange // ignore: cast_nullable_to_non_nullable
as DateTime?,masterPasswordReminderDays: null == masterPasswordReminderDays ? _self.masterPasswordReminderDays : masterPasswordReminderDays // ignore: cast_nullable_to_non_nullable
as int,masterPasswordReminderShownAt: freezed == masterPasswordReminderShownAt ? _self.masterPasswordReminderShownAt : masterPasswordReminderShownAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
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
