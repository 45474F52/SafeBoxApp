// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paired_device.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PairedDevice {

 String get fingerprint; DeviceIcon get deviceIcon; String get alias; String get publicKeyBase64; DateTime get pairedAt; DateTime? get lastSeenAt;
/// Create a copy of PairedDevice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PairedDeviceCopyWith<PairedDevice> get copyWith => _$PairedDeviceCopyWithImpl<PairedDevice>(this as PairedDevice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PairedDevice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PairedDevice&&(identical(other.fingerprint, _this.fingerprint) || other.fingerprint == _this.fingerprint)&&(identical(other.deviceIcon, _this.deviceIcon) || other.deviceIcon == _this.deviceIcon)&&(identical(other.alias, _this.alias) || other.alias == _this.alias)&&(identical(other.publicKeyBase64, _this.publicKeyBase64) || other.publicKeyBase64 == _this.publicKeyBase64)&&(identical(other.pairedAt, _this.pairedAt) || other.pairedAt == _this.pairedAt)&&(identical(other.lastSeenAt, _this.lastSeenAt) || other.lastSeenAt == _this.lastSeenAt));
}


@override
int get hashCode {
  final _this = this as PairedDevice;
  return Object.hash(runtimeType,_this.fingerprint,_this.deviceIcon,_this.alias,_this.publicKeyBase64,_this.pairedAt,_this.lastSeenAt);
}

@override
String toString() {
  final _this = this as PairedDevice;
  return 'PairedDevice(fingerprint: ${_this.fingerprint}, deviceIcon: ${_this.deviceIcon}, alias: ${_this.alias}, publicKeyBase64: ${_this.publicKeyBase64}, pairedAt: ${_this.pairedAt}, lastSeenAt: ${_this.lastSeenAt})';
}


}

