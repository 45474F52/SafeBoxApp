// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'peer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Peer {

 String get alias; DeviceIcon get deviceIcon; String get ip; int get port; String get fingerprint; bool get isPaired;
/// Create a copy of Peer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PeerCopyWith<Peer> get copyWith => _$PeerCopyWithImpl<Peer>(this as Peer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Peer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Peer&&(identical(other.alias, _this.alias) || other.alias == _this.alias)&&(identical(other.deviceIcon, _this.deviceIcon) || other.deviceIcon == _this.deviceIcon)&&(identical(other.ip, _this.ip) || other.ip == _this.ip)&&(identical(other.port, _this.port) || other.port == _this.port)&&(identical(other.fingerprint, _this.fingerprint) || other.fingerprint == _this.fingerprint)&&(identical(other.isPaired, _this.isPaired) || other.isPaired == _this.isPaired));
}


@override
int get hashCode {
  final _this = this as Peer;
  return Object.hash(runtimeType,_this.alias,_this.deviceIcon,_this.ip,_this.port,_this.fingerprint,_this.isPaired);
}

@override
String toString() {
  final _this = this as Peer;
  return 'Peer(alias: ${_this.alias}, deviceIcon: ${_this.deviceIcon}, ip: ${_this.ip}, port: ${_this.port}, fingerprint: ${_this.fingerprint}, isPaired: ${_this.isPaired})';
}


}

/// @nodoc
abstract mixin class $PeerCopyWith<$Res>  {
  factory $PeerCopyWith(Peer value, $Res Function(Peer) _then) = _$PeerCopyWithImpl;
@useResult
$Res call({
 String alias, DeviceIcon deviceIcon, String ip, int port, String fingerprint, bool isPaired
});




}
/// @nodoc
class _$PeerCopyWithImpl<$Res>
    implements $PeerCopyWith<$Res> {
  _$PeerCopyWithImpl(this._self, this._then);

  final Peer _self;
  final $Res Function(Peer) _then;

/// Create a copy of Peer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? alias = null,Object? deviceIcon = null,Object? ip = null,Object? port = null,Object? fingerprint = null,Object? isPaired = null,}) {
  return _then(Peer(
alias: null == alias ? _self.alias : alias // ignore: cast_nullable_to_non_nullable
as String,deviceIcon: null == deviceIcon ? _self.deviceIcon : deviceIcon // ignore: cast_nullable_to_non_nullable
as DeviceIcon,ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,isPaired: null == isPaired ? _self.isPaired : isPaired // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Peer].
extension PeerPatterns on Peer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Peer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Peer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Peer value)  $default,){
final _that = this;
switch (_that) {
case _Peer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Peer value)?  $default,){
final _that = this;
switch (_that) {
case _Peer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String alias,  DeviceIcon deviceIcon,  String ip,  int port,  String fingerprint,  bool isPaired)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Peer() when $default != null:
return $default(_that.alias,_that.deviceIcon,_that.ip,_that.port,_that.fingerprint,_that.isPaired);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String alias,  DeviceIcon deviceIcon,  String ip,  int port,  String fingerprint,  bool isPaired)  $default,) {final _that = this;
switch (_that) {
case _Peer():
return $default(_that.alias,_that.deviceIcon,_that.ip,_that.port,_that.fingerprint,_that.isPaired);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String alias,  DeviceIcon deviceIcon,  String ip,  int port,  String fingerprint,  bool isPaired)?  $default,) {final _that = this;
switch (_that) {
case _Peer() when $default != null:
return $default(_that.alias,_that.deviceIcon,_that.ip,_that.port,_that.fingerprint,_that.isPaired);case _:
  return null;

}
}

}

/// @nodoc


class _Peer implements Peer {
  const _Peer({required this.alias, this.deviceIcon = DeviceIcon.auto, required this.ip, required this.port, required this.fingerprint, required this.isPaired});
  

@override final  String alias;
@override@JsonKey() final  DeviceIcon deviceIcon;
@override final  String ip;
@override final  int port;
@override final  String fingerprint;
@override final  bool isPaired;

/// Create a copy of Peer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PeerCopyWith<_Peer> get copyWith => __$PeerCopyWithImpl<_Peer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Peer&&(identical(other.alias, alias) || other.alias == alias)&&(identical(other.deviceIcon, deviceIcon) || other.deviceIcon == deviceIcon)&&(identical(other.ip, ip) || other.ip == ip)&&(identical(other.port, port) || other.port == port)&&(identical(other.fingerprint, fingerprint) || other.fingerprint == fingerprint)&&(identical(other.isPaired, isPaired) || other.isPaired == isPaired));
}


@override
int get hashCode {
    return Object.hash(runtimeType,alias,deviceIcon,ip,port,fingerprint,isPaired);
}

@override
String toString() {
    return 'Peer(alias: $alias, deviceIcon: $deviceIcon, ip: $ip, port: $port, fingerprint: $fingerprint, isPaired: $isPaired)';
}


}

/// @nodoc
abstract mixin class _$PeerCopyWith<$Res> implements $PeerCopyWith<$Res> {
  factory _$PeerCopyWith(_Peer value, $Res Function(_Peer) _then) = __$PeerCopyWithImpl;
@override @useResult
$Res call({
 String alias, DeviceIcon deviceIcon, String ip, int port, String fingerprint, bool isPaired
});




}
/// @nodoc
class __$PeerCopyWithImpl<$Res>
    implements _$PeerCopyWith<$Res> {
  __$PeerCopyWithImpl(this._self, this._then);

  final _Peer _self;
  final $Res Function(_Peer) _then;

/// Create a copy of Peer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? alias = null,Object? deviceIcon = null,Object? ip = null,Object? port = null,Object? fingerprint = null,Object? isPaired = null,}) {
  return _then(_Peer(
alias: null == alias ? _self.alias : alias // ignore: cast_nullable_to_non_nullable
as String,deviceIcon: null == deviceIcon ? _self.deviceIcon : deviceIcon // ignore: cast_nullable_to_non_nullable
as DeviceIcon,ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,isPaired: null == isPaired ? _self.isPaired : isPaired // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
