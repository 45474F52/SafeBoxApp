// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'emergency_access_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EmergencyAccessConfig {

@Assert('inactivityDays >= 7 && inactivityDays <= 90') int get inactivityDays;@Assert('totalShares >= 3 && totalShares <= 9') int get totalShares;@Assert('threshold >= 2 && threshold <= totalShares') int get threshold; DateTime get lastActivity; bool get isEnabled; bool get needsReenrollment; bool get checkInEnabled; DateTime? get lastCheckInAt;
/// Create a copy of EmergencyAccessConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EmergencyAccessConfigCopyWith<EmergencyAccessConfig> get copyWith => _$EmergencyAccessConfigCopyWithImpl<EmergencyAccessConfig>(this as EmergencyAccessConfig, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EmergencyAccessConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EmergencyAccessConfig&&(identical(other.inactivityDays, _this.inactivityDays) || other.inactivityDays == _this.inactivityDays)&&(identical(other.totalShares, _this.totalShares) || other.totalShares == _this.totalShares)&&(identical(other.threshold, _this.threshold) || other.threshold == _this.threshold)&&(identical(other.lastActivity, _this.lastActivity) || other.lastActivity == _this.lastActivity)&&(identical(other.isEnabled, _this.isEnabled) || other.isEnabled == _this.isEnabled)&&(identical(other.needsReenrollment, _this.needsReenrollment) || other.needsReenrollment == _this.needsReenrollment)&&(identical(other.checkInEnabled, _this.checkInEnabled) || other.checkInEnabled == _this.checkInEnabled)&&(identical(other.lastCheckInAt, _this.lastCheckInAt) || other.lastCheckInAt == _this.lastCheckInAt));
}


@override
int get hashCode {
  final _this = this as EmergencyAccessConfig;
  return Object.hash(runtimeType,_this.inactivityDays,_this.totalShares,_this.threshold,_this.lastActivity,_this.isEnabled,_this.needsReenrollment,_this.checkInEnabled,_this.lastCheckInAt);
}

@override
String toString() {
  final _this = this as EmergencyAccessConfig;
  return 'EmergencyAccessConfig(inactivityDays: ${_this.inactivityDays}, totalShares: ${_this.totalShares}, threshold: ${_this.threshold}, lastActivity: ${_this.lastActivity}, isEnabled: ${_this.isEnabled}, needsReenrollment: ${_this.needsReenrollment}, checkInEnabled: ${_this.checkInEnabled}, lastCheckInAt: ${_this.lastCheckInAt})';
}


}

