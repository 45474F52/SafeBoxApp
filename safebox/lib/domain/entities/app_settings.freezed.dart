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

 Duration? get autoLockTimeout; bool get biometricsEnabled; AppThemeMode get theme; AppAccentColor get accentColor; String? get locale; GeneratorDefaults get generatorDefaults; int get clipboardClearSeconds; bool get lockOnBackground; bool get isBackupCompleted; int get lastSyncedRevision; Map<String, int> get peerSyncCursors;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.autoLockTimeout, _this.autoLockTimeout) || other.autoLockTimeout == _this.autoLockTimeout)&&(identical(other.biometricsEnabled, _this.biometricsEnabled) || other.biometricsEnabled == _this.biometricsEnabled)&&(identical(other.theme, _this.theme) || other.theme == _this.theme)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.locale, _this.locale) || other.locale == _this.locale)&&(identical(other.generatorDefaults, _this.generatorDefaults) || other.generatorDefaults == _this.generatorDefaults)&&(identical(other.clipboardClearSeconds, _this.clipboardClearSeconds) || other.clipboardClearSeconds == _this.clipboardClearSeconds)&&(identical(other.lockOnBackground, _this.lockOnBackground) || other.lockOnBackground == _this.lockOnBackground)&&(identical(other.isBackupCompleted, _this.isBackupCompleted) || other.isBackupCompleted == _this.isBackupCompleted)&&(identical(other.lastSyncedRevision, _this.lastSyncedRevision) || other.lastSyncedRevision == _this.lastSyncedRevision)&&const DeepCollectionEquality().equals(other.peerSyncCursors, _this.peerSyncCursors));
}


@override
int get hashCode {
  final _this = this as AppSettings;

  return Object.hash(runtimeType,_this.autoLockTimeout,_this.biometricsEnabled,_this.theme,_this.accentColor,_this.locale,_this.generatorDefaults,_this.clipboardClearSeconds,_this.lockOnBackground,_this.isBackupCompleted);

  return Object.hash(runtimeType,_this.autoLockTimeout,_this.biometricsEnabled,_this.theme,_this.accentColor,_this.locale,_this.generatorDefaults,_this.clipboardClearSeconds,_this.lockOnBackground,_this.isBackupCompleted,_this.lastSyncedRevision,const DeepCollectionEquality().hash(_this.peerSyncCursors));
@override
  final _this = this as AppSettings;

  return 'AppSettings(autoLockTimeout: ${_this.autoLockTimeout}, biometricsEnabled: ${_this.biometricsEnabled}, theme: ${_this.theme}, accentColor: ${_this.accentColor}, locale: ${_this.locale}, generatorDefaults: ${_this.generatorDefaults}, clipboardClearSeconds: ${_this.clipboardClearSeconds}, lockOnBackground: ${_this.lockOnBackground}, isBackupCompleted: ${_this.isBackupCompleted})';

  return 'AppSettings(autoLockTimeout: ${_this.autoLockTimeout}, biometricsEnabled: ${_this.biometricsEnabled}, theme: ${_this.theme}, accentColor: ${_this.accentColor}, locale: ${_this.locale}, generatorDefaults: ${_this.generatorDefaults}, clipboardClearSeconds: ${_this.clipboardClearSeconds}, lockOnBackground: ${_this.lockOnBackground}, isBackupCompleted: ${_this.isBackupCompleted}, lastSyncedRevision: ${_this.lastSyncedRevision}, peerSyncCursors: ${_this.peerSyncCursors})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({

 Duration? autoLockTimeout, bool biometricsEnabled, AppThemeMode theme, AppAccentColor accentColor, String? locale, GeneratorDefaults generatorDefaults, int clipboardClearSeconds, bool lockOnBackground, bool isBackupCompleted

 Duration? autoLockTimeout, bool biometricsEnabled, AppThemeMode theme, AppAccentColor accentColor, String? locale, GeneratorDefaults generatorDefaults, int clipboardClearSeconds, bool lockOnBackground, bool isBackupCompleted, int lastSyncedRevision, Map<String, int> peerSyncCursors
});


$GeneratorDefaultsCopyWith<$Res> get generatorDefaults;

}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.

