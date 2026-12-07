// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'brute_force_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BruteForceState {

 int get failedAttempts; DateTime? get lockoutUntil; DateTime get lastAttemptAt;
/// Create a copy of BruteForceState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BruteForceStateCopyWith<BruteForceState> get copyWith => _$BruteForceStateCopyWithImpl<BruteForceState>(this as BruteForceState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BruteForceState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BruteForceState&&(identical(other.failedAttempts, _this.failedAttempts) || other.failedAttempts == _this.failedAttempts)&&(identical(other.lockoutUntil, _this.lockoutUntil) || other.lockoutUntil == _this.lockoutUntil)&&(identical(other.lastAttemptAt, _this.lastAttemptAt) || other.lastAttemptAt == _this.lastAttemptAt));
}


@override
int get hashCode {
  final _this = this as BruteForceState;
  return Object.hash(runtimeType,_this.failedAttempts,_this.lockoutUntil,_this.lastAttemptAt);
}

@override
String toString() {
  final _this = this as BruteForceState;
  return 'BruteForceState(failedAttempts: ${_this.failedAttempts}, lockoutUntil: ${_this.lockoutUntil}, lastAttemptAt: ${_this.lastAttemptAt})';
}


}

/// @nodoc
abstract mixin class $BruteForceStateCopyWith<$Res>  {
  factory $BruteForceStateCopyWith(BruteForceState value, $Res Function(BruteForceState) _then) = _$BruteForceStateCopyWithImpl;
@useResult
$Res call({
 int failedAttempts, DateTime? lockoutUntil, DateTime lastAttemptAt
});




}
/// @nodoc
class _$BruteForceStateCopyWithImpl<$Res>
    implements $BruteForceStateCopyWith<$Res> {
  _$BruteForceStateCopyWithImpl(this._self, this._then);

  final BruteForceState _self;
  final $Res Function(BruteForceState) _then;

/// Create a copy of BruteForceState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? failedAttempts = null,Object? lockoutUntil = freezed,Object? lastAttemptAt = null,}) {
  return _then(BruteForceState(
failedAttempts: null == failedAttempts ? _self.failedAttempts : failedAttempts // ignore: cast_nullable_to_non_nullable
as int,lockoutUntil: freezed == lockoutUntil ? _self.lockoutUntil : lockoutUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,lastAttemptAt: null == lastAttemptAt ? _self.lastAttemptAt : lastAttemptAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [BruteForceState].
extension BruteForceStatePatterns on BruteForceState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BruteForceState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BruteForceState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BruteForceState value)  $default,){
final _that = this;
switch (_that) {
case _BruteForceState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BruteForceState value)?  $default,){
final _that = this;
switch (_that) {
case _BruteForceState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int failedAttempts,  DateTime? lockoutUntil,  DateTime lastAttemptAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BruteForceState() when $default != null:
return $default(_that.failedAttempts,_that.lockoutUntil,_that.lastAttemptAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int failedAttempts,  DateTime? lockoutUntil,  DateTime lastAttemptAt)  $default,) {final _that = this;
switch (_that) {
case _BruteForceState():
return $default(_that.failedAttempts,_that.lockoutUntil,_that.lastAttemptAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int failedAttempts,  DateTime? lockoutUntil,  DateTime lastAttemptAt)?  $default,) {final _that = this;
switch (_that) {
case _BruteForceState() when $default != null:
return $default(_that.failedAttempts,_that.lockoutUntil,_that.lastAttemptAt);case _:
  return null;

}
}

}

/// @nodoc


class _BruteForceState implements BruteForceState {
  const _BruteForceState({required this.failedAttempts, required this.lockoutUntil, required this.lastAttemptAt});
  

@override final  int failedAttempts;
@override final  DateTime? lockoutUntil;
@override final  DateTime lastAttemptAt;

/// Create a copy of BruteForceState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BruteForceStateCopyWith<_BruteForceState> get copyWith => __$BruteForceStateCopyWithImpl<_BruteForceState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BruteForceState&&(identical(other.failedAttempts, failedAttempts) || other.failedAttempts == failedAttempts)&&(identical(other.lockoutUntil, lockoutUntil) || other.lockoutUntil == lockoutUntil)&&(identical(other.lastAttemptAt, lastAttemptAt) || other.lastAttemptAt == lastAttemptAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failedAttempts,lockoutUntil,lastAttemptAt);
}

@override
String toString() {
    return 'BruteForceState(failedAttempts: $failedAttempts, lockoutUntil: $lockoutUntil, lastAttemptAt: $lastAttemptAt)';
}


}

/// @nodoc
abstract mixin class _$BruteForceStateCopyWith<$Res> implements $BruteForceStateCopyWith<$Res> {
  factory _$BruteForceStateCopyWith(_BruteForceState value, $Res Function(_BruteForceState) _then) = __$BruteForceStateCopyWithImpl;
@override @useResult
$Res call({
 int failedAttempts, DateTime? lockoutUntil, DateTime lastAttemptAt
});




}
/// @nodoc
class __$BruteForceStateCopyWithImpl<$Res>
    implements _$BruteForceStateCopyWith<$Res> {
  __$BruteForceStateCopyWithImpl(this._self, this._then);

  final _BruteForceState _self;
  final $Res Function(_BruteForceState) _then;

/// Create a copy of BruteForceState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? failedAttempts = null,Object? lockoutUntil = freezed,Object? lastAttemptAt = null,}) {
  return _then(_BruteForceState(
failedAttempts: null == failedAttempts ? _self.failedAttempts : failedAttempts // ignore: cast_nullable_to_non_nullable
as int,lockoutUntil: freezed == lockoutUntil ? _self.lockoutUntil : lockoutUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,lastAttemptAt: null == lastAttemptAt ? _self.lastAttemptAt : lastAttemptAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
