// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pairing_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PairingRequest {

 String get sessionId; String get alias; String get fingerprint; String get ip; int get port; String get sas; PairingRole get role;/// false = обе стороны уже доверяют друг другу (тихий reconnect).
 bool get requiresApproval; DateTime get expiresAt;
/// Create a copy of PairingRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PairingRequestCopyWith<PairingRequest> get copyWith => _$PairingRequestCopyWithImpl<PairingRequest>(this as PairingRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PairingRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PairingRequest&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.alias, _this.alias) || other.alias == _this.alias)&&(identical(other.fingerprint, _this.fingerprint) || other.fingerprint == _this.fingerprint)&&(identical(other.ip, _this.ip) || other.ip == _this.ip)&&(identical(other.port, _this.port) || other.port == _this.port)&&(identical(other.sas, _this.sas) || other.sas == _this.sas)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.requiresApproval, _this.requiresApproval) || other.requiresApproval == _this.requiresApproval)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}


@override
int get hashCode {
  final _this = this as PairingRequest;
  return Object.hash(runtimeType,_this.sessionId,_this.alias,_this.fingerprint,_this.ip,_this.port,_this.sas,_this.role,_this.requiresApproval,_this.expiresAt);
}

@override
String toString() {
  final _this = this as PairingRequest;
  return 'PairingRequest(sessionId: ${_this.sessionId}, alias: ${_this.alias}, fingerprint: ${_this.fingerprint}, ip: ${_this.ip}, port: ${_this.port}, sas: ${_this.sas}, role: ${_this.role}, requiresApproval: ${_this.requiresApproval}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $PairingRequestCopyWith<$Res>  {
  factory $PairingRequestCopyWith(PairingRequest value, $Res Function(PairingRequest) _then) = _$PairingRequestCopyWithImpl;
@useResult
$Res call({
 String sessionId, String alias, String fingerprint, String ip, int port, String sas, PairingRole role, bool requiresApproval, DateTime expiresAt
});




}
/// @nodoc
class _$PairingRequestCopyWithImpl<$Res>
    implements $PairingRequestCopyWith<$Res> {
  _$PairingRequestCopyWithImpl(this._self, this._then);

  final PairingRequest _self;
  final $Res Function(PairingRequest) _then;

/// Create a copy of PairingRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessionId = null,Object? alias = null,Object? fingerprint = null,Object? ip = null,Object? port = null,Object? sas = null,Object? role = null,Object? requiresApproval = null,Object? expiresAt = null,}) {
  return _then(PairingRequest(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,alias: null == alias ? _self.alias : alias // ignore: cast_nullable_to_non_nullable
as String,fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,sas: null == sas ? _self.sas : sas // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as PairingRole,requiresApproval: null == requiresApproval ? _self.requiresApproval : requiresApproval // ignore: cast_nullable_to_non_nullable
as bool,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PairingRequest].
extension PairingRequestPatterns on PairingRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PairingRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PairingRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PairingRequest value)  $default,){
final _that = this;
switch (_that) {
case _PairingRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PairingRequest value)?  $default,){
final _that = this;
switch (_that) {
case _PairingRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sessionId,  String alias,  String fingerprint,  String ip,  int port,  String sas,  PairingRole role,  bool requiresApproval,  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PairingRequest() when $default != null:
return $default(_that.sessionId,_that.alias,_that.fingerprint,_that.ip,_that.port,_that.sas,_that.role,_that.requiresApproval,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sessionId,  String alias,  String fingerprint,  String ip,  int port,  String sas,  PairingRole role,  bool requiresApproval,  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _PairingRequest():
return $default(_that.sessionId,_that.alias,_that.fingerprint,_that.ip,_that.port,_that.sas,_that.role,_that.requiresApproval,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sessionId,  String alias,  String fingerprint,  String ip,  int port,  String sas,  PairingRole role,  bool requiresApproval,  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _PairingRequest() when $default != null:
return $default(_that.sessionId,_that.alias,_that.fingerprint,_that.ip,_that.port,_that.sas,_that.role,_that.requiresApproval,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc


class _PairingRequest implements PairingRequest {
  const _PairingRequest({required this.sessionId, required this.alias, required this.fingerprint, required this.ip, required this.port, required this.sas, required this.role, required this.requiresApproval, required this.expiresAt});
  

@override final  String sessionId;
@override final  String alias;
@override final  String fingerprint;
@override final  String ip;
@override final  int port;
@override final  String sas;
@override final  PairingRole role;
/// false = обе стороны уже доверяют друг другу (тихий reconnect).
@override final  bool requiresApproval;
@override final  DateTime expiresAt;

/// Create a copy of PairingRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PairingRequestCopyWith<_PairingRequest> get copyWith => __$PairingRequestCopyWithImpl<_PairingRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PairingRequest&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.alias, alias) || other.alias == alias)&&(identical(other.fingerprint, fingerprint) || other.fingerprint == fingerprint)&&(identical(other.ip, ip) || other.ip == ip)&&(identical(other.port, port) || other.port == port)&&(identical(other.sas, sas) || other.sas == sas)&&(identical(other.role, role) || other.role == role)&&(identical(other.requiresApproval, requiresApproval) || other.requiresApproval == requiresApproval)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sessionId,alias,fingerprint,ip,port,sas,role,requiresApproval,expiresAt);
}

@override
String toString() {
    return 'PairingRequest(sessionId: $sessionId, alias: $alias, fingerprint: $fingerprint, ip: $ip, port: $port, sas: $sas, role: $role, requiresApproval: $requiresApproval, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$PairingRequestCopyWith<$Res> implements $PairingRequestCopyWith<$Res> {
  factory _$PairingRequestCopyWith(_PairingRequest value, $Res Function(_PairingRequest) _then) = __$PairingRequestCopyWithImpl;
@override @useResult
$Res call({
 String sessionId, String alias, String fingerprint, String ip, int port, String sas, PairingRole role, bool requiresApproval, DateTime expiresAt
});




}
/// @nodoc
class __$PairingRequestCopyWithImpl<$Res>
    implements _$PairingRequestCopyWith<$Res> {
  __$PairingRequestCopyWithImpl(this._self, this._then);

  final _PairingRequest _self;
  final $Res Function(_PairingRequest) _then;

/// Create a copy of PairingRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sessionId = null,Object? alias = null,Object? fingerprint = null,Object? ip = null,Object? port = null,Object? sas = null,Object? role = null,Object? requiresApproval = null,Object? expiresAt = null,}) {
  return _then(_PairingRequest(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,alias: null == alias ? _self.alias : alias // ignore: cast_nullable_to_non_nullable
as String,fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,sas: null == sas ? _self.sas : sas // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as PairingRole,requiresApproval: null == requiresApproval ? _self.requiresApproval : requiresApproval // ignore: cast_nullable_to_non_nullable
as bool,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