@pragma('vm:prefer-inline') @override $Res call({Object? autoLockTimeout = freezed,Object? biometricsEnabled = null,Object? theme = null,Object? accentColor = null,Object? locale = freezed,Object? generatorDefaults = null,Object? clipboardClearSeconds = null,Object? lockOnBackground = null,Object? isBackupCompleted = null,}) {

@pragma('vm:prefer-inline') @override $Res call({Object? autoLockTimeout = freezed,Object? biometricsEnabled = null,Object? theme = null,Object? accentColor = null,Object? locale = freezed,Object? generatorDefaults = null,Object? clipboardClearSeconds = null,Object? lockOnBackground = null,Object? isBackupCompleted = null,Object? lastSyncedRevision = null,Object? peerSyncCursors = null,}) {

  return _then(AppSettings(
autoLockTimeout: freezed == autoLockTimeout ? _self.autoLockTimeout : autoLockTimeout // ignore: cast_nullable_to_non_nullable
as Duration?,biometricsEnabled: null == biometricsEnabled ? _self.biometricsEnabled : biometricsEnabled // ignore: cast_nullable_to_non_nullable
as bool,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as AppThemeMode,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as AppAccentColor,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,generatorDefaults: null == generatorDefaults ? _self.generatorDefaults : generatorDefaults // ignore: cast_nullable_to_non_nullable
as GeneratorDefaults,clipboardClearSeconds: null == clipboardClearSeconds ? _self.clipboardClearSeconds : clipboardClearSeconds // ignore: cast_nullable_to_non_nullable
as int,lockOnBackground: null == lockOnBackground ? _self.lockOnBackground : lockOnBackground // ignore: cast_nullable_to_non_nullable
as bool,isBackupCompleted: null == isBackupCompleted ? _self.isBackupCompleted : isBackupCompleted // ignore: cast_nullable_to_non_nullable
as bool,lastSyncedRevision: null == lastSyncedRevision ? _self.lastSyncedRevision : lastSyncedRevision // ignore: cast_nullable_to_non_nullable
as int,peerSyncCursors: null == peerSyncCursors ? _self.peerSyncCursors : peerSyncCursors // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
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


@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Duration? autoLockTimeout,  bool biometricsEnabled,  AppThemeMode theme,  AppAccentColor accentColor,  String? locale,  GeneratorDefaults generatorDefaults,  int clipboardClearSeconds,  bool lockOnBackground,  bool isBackupCompleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.autoLockTimeout,_that.biometricsEnabled,_that.theme,_that.accentColor,_that.locale,_that.generatorDefaults,_that.clipboardClearSeconds,_that.lockOnBackground,_that.isBackupCompleted);case _:

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Duration? autoLockTimeout,  bool biometricsEnabled,  AppThemeMode theme,  AppAccentColor accentColor,  String? locale,  GeneratorDefaults generatorDefaults,  int clipboardClearSeconds,  bool lockOnBackground,  bool isBackupCompleted,  int lastSyncedRevision,  Map<String, int> peerSyncCursors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.autoLockTimeout,_that.biometricsEnabled,_that.theme,_that.accentColor,_that.locale,_that.generatorDefaults,_that.clipboardClearSeconds,_that.lockOnBackground,_that.isBackupCompleted,_that.lastSyncedRevision,_that.peerSyncCursors);case _:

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


@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Duration? autoLockTimeout,  bool biometricsEnabled,  AppThemeMode theme,  AppAccentColor accentColor,  String? locale,  GeneratorDefaults generatorDefaults,  int clipboardClearSeconds,  bool lockOnBackground,  bool isBackupCompleted)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.autoLockTimeout,_that.biometricsEnabled,_that.theme,_that.accentColor,_that.locale,_that.generatorDefaults,_that.clipboardClearSeconds,_that.lockOnBackground,_that.isBackupCompleted);case _:

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Duration? autoLockTimeout,  bool biometricsEnabled,  AppThemeMode theme,  AppAccentColor accentColor,  String? locale,  GeneratorDefaults generatorDefaults,  int clipboardClearSeconds,  bool lockOnBackground,  bool isBackupCompleted,  int lastSyncedRevision,  Map<String, int> peerSyncCursors)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.autoLockTimeout,_that.biometricsEnabled,_that.theme,_that.accentColor,_that.locale,_that.generatorDefaults,_that.clipboardClearSeconds,_that.lockOnBackground,_that.isBackupCompleted,_that.lastSyncedRevision,_that.peerSyncCursors);case _:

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


