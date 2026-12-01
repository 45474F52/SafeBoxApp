// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'generator_defaults.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GeneratorDefaults {

 int get length; bool get lowercase; bool get uppercase; bool get digits; bool get symbols; bool get excludeSimilar; bool get excludeAmbiguous;
/// Create a copy of GeneratorDefaults
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GeneratorDefaultsCopyWith<GeneratorDefaults> get copyWith => _$GeneratorDefaultsCopyWithImpl<GeneratorDefaults>(this as GeneratorDefaults, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GeneratorDefaults;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GeneratorDefaults&&(identical(other.length, _this.length) || other.length == _this.length)&&(identical(other.lowercase, _this.lowercase) || other.lowercase == _this.lowercase)&&(identical(other.uppercase, _this.uppercase) || other.uppercase == _this.uppercase)&&(identical(other.digits, _this.digits) || other.digits == _this.digits)&&(identical(other.symbols, _this.symbols) || other.symbols == _this.symbols)&&(identical(other.excludeSimilar, _this.excludeSimilar) || other.excludeSimilar == _this.excludeSimilar)&&(identical(other.excludeAmbiguous, _this.excludeAmbiguous) || other.excludeAmbiguous == _this.excludeAmbiguous));
}


@override
int get hashCode {
  final _this = this as GeneratorDefaults;
  return Object.hash(runtimeType,_this.length,_this.lowercase,_this.uppercase,_this.digits,_this.symbols,_this.excludeSimilar,_this.excludeAmbiguous);
}

@override
String toString() {
  final _this = this as GeneratorDefaults;
  return 'GeneratorDefaults(length: ${_this.length}, lowercase: ${_this.lowercase}, uppercase: ${_this.uppercase}, digits: ${_this.digits}, symbols: ${_this.symbols}, excludeSimilar: ${_this.excludeSimilar}, excludeAmbiguous: ${_this.excludeAmbiguous})';
}


}

/// @nodoc
abstract mixin class $GeneratorDefaultsCopyWith<$Res>  {
  factory $GeneratorDefaultsCopyWith(GeneratorDefaults value, $Res Function(GeneratorDefaults) _then) = _$GeneratorDefaultsCopyWithImpl;
@useResult
$Res call({
 int length, bool lowercase, bool uppercase, bool digits, bool symbols, bool excludeSimilar, bool excludeAmbiguous
});




}
/// @nodoc
class _$GeneratorDefaultsCopyWithImpl<$Res>
    implements $GeneratorDefaultsCopyWith<$Res> {
  _$GeneratorDefaultsCopyWithImpl(this._self, this._then);

  final GeneratorDefaults _self;
  final $Res Function(GeneratorDefaults) _then;

/// Create a copy of GeneratorDefaults
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? length = null,Object? lowercase = null,Object? uppercase = null,Object? digits = null,Object? symbols = null,Object? excludeSimilar = null,Object? excludeAmbiguous = null,}) {
  return _then(GeneratorDefaults(
length: null == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as int,lowercase: null == lowercase ? _self.lowercase : lowercase // ignore: cast_nullable_to_non_nullable
as bool,uppercase: null == uppercase ? _self.uppercase : uppercase // ignore: cast_nullable_to_non_nullable
as bool,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as bool,symbols: null == symbols ? _self.symbols : symbols // ignore: cast_nullable_to_non_nullable
as bool,excludeSimilar: null == excludeSimilar ? _self.excludeSimilar : excludeSimilar // ignore: cast_nullable_to_non_nullable
as bool,excludeAmbiguous: null == excludeAmbiguous ? _self.excludeAmbiguous : excludeAmbiguous // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GeneratorDefaults].
extension GeneratorDefaultsPatterns on GeneratorDefaults {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GeneratorDefaults value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GeneratorDefaults() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GeneratorDefaults value)  $default,){
final _that = this;
switch (_that) {
case _GeneratorDefaults():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GeneratorDefaults value)?  $default,){
final _that = this;
switch (_that) {
case _GeneratorDefaults() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int length,  bool lowercase,  bool uppercase,  bool digits,  bool symbols,  bool excludeSimilar,  bool excludeAmbiguous)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GeneratorDefaults() when $default != null:
return $default(_that.length,_that.lowercase,_that.uppercase,_that.digits,_that.symbols,_that.excludeSimilar,_that.excludeAmbiguous);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int length,  bool lowercase,  bool uppercase,  bool digits,  bool symbols,  bool excludeSimilar,  bool excludeAmbiguous)  $default,) {final _that = this;
switch (_that) {
case _GeneratorDefaults():
return $default(_that.length,_that.lowercase,_that.uppercase,_that.digits,_that.symbols,_that.excludeSimilar,_that.excludeAmbiguous);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int length,  bool lowercase,  bool uppercase,  bool digits,  bool symbols,  bool excludeSimilar,  bool excludeAmbiguous)?  $default,) {final _that = this;
switch (_that) {
case _GeneratorDefaults() when $default != null:
return $default(_that.length,_that.lowercase,_that.uppercase,_that.digits,_that.symbols,_that.excludeSimilar,_that.excludeAmbiguous);case _:
  return null;

}
}

}