/// @nodoc
abstract mixin class $EmergencyAccessConfigCopyWith<$Res>  {
  factory $EmergencyAccessConfigCopyWith(EmergencyAccessConfig value, $Res Function(EmergencyAccessConfig) _then) = _$EmergencyAccessConfigCopyWithImpl;
@useResult
$Res call({
@Assert('inactivityDays >= 7 && inactivityDays <= 90') int inactivityDays,@Assert('totalShares >= 3 && totalShares <= 9') int totalShares,@Assert('threshold >= 2 && threshold <= totalShares') int threshold, DateTime lastActivity, bool isEnabled, bool needsReenrollment, bool checkInEnabled, DateTime? lastCheckInAt
});




}
/// @nodoc
class _$EmergencyAccessConfigCopyWithImpl<$Res>
    implements $EmergencyAccessConfigCopyWith<$Res> {
  _$EmergencyAccessConfigCopyWithImpl(this._self, this._then);

  final EmergencyAccessConfig _self;
  final $Res Function(EmergencyAccessConfig) _then;

/// Create a copy of EmergencyAccessConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inactivityDays = null,Object? totalShares = null,Object? threshold = null,Object? lastActivity = null,Object? isEnabled = null,Object? needsReenrollment = null,Object? checkInEnabled = null,Object? lastCheckInAt = freezed,}) {
  return _then(EmergencyAccessConfig(
inactivityDays: null == inactivityDays ? _self.inactivityDays : inactivityDays // ignore: cast_nullable_to_non_nullable
as int,totalShares: null == totalShares ? _self.totalShares : totalShares // ignore: cast_nullable_to_non_nullable
as int,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as int,lastActivity: null == lastActivity ? _self.lastActivity : lastActivity // ignore: cast_nullable_to_non_nullable
as DateTime,isEnabled: null == isEnabled ? _self.isEnabled : isEnabled // ignore: cast_nullable_to_non_nullable
as bool,needsReenrollment: null == needsReenrollment ? _self.needsReenrollment : needsReenrollment // ignore: cast_nullable_to_non_nullable
as bool,checkInEnabled: null == checkInEnabled ? _self.checkInEnabled : checkInEnabled // ignore: cast_nullable_to_non_nullable
as bool,lastCheckInAt: freezed == lastCheckInAt ? _self.lastCheckInAt : lastCheckInAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [EmergencyAccessConfig].
extension EmergencyAccessConfigPatterns on EmergencyAccessConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EmergencyAccessConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EmergencyAccessConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EmergencyAccessConfig value)  $default,){
final _that = this;
switch (_that) {
case _EmergencyAccessConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EmergencyAccessConfig value)?  $default,){
final _that = this;
switch (_that) {
case _EmergencyAccessConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@Assert('inactivityDays >= 7 && inactivityDays <= 90')  int inactivityDays, @Assert('totalShares >= 3 && totalShares <= 9')  int totalShares, @Assert('threshold >= 2 && threshold <= totalShares')  int threshold,  DateTime lastActivity,  bool isEnabled,  bool needsReenrollment,  bool checkInEnabled,  DateTime? lastCheckInAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EmergencyAccessConfig() when $default != null:
return $default(_that.inactivityDays,_that.totalShares,_that.threshold,_that.lastActivity,_that.isEnabled,_that.needsReenrollment,_that.checkInEnabled,_that.lastCheckInAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@Assert('inactivityDays >= 7 && inactivityDays <= 90')  int inactivityDays, @Assert('totalShares >= 3 && totalShares <= 9')  int totalShares, @Assert('threshold >= 2 && threshold <= totalShares')  int threshold,  DateTime lastActivity,  bool isEnabled,  bool needsReenrollment,  bool checkInEnabled,  DateTime? lastCheckInAt)  $default,) {final _that = this;
switch (_that) {
case _EmergencyAccessConfig():
return $default(_that.inactivityDays,_that.totalShares,_that.threshold,_that.lastActivity,_that.isEnabled,_that.needsReenrollment,_that.checkInEnabled,_that.lastCheckInAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@Assert('inactivityDays >= 7 && inactivityDays <= 90')  int inactivityDays, @Assert('totalShares >= 3 && totalShares <= 9')  int totalShares, @Assert('threshold >= 2 && threshold <= totalShares')  int threshold,  DateTime lastActivity,  bool isEnabled,  bool needsReenrollment,  bool checkInEnabled,  DateTime? lastCheckInAt)?  $default,) {final _that = this;
switch (_that) {
case _EmergencyAccessConfig() when $default != null:
return $default(_that.inactivityDays,_that.totalShares,_that.threshold,_that.lastActivity,_that.isEnabled,_that.needsReenrollment,_that.checkInEnabled,_that.lastCheckInAt);case _:
  return null;

}
}

}

/// @nodoc


class _EmergencyAccessConfig implements EmergencyAccessConfig {
  const _EmergencyAccessConfig({@Assert('inactivityDays >= 7 && inactivityDays <= 90') required this.inactivityDays, @Assert('totalShares >= 3 && totalShares <= 9') required this.totalShares, @Assert('threshold >= 2 && threshold <= totalShares') required this.threshold, required this.lastActivity, required this.isEnabled, this.needsReenrollment = false, this.checkInEnabled = false, this.lastCheckInAt});
  

@override@Assert('inactivityDays >= 7 && inactivityDays <= 90') final  int inactivityDays;
@override@Assert('totalShares >= 3 && totalShares <= 9') final  int totalShares;
@override@Assert('threshold >= 2 && threshold <= totalShares') final  int threshold;
@override final  DateTime lastActivity;
@override final  bool isEnabled;
@override@JsonKey() final  bool needsReenrollment;
@override@JsonKey() final  bool checkInEnabled;
@override final  DateTime? lastCheckInAt;

/// Create a copy of EmergencyAccessConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EmergencyAccessConfigCopyWith<_EmergencyAccessConfig> get copyWith => __$EmergencyAccessConfigCopyWithImpl<_EmergencyAccessConfig>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EmergencyAccessConfig&&(identical(other.inactivityDays, inactivityDays) || other.inactivityDays == inactivityDays)&&(identical(other.totalShares, totalShares) || other.totalShares == totalShares)&&(identical(other.threshold, threshold) || other.threshold == threshold)&&(identical(other.lastActivity, lastActivity) || other.lastActivity == lastActivity)&&(identical(other.isEnabled, isEnabled) || other.isEnabled == isEnabled)&&(identical(other.needsReenrollment, needsReenrollment) || other.needsReenrollment == needsReenrollment)&&(identical(other.checkInEnabled, checkInEnabled) || other.checkInEnabled == checkInEnabled)&&(identical(other.lastCheckInAt, lastCheckInAt) || other.lastCheckInAt == lastCheckInAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,inactivityDays,totalShares,threshold,lastActivity,isEnabled,needsReenrollment,checkInEnabled,lastCheckInAt);
}

@override
String toString() {
    return 'EmergencyAccessConfig(inactivityDays: $inactivityDays, totalShares: $totalShares, threshold: $threshold, lastActivity: $lastActivity, isEnabled: $isEnabled, needsReenrollment: $needsReenrollment, checkInEnabled: $checkInEnabled, lastCheckInAt: $lastCheckInAt)';
}


}

/// @nodoc
abstract mixin class _$EmergencyAccessConfigCopyWith<$Res> implements $EmergencyAccessConfigCopyWith<$Res> {
  factory _$EmergencyAccessConfigCopyWith(_EmergencyAccessConfig value, $Res Function(_EmergencyAccessConfig) _then) = __$EmergencyAccessConfigCopyWithImpl;
@override @useResult
$Res call({
@Assert('inactivityDays >= 7 && inactivityDays <= 90') int inactivityDays,@Assert('totalShares >= 3 && totalShares <= 9') int totalShares,@Assert('threshold >= 2 && threshold <= totalShares') int threshold, DateTime lastActivity, bool isEnabled, bool needsReenrollment, bool checkInEnabled, DateTime? lastCheckInAt
});




}
/// @nodoc
class __$EmergencyAccessConfigCopyWithImpl<$Res>
    implements _$EmergencyAccessConfigCopyWith<$Res> {
  __$EmergencyAccessConfigCopyWithImpl(this._self, this._then);

  final _EmergencyAccessConfig _self;
  final $Res Function(_EmergencyAccessConfig) _then;

/// Create a copy of EmergencyAccessConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inactivityDays = null,Object? totalShares = null,Object? threshold = null,Object? lastActivity = null,Object? isEnabled = null,Object? needsReenrollment = null,Object? checkInEnabled = null,Object? lastCheckInAt = freezed,}) {
  return _then(_EmergencyAccessConfig(
inactivityDays: null == inactivityDays ? _self.inactivityDays : inactivityDays // ignore: cast_nullable_to_non_nullable
as int,totalShares: null == totalShares ? _self.totalShares : totalShares // ignore: cast_nullable_to_non_nullable
as int,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as int,lastActivity: null == lastActivity ? _self.lastActivity : lastActivity // ignore: cast_nullable_to_non_nullable
as DateTime,isEnabled: null == isEnabled ? _self.isEnabled : isEnabled // ignore: cast_nullable_to_non_nullable
as bool,needsReenrollment: null == needsReenrollment ? _self.needsReenrollment : needsReenrollment // ignore: cast_nullable_to_non_nullable
as bool,checkInEnabled: null == checkInEnabled ? _self.checkInEnabled : checkInEnabled // ignore: cast_nullable_to_non_nullable
as bool,lastCheckInAt: freezed == lastCheckInAt ? _self.lastCheckInAt : lastCheckInAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