@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Duration? autoLockTimeout,  bool biometricsEnabled,  AppThemeMode theme,  AppAccentColor accentColor,  String? locale,  GeneratorDefaults generatorDefaults,  int clipboardClearSeconds,  bool lockOnBackground,  bool isBackupCompleted)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.autoLockTimeout,_that.biometricsEnabled,_that.theme,_that.accentColor,_that.locale,_that.generatorDefaults,_that.clipboardClearSeconds,_that.lockOnBackground,_that.isBackupCompleted);case _:

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Duration? autoLockTimeout,  bool biometricsEnabled,  AppThemeMode theme,  AppAccentColor accentColor,  String? locale,  GeneratorDefaults generatorDefaults,  int clipboardClearSeconds,  bool lockOnBackground,  bool isBackupCompleted,  int lastSyncedRevision,  Map<String, int> peerSyncCursors)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.autoLockTimeout,_that.biometricsEnabled,_that.theme,_that.accentColor,_that.locale,_that.generatorDefaults,_that.clipboardClearSeconds,_that.lockOnBackground,_that.isBackupCompleted,_that.lastSyncedRevision,_that.peerSyncCursors);case _:

  return null;

}
}

}

/// @nodoc


class _AppSettings implements AppSettings {

  const _AppSettings({this.autoLockTimeout, this.biometricsEnabled = false, this.theme = AppThemeMode.system, this.accentColor = AppAccentColor.purple, this.locale, this.generatorDefaults = const GeneratorDefaults(), this.clipboardClearSeconds = 30, this.lockOnBackground = true, this.isBackupCompleted = false}): assert(clipboardClearSeconds >= 0);

  const _AppSettings({this.autoLockTimeout, this.biometricsEnabled = false, this.theme = AppThemeMode.system, this.accentColor = AppAccentColor.purple, this.locale, this.generatorDefaults = const GeneratorDefaults(), this.clipboardClearSeconds = 30, this.lockOnBackground = true, this.isBackupCompleted = false, this.lastSyncedRevision = 0,  Map<String, int> peerSyncCursors = const <String, int>{}}): assert(clipboardClearSeconds >= 0),_peerSyncCursors = peerSyncCursors;

  

@override final  Duration? autoLockTimeout;
@override@JsonKey() final  bool biometricsEnabled;
@override@JsonKey() final  AppThemeMode theme;
@override@JsonKey() final  AppAccentColor accentColor;
@override final  String? locale;
@override@JsonKey() final  GeneratorDefaults generatorDefaults;
@override@JsonKey() final  int clipboardClearSeconds;
@override@JsonKey() final  bool lockOnBackground;
@override@JsonKey() final  bool isBackupCompleted;
@override@JsonKey() final  int lastSyncedRevision;
 final  Map<String, int> _peerSyncCursors;
@override@JsonKey() Map<String, int> get peerSyncCursors {
  if (_peerSyncCursors is EqualUnmodifiableMapView) return _peerSyncCursors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_peerSyncCursors);
}


/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);



@override
bool operator ==(Object other) {

    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.autoLockTimeout, autoLockTimeout) || other.autoLockTimeout == autoLockTimeout)&&(identical(other.biometricsEnabled, biometricsEnabled) || other.biometricsEnabled == biometricsEnabled)&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.generatorDefaults, generatorDefaults) || other.generatorDefaults == generatorDefaults)&&(identical(other.clipboardClearSeconds, clipboardClearSeconds) || other.clipboardClearSeconds == clipboardClearSeconds)&&(identical(other.lockOnBackground, lockOnBackground) || other.lockOnBackground == lockOnBackground)&&(identical(other.isBackupCompleted, isBackupCompleted) || other.isBackupCompleted == isBackupCompleted));

    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.autoLockTimeout, autoLockTimeout) || other.autoLockTimeout == autoLockTimeout)&&(identical(other.biometricsEnabled, biometricsEnabled) || other.biometricsEnabled == biometricsEnabled)&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.generatorDefaults, generatorDefaults) || other.generatorDefaults == generatorDefaults)&&(identical(other.clipboardClearSeconds, clipboardClearSeconds) || other.clipboardClearSeconds == clipboardClearSeconds)&&(identical(other.lockOnBackground, lockOnBackground) || other.lockOnBackground == lockOnBackground)&&(identical(other.isBackupCompleted, isBackupCompleted) || other.isBackupCompleted == isBackupCompleted)&&(identical(other.lastSyncedRevision, lastSyncedRevision) || other.lastSyncedRevision == lastSyncedRevision)&&const DeepCollectionEquality().equals(other.peerSyncCursors, _peerSyncCursors));

}