/// @nodoc


class _GeneratorDefaults implements GeneratorDefaults {
  const _GeneratorDefaults({this.length = 20, this.lowercase = true, this.uppercase = true, this.digits = true, this.symbols = true, this.excludeSimilar = false, this.excludeAmbiguous = false}): assert(length >= 4 && length <= 128);
  

@override@JsonKey() final  int length;
@override@JsonKey() final  bool lowercase;
@override@JsonKey() final  bool uppercase;
@override@JsonKey() final  bool digits;
@override@JsonKey() final  bool symbols;
@override@JsonKey() final  bool excludeSimilar;
@override@JsonKey() final  bool excludeAmbiguous;

/// Create a copy of GeneratorDefaults
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GeneratorDefaultsCopyWith<_GeneratorDefaults> get copyWith => __$GeneratorDefaultsCopyWithImpl<_GeneratorDefaults>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GeneratorDefaults&&(identical(other.length, length) || other.length == length)&&(identical(other.lowercase, lowercase) || other.lowercase == lowercase)&&(identical(other.uppercase, uppercase) || other.uppercase == uppercase)&&(identical(other.digits, digits) || other.digits == digits)&&(identical(other.symbols, symbols) || other.symbols == symbols)&&(identical(other.excludeSimilar, excludeSimilar) || other.excludeSimilar == excludeSimilar)&&(identical(other.excludeAmbiguous, excludeAmbiguous) || other.excludeAmbiguous == excludeAmbiguous));
}


@override
int get hashCode {
    return Object.hash(runtimeType,length,lowercase,uppercase,digits,symbols,excludeSimilar,excludeAmbiguous);
}

@override
String toString() {
    return 'GeneratorDefaults(length: $length, lowercase: $lowercase, uppercase: $uppercase, digits: $digits, symbols: $symbols, excludeSimilar: $excludeSimilar, excludeAmbiguous: $excludeAmbiguous)';
}


}

/// @nodoc
abstract mixin class _$GeneratorDefaultsCopyWith<$Res> implements $GeneratorDefaultsCopyWith<$Res> {
  factory _$GeneratorDefaultsCopyWith(_GeneratorDefaults value, $Res Function(_GeneratorDefaults) _then) = __$GeneratorDefaultsCopyWithImpl;
@override @useResult
$Res call({
 int length, bool lowercase, bool uppercase, bool digits, bool symbols, bool excludeSimilar, bool excludeAmbiguous
});




}
/// @nodoc
class __$GeneratorDefaultsCopyWithImpl<$Res>
    implements _$GeneratorDefaultsCopyWith<$Res> {
  __$GeneratorDefaultsCopyWithImpl(this._self, this._then);

  final _GeneratorDefaults _self;
  final $Res Function(_GeneratorDefaults) _then;

/// Create a copy of GeneratorDefaults
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? length = null,Object? lowercase = null,Object? uppercase = null,Object? digits = null,Object? symbols = null,Object? excludeSimilar = null,Object? excludeAmbiguous = null,}) {
  return _then(_GeneratorDefaults(
length: null == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as int,lowercase: null == lowercase ? _self.lowercase : lowercase // ignore: cast_nullable_to_non_nullable
as bool,uppercase: null == uppercase ? _self.uppercase : uppercase // ignore: cast_nullable_to_non_nullable
as bool,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as bool,symbols: null == symbols ? _self.symbols : symbols // ignore: cast_nullable_to_non_nullable
as bool,excludeSimilar: null == excludeSimilar ? _self.excludeSimilar : excludeSimilar // ignore: cast_nullable_to_non_nullable
as bool,excludeAmbiguous: null == excludeAmbiguous ? _self.excludeAmbiguous : excludeAmbiguous // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
