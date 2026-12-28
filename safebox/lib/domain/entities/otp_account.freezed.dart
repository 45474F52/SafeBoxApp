// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'otp_account.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OtpAccount {

 String get id; String get issuer; String get account; Sensitive<String> get secret; OtpType get type; OtpAlgorithm get algorithm; int get digits; int get periodSeconds; int get counter; List<String> get tags; bool get favorite; DateTime get createdAt; DateTime get updatedAt; DateTime? get deletedAt; Map<String, int> get vectorClock;
/// Create a copy of OtpAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OtpAccountCopyWith<OtpAccount> get copyWith => _$OtpAccountCopyWithImpl<OtpAccount>(this as OtpAccount, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OtpAccount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OtpAccount&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.issuer, _this.issuer) || other.issuer == _this.issuer)&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.secret, _this.secret) || other.secret == _this.secret)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.algorithm, _this.algorithm) || other.algorithm == _this.algorithm)&&(identical(other.digits, _this.digits) || other.digits == _this.digits)&&(identical(other.periodSeconds, _this.periodSeconds) || other.periodSeconds == _this.periodSeconds)&&(identical(other.counter, _this.counter) || other.counter == _this.counter)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt)&&const DeepCollectionEquality().equals(other.vectorClock, _this.vectorClock));
}


@override
int get hashCode {
  final _this = this as OtpAccount;
  return Object.hash(runtimeType,_this.id,_this.issuer,_this.account,_this.secret,_this.type,_this.algorithm,_this.digits,_this.periodSeconds,_this.counter,const DeepCollectionEquality().hash(_this.tags),_this.favorite,_this.createdAt,_this.updatedAt,_this.deletedAt,const DeepCollectionEquality().hash(_this.vectorClock));
}



}

/// @nodoc
abstract mixin class $OtpAccountCopyWith<$Res>  {
  factory $OtpAccountCopyWith(OtpAccount value, $Res Function(OtpAccount) _then) = _$OtpAccountCopyWithImpl;
@useResult
$Res call({
 String id, String issuer, String account, Sensitive<String> secret, OtpType type, OtpAlgorithm algorithm, int digits, int periodSeconds, int counter, List<String> tags, bool favorite, DateTime createdAt, DateTime updatedAt, DateTime? deletedAt, Map<String, int> vectorClock
});




}
/// @nodoc
class _$OtpAccountCopyWithImpl<$Res>
    implements $OtpAccountCopyWith<$Res> {
  _$OtpAccountCopyWithImpl(this._self, this._then);

  final OtpAccount _self;
  final $Res Function(OtpAccount) _then;

/// Create a copy of OtpAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? issuer = null,Object? account = null,Object? secret = null,Object? type = null,Object? algorithm = null,Object? digits = null,Object? periodSeconds = null,Object? counter = null,Object? tags = null,Object? favorite = null,Object? createdAt = null,Object? updatedAt = null,Object? deletedAt = freezed,Object? vectorClock = null,}) {
  return _then(OtpAccount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,issuer: null == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String,secret: null == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as OtpType,algorithm: null == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as OtpAlgorithm,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,periodSeconds: null == periodSeconds ? _self.periodSeconds : periodSeconds // ignore: cast_nullable_to_non_nullable
as int,counter: null == counter ? _self.counter : counter // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,vectorClock: null == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [OtpAccount].
extension OtpAccountPatterns on OtpAccount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OtpAccount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OtpAccount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OtpAccount value)  $default,){
final _that = this;
switch (_that) {
case _OtpAccount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OtpAccount value)?  $default,){
final _that = this;
switch (_that) {
case _OtpAccount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String issuer,  String account,  Sensitive<String> secret,  OtpType type,  OtpAlgorithm algorithm,  int digits,  int periodSeconds,  int counter,  List<String> tags,  bool favorite,  DateTime createdAt,  DateTime updatedAt,  DateTime? deletedAt,  Map<String, int> vectorClock)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OtpAccount() when $default != null:
return $default(_that.id,_that.issuer,_that.account,_that.secret,_that.type,_that.algorithm,_that.digits,_that.periodSeconds,_that.counter,_that.tags,_that.favorite,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.vectorClock);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String issuer,  String account,  Sensitive<String> secret,  OtpType type,  OtpAlgorithm algorithm,  int digits,  int periodSeconds,  int counter,  List<String> tags,  bool favorite,  DateTime createdAt,  DateTime updatedAt,  DateTime? deletedAt,  Map<String, int> vectorClock)  $default,) {final _that = this;
switch (_that) {
case _OtpAccount():
return $default(_that.id,_that.issuer,_that.account,_that.secret,_that.type,_that.algorithm,_that.digits,_that.periodSeconds,_that.counter,_that.tags,_that.favorite,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.vectorClock);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String issuer,  String account,  Sensitive<String> secret,  OtpType type,  OtpAlgorithm algorithm,  int digits,  int periodSeconds,  int counter,  List<String> tags,  bool favorite,  DateTime createdAt,  DateTime updatedAt,  DateTime? deletedAt,  Map<String, int> vectorClock)?  $default,) {final _that = this;
switch (_that) {
case _OtpAccount() when $default != null:
return $default(_that.id,_that.issuer,_that.account,_that.secret,_that.type,_that.algorithm,_that.digits,_that.periodSeconds,_that.counter,_that.tags,_that.favorite,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.vectorClock);case _:
  return null;

}
}

}