@override
int get hashCode {

    return Object.hash(runtimeType,autoLockTimeout,biometricsEnabled,theme,accentColor,locale,generatorDefaults,clipboardClearSeconds,lockOnBackground,isBackupCompleted);

    return Object.hash(runtimeType,autoLockTimeout,biometricsEnabled,theme,accentColor,locale,generatorDefaults,clipboardClearSeconds,lockOnBackground,isBackupCompleted,lastSyncedRevision,const DeepCollectionEquality().hash(_peerSyncCursors));

}

@override
String toString() {

    return 'AppSettings(autoLockTimeout: $autoLockTimeout, biometricsEnabled: $biometricsEnabled, theme: $theme, accentColor: $accentColor, locale: $locale, generatorDefaults: $generatorDefaults, clipboardClearSeconds: $clipboardClearSeconds, lockOnBackground: $lockOnBackground, isBackupCompleted: $isBackupCompleted)';

    return 'AppSettings(autoLockTimeout: $autoLockTimeout, biometricsEnabled: $biometricsEnabled, theme: $theme, accentColor: $accentColor, locale: $locale, generatorDefaults: $generatorDefaults, clipboardClearSeconds: $clipboardClearSeconds, lockOnBackground: $lockOnBackground, isBackupCompleted: $isBackupCompleted, lastSyncedRevision: $lastSyncedRevision, peerSyncCursors: $peerSyncCursors)';

}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({

 Duration? autoLockTimeout, bool biometricsEnabled, AppThemeMode theme, AppAccentColor accentColor, String? locale, GeneratorDefaults generatorDefaults, int clipboardClearSeconds, bool lockOnBackground, bool isBackupCompleted

 Duration? autoLockTimeout, bool biometricsEnabled, AppThemeMode theme, AppAccentColor accentColor, String? locale, GeneratorDefaults generatorDefaults, int clipboardClearSeconds, bool lockOnBackground, bool isBackupCompleted, int lastSyncedRevision, Map<String, int> peerSyncCursors

});


@override $GeneratorDefaultsCopyWith<$Res> get generatorDefaults;

}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.

@override @pragma('vm:prefer-inline') $Res call({Object? autoLockTimeout = freezed,Object? biometricsEnabled = null,Object? theme = null,Object? accentColor = null,Object? locale = freezed,Object? generatorDefaults = null,Object? clipboardClearSeconds = null,Object? lockOnBackground = null,Object? isBackupCompleted = null,}) {

@override @pragma('vm:prefer-inline') $Res call({Object? autoLockTimeout = freezed,Object? biometricsEnabled = null,Object? theme = null,Object? accentColor = null,Object? locale = freezed,Object? generatorDefaults = null,Object? clipboardClearSeconds = null,Object? lockOnBackground = null,Object? isBackupCompleted = null,Object? lastSyncedRevision = null,Object? peerSyncCursors = null,}) {

  return _then(_AppSettings(
autoLockTimeout: freezed == autoLockTimeout ? _self.autoLockTimeout : autoLockTimeout // ignore: cast_nullable_to_non_nullable
as Duration?,biometricsEnabled: null == biometricsEnabled ? _self.biometricsEnabled : biometricsEnabled // ignore: cast_nullable_to_non_nullable
as bool,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as AppThemeMode,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as AppAccentColor,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,generatorDefaults: null == generatorDefaults ? _self.generatorDefaults : generatorDefaults // ignore: cast_nullable_to_non_nullable
as GeneratorDefaults,clipboardClearSeconds: null == clipboardClearSeconds ? _self.clipboardClearSeconds : clipboardClearSeconds // ignore: cast_nullable_to_non_nullable
as int,lockOnBackground: null == lockOnBackground ? _self.lockOnBackground : lockOnBackground // ignore: cast_nullable_to_non_nullable
as bool,isBackupCompleted: null == isBackupCompleted ? _self.isBackupCompleted : isBackupCompleted // ignore: cast_nullable_to_non_nullable
as bool,lastSyncedRevision: null == lastSyncedRevision ? _self.lastSyncedRevision : lastSyncedRevision // ignore: cast_nullable_to_non_nullable
as int,peerSyncCursors: null == peerSyncCursors ? _self._peerSyncCursors : peerSyncCursors // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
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
}
}

// dart format on
