// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recovery_kit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecoveryKit {

 Sensitive<String> get mnemonic; List<Sensitive<String>> get shares; int get threshold; int get total;
/// Create a copy of RecoveryKit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecoveryKitCopyWith<RecoveryKit> get copyWith => _$RecoveryKitCopyWithImpl<RecoveryKit>(this as RecoveryKit, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecoveryKit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecoveryKit&&(identical(other.mnemonic, _this.mnemonic) || other.mnemonic == _this.mnemonic)&&const DeepCollectionEquality().equals(other.shares, _this.shares)&&(identical(other.threshold, _this.threshold) || other.threshold == _this.threshold)&&(identical(other.total, _this.total) || other.total == _this.total));
}


@override
int get hashCode {
  final _this = this as RecoveryKit;
  return Object.hash(runtimeType,_this.mnemonic,const DeepCollectionEquality().hash(_this.shares),_this.threshold,_this.total);
}

@override
String toString() {
  final _this = this as RecoveryKit;
  return 'RecoveryKit(mnemonic: ${_this.mnemonic}, shares: ${_this.shares}, threshold: ${_this.threshold}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $RecoveryKitCopyWith<$Res>  {
  factory $RecoveryKitCopyWith(RecoveryKit value, $Res Function(RecoveryKit) _then) = _$RecoveryKitCopyWithImpl;
@useResult
$Res call({
 Sensitive<String> mnemonic, List<Sensitive<String>> shares, int threshold, int total
});




}
/// @nodoc
class _$RecoveryKitCopyWithImpl<$Res>
    implements $RecoveryKitCopyWith<$Res> {
  _$RecoveryKitCopyWithImpl(this._self, this._then);

  final RecoveryKit _self;
  final $Res Function(RecoveryKit) _then;

/// Create a copy of RecoveryKit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mnemonic = null,Object? shares = null,Object? threshold = null,Object? total = null,}) {
  return _then(RecoveryKit(
mnemonic: null == mnemonic ? _self.mnemonic : mnemonic // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,shares: null == shares ? _self.shares : shares // ignore: cast_nullable_to_non_nullable
as List<Sensitive<String>>,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RecoveryKit].
extension RecoveryKitPatterns on RecoveryKit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecoveryKit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecoveryKit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecoveryKit value)  $default,){
final _that = this;
switch (_that) {
case _RecoveryKit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecoveryKit value)?  $default,){
final _that = this;
switch (_that) {
case _RecoveryKit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Sensitive<String> mnemonic,  List<Sensitive<String>> shares,  int threshold,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecoveryKit() when $default != null:
return $default(_that.mnemonic,_that.shares,_that.threshold,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Sensitive<String> mnemonic,  List<Sensitive<String>> shares,  int threshold,  int total)  $default,) {final _that = this;
switch (_that) {
case _RecoveryKit():
return $default(_that.mnemonic,_that.shares,_that.threshold,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Sensitive<String> mnemonic,  List<Sensitive<String>> shares,  int threshold,  int total)?  $default,) {final _that = this;
switch (_that) {
case _RecoveryKit() when $default != null:
return $default(_that.mnemonic,_that.shares,_that.threshold,_that.total);case _:
  return null;

}
}

}

/// @nodoc


class _RecoveryKit implements RecoveryKit {
  const _RecoveryKit({required this.mnemonic, required  List<Sensitive<String>> shares, required this.threshold, required this.total}): _shares = shares;
  

@override final  Sensitive<String> mnemonic;
 final  List<Sensitive<String>> _shares;
@override List<Sensitive<String>> get shares {
  if (_shares is EqualUnmodifiableListView) return _shares;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_shares);
}

@override final  int threshold;
@override final  int total;

/// Create a copy of RecoveryKit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecoveryKitCopyWith<_RecoveryKit> get copyWith => __$RecoveryKitCopyWithImpl<_RecoveryKit>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecoveryKit&&(identical(other.mnemonic, mnemonic) || other.mnemonic == mnemonic)&&const DeepCollectionEquality().equals(other.shares, _shares)&&(identical(other.threshold, threshold) || other.threshold == threshold)&&(identical(other.total, total) || other.total == total));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mnemonic,const DeepCollectionEquality().hash(_shares),threshold,total);
}

@override
String toString() {
    return 'RecoveryKit(mnemonic: $mnemonic, shares: $shares, threshold: $threshold, total: $total)';
}


}

/// @nodoc
abstract mixin class _$RecoveryKitCopyWith<$Res> implements $RecoveryKitCopyWith<$Res> {
  factory _$RecoveryKitCopyWith(_RecoveryKit value, $Res Function(_RecoveryKit) _then) = __$RecoveryKitCopyWithImpl;
@override @useResult
$Res call({
 Sensitive<String> mnemonic, List<Sensitive<String>> shares, int threshold, int total
});




}
/// @nodoc
class __$RecoveryKitCopyWithImpl<$Res>
    implements _$RecoveryKitCopyWith<$Res> {
  __$RecoveryKitCopyWithImpl(this._self, this._then);

  final _RecoveryKit _self;
  final $Res Function(_RecoveryKit) _then;

/// Create a copy of RecoveryKit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mnemonic = null,Object? shares = null,Object? threshold = null,Object? total = null,}) {
  return _then(_RecoveryKit(
mnemonic: null == mnemonic ? _self.mnemonic : mnemonic // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,shares: null == shares ? _self._shares : shares // ignore: cast_nullable_to_non_nullable
as List<Sensitive<String>>,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