/// @nodoc
abstract mixin class $PairedDeviceCopyWith<$Res>  {
  factory $PairedDeviceCopyWith(PairedDevice value, $Res Function(PairedDevice) _then) = _$PairedDeviceCopyWithImpl;
@useResult
$Res call({
 String fingerprint, DeviceIcon deviceIcon, String alias, String publicKeyBase64, DateTime pairedAt, DateTime? lastSeenAt
});




}
/// @nodoc
class _$PairedDeviceCopyWithImpl<$Res>
    implements $PairedDeviceCopyWith<$Res> {
  _$PairedDeviceCopyWithImpl(this._self, this._then);

  final PairedDevice _self;
  final $Res Function(PairedDevice) _then;

/// Create a copy of PairedDevice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fingerprint = null,Object? deviceIcon = null,Object? alias = null,Object? publicKeyBase64 = null,Object? pairedAt = null,Object? lastSeenAt = freezed,}) {
  return _then(PairedDevice(
fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,deviceIcon: null == deviceIcon ? _self.deviceIcon : deviceIcon // ignore: cast_nullable_to_non_nullable
as DeviceIcon,alias: null == alias ? _self.alias : alias // ignore: cast_nullable_to_non_nullable
as String,publicKeyBase64: null == publicKeyBase64 ? _self.publicKeyBase64 : publicKeyBase64 // ignore: cast_nullable_to_non_nullable
as String,pairedAt: null == pairedAt ? _self.pairedAt : pairedAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PairedDevice].
extension PairedDevicePatterns on PairedDevice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PairedDevice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PairedDevice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PairedDevice value)  $default,){
final _that = this;
switch (_that) {
case _PairedDevice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PairedDevice value)?  $default,){
final _that = this;
switch (_that) {
case _PairedDevice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fingerprint,  DeviceIcon deviceIcon,  String alias,  String publicKeyBase64,  DateTime pairedAt,  DateTime? lastSeenAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PairedDevice() when $default != null:
return $default(_that.fingerprint,_that.deviceIcon,_that.alias,_that.publicKeyBase64,_that.pairedAt,_that.lastSeenAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fingerprint,  DeviceIcon deviceIcon,  String alias,  String publicKeyBase64,  DateTime pairedAt,  DateTime? lastSeenAt)  $default,) {final _that = this;
switch (_that) {
case _PairedDevice():
return $default(_that.fingerprint,_that.deviceIcon,_that.alias,_that.publicKeyBase64,_that.pairedAt,_that.lastSeenAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fingerprint,  DeviceIcon deviceIcon,  String alias,  String publicKeyBase64,  DateTime pairedAt,  DateTime? lastSeenAt)?  $default,) {final _that = this;
switch (_that) {
case _PairedDevice() when $default != null:
return $default(_that.fingerprint,_that.deviceIcon,_that.alias,_that.publicKeyBase64,_that.pairedAt,_that.lastSeenAt);case _:
  return null;

}
}

}

/// @nodoc


class _PairedDevice implements PairedDevice {
  const _PairedDevice({required this.fingerprint, this.deviceIcon = DeviceIcon.auto, required this.alias, required this.publicKeyBase64, required this.pairedAt, this.lastSeenAt});
  

@override final  String fingerprint;
@override@JsonKey() final  DeviceIcon deviceIcon;
@override final  String alias;
@override final  String publicKeyBase64;
@override final  DateTime pairedAt;
@override final  DateTime? lastSeenAt;

/// Create a copy of PairedDevice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PairedDeviceCopyWith<_PairedDevice> get copyWith => __$PairedDeviceCopyWithImpl<_PairedDevice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PairedDevice&&(identical(other.fingerprint, fingerprint) || other.fingerprint == fingerprint)&&(identical(other.deviceIcon, deviceIcon) || other.deviceIcon == deviceIcon)&&(identical(other.alias, alias) || other.alias == alias)&&(identical(other.publicKeyBase64, publicKeyBase64) || other.publicKeyBase64 == publicKeyBase64)&&(identical(other.pairedAt, pairedAt) || other.pairedAt == pairedAt)&&(identical(other.lastSeenAt, lastSeenAt) || other.lastSeenAt == lastSeenAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,fingerprint,deviceIcon,alias,publicKeyBase64,pairedAt,lastSeenAt);
}

@override
String toString() {
    return 'PairedDevice(fingerprint: $fingerprint, deviceIcon: $deviceIcon, alias: $alias, publicKeyBase64: $publicKeyBase64, pairedAt: $pairedAt, lastSeenAt: $lastSeenAt)';
}


}

/// @nodoc
abstract mixin class _$PairedDeviceCopyWith<$Res> implements $PairedDeviceCopyWith<$Res> {
  factory _$PairedDeviceCopyWith(_PairedDevice value, $Res Function(_PairedDevice) _then) = __$PairedDeviceCopyWithImpl;
@override @useResult
$Res call({
 String fingerprint, DeviceIcon deviceIcon, String alias, String publicKeyBase64, DateTime pairedAt, DateTime? lastSeenAt
});




}
/// @nodoc
class __$PairedDeviceCopyWithImpl<$Res>
    implements _$PairedDeviceCopyWith<$Res> {
  __$PairedDeviceCopyWithImpl(this._self, this._then);

  final _PairedDevice _self;
  final $Res Function(_PairedDevice) _then;

/// Create a copy of PairedDevice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fingerprint = null,Object? deviceIcon = null,Object? alias = null,Object? publicKeyBase64 = null,Object? pairedAt = null,Object? lastSeenAt = freezed,}) {
  return _then(_PairedDevice(
fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,deviceIcon: null == deviceIcon ? _self.deviceIcon : deviceIcon // ignore: cast_nullable_to_non_nullable
as DeviceIcon,alias: null == alias ? _self.alias : alias // ignore: cast_nullable_to_non_nullable
as String,publicKeyBase64: null == publicKeyBase64 ? _self.publicKeyBase64 : publicKeyBase64 // ignore: cast_nullable_to_non_nullable
as String,pairedAt: null == pairedAt ? _self.pairedAt : pairedAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