/// @nodoc


class _OtpAccount extends OtpAccount {
  const _OtpAccount({required this.id, this.issuer = '', this.account = '', required this.secret, this.type = OtpType.totp, this.algorithm = OtpAlgorithm.sha1, this.digits = 6, this.periodSeconds = 30, this.counter = 0,  List<String> tags = const <String>[], this.favorite = false, required this.createdAt, required this.updatedAt, this.deletedAt,  Map<String, int> vectorClock = const <String, int>{}}): assert(digits >= 6 && digits <= 8),assert(periodSeconds > 0),assert(counter >= 0),_tags = tags,_vectorClock = vectorClock,super._();
  

@override final  String id;
@override@JsonKey() final  String issuer;
@override@JsonKey() final  String account;
@override final  Sensitive<String> secret;
@override@JsonKey() final  OtpType type;
@override@JsonKey() final  OtpAlgorithm algorithm;
@override@JsonKey() final  int digits;
@override@JsonKey() final  int periodSeconds;
@override@JsonKey() final  int counter;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  bool favorite;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime? deletedAt;
 final  Map<String, int> _vectorClock;
@override@JsonKey() Map<String, int> get vectorClock {
  if (_vectorClock is EqualUnmodifiableMapView) return _vectorClock;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_vectorClock);
}


/// Create a copy of OtpAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OtpAccountCopyWith<_OtpAccount> get copyWith => __$OtpAccountCopyWithImpl<_OtpAccount>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OtpAccount&&(identical(other.id, id) || other.id == id)&&(identical(other.issuer, issuer) || other.issuer == issuer)&&(identical(other.account, account) || other.account == account)&&(identical(other.secret, secret) || other.secret == secret)&&(identical(other.type, type) || other.type == type)&&(identical(other.algorithm, algorithm) || other.algorithm == algorithm)&&(identical(other.digits, digits) || other.digits == digits)&&(identical(other.periodSeconds, periodSeconds) || other.periodSeconds == periodSeconds)&&(identical(other.counter, counter) || other.counter == counter)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.favorite, favorite) || other.favorite == favorite)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&const DeepCollectionEquality().equals(other.vectorClock, _vectorClock));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,issuer,account,secret,type,algorithm,digits,periodSeconds,counter,const DeepCollectionEquality().hash(_tags),favorite,createdAt,updatedAt,deletedAt,const DeepCollectionEquality().hash(_vectorClock));
}



}

/// @nodoc
abstract mixin class _$OtpAccountCopyWith<$Res> implements $OtpAccountCopyWith<$Res> {
  factory _$OtpAccountCopyWith(_OtpAccount value, $Res Function(_OtpAccount) _then) = __$OtpAccountCopyWithImpl;
@override @useResult
$Res call({
 String id, String issuer, String account, Sensitive<String> secret, OtpType type, OtpAlgorithm algorithm, int digits, int periodSeconds, int counter, List<String> tags, bool favorite, DateTime createdAt, DateTime updatedAt, DateTime? deletedAt, Map<String, int> vectorClock
});




}
/// @nodoc
class __$OtpAccountCopyWithImpl<$Res>
    implements _$OtpAccountCopyWith<$Res> {
  __$OtpAccountCopyWithImpl(this._self, this._then);

  final _OtpAccount _self;
  final $Res Function(_OtpAccount) _then;

/// Create a copy of OtpAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? issuer = null,Object? account = null,Object? secret = null,Object? type = null,Object? algorithm = null,Object? digits = null,Object? periodSeconds = null,Object? counter = null,Object? tags = null,Object? favorite = null,Object? createdAt = null,Object? updatedAt = null,Object? deletedAt = freezed,Object? vectorClock = null,}) {
  return _then(_OtpAccount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,issuer: null == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String,secret: null == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as OtpType,algorithm: null == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as OtpAlgorithm,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,periodSeconds: null == periodSeconds ? _self.periodSeconds : periodSeconds // ignore: cast_nullable_to_non_nullable
as int,counter: null == counter ? _self.counter : counter // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,vectorClock: null == vectorClock ? _self._vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}


}

// dart format on
