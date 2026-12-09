// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'passphrase_defaults.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PassphraseDefaults {

 int get wordCount; String get separator; bool get capitalize; bool get addNumber;
/// Create a copy of PassphraseDefaults
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PassphraseDefaultsCopyWith<PassphraseDefaults> get copyWith => _$PassphraseDefaultsCopyWithImpl<PassphraseDefaults>(this as PassphraseDefaults, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PassphraseDefaults;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PassphraseDefaults&&(identical(other.wordCount, _this.wordCount) || other.wordCount == _this.wordCount)&&(identical(other.separator, _this.separator) || other.separator == _this.separator)&&(identical(other.capitalize, _this.capitalize) || other.capitalize == _this.capitalize)&&(identical(other.addNumber, _this.addNumber) || other.addNumber == _this.addNumber));
}


@override
int get hashCode {
  final _this = this as PassphraseDefaults;
  return Object.hash(runtimeType,_this.wordCount,_this.separator,_this.capitalize,_this.addNumber);
}

@override
String toString() {
  final _this = this as PassphraseDefaults;
  return 'PassphraseDefaults(wordCount: ${_this.wordCount}, separator: ${_this.separator}, capitalize: ${_this.capitalize}, addNumber: ${_this.addNumber})';
}


}

/// @nodoc
abstract mixin class $PassphraseDefaultsCopyWith<$Res>  {
  factory $PassphraseDefaultsCopyWith(PassphraseDefaults value, $Res Function(PassphraseDefaults) _then) = _$PassphraseDefaultsCopyWithImpl;
@useResult
$Res call({
 int wordCount, String separator, bool capitalize, bool addNumber
});




}
/// @nodoc
class _$PassphraseDefaultsCopyWithImpl<$Res>
    implements $PassphraseDefaultsCopyWith<$Res> {
  _$PassphraseDefaultsCopyWithImpl(this._self, this._then);

  final PassphraseDefaults _self;
  final $Res Function(PassphraseDefaults) _then;

/// Create a copy of PassphraseDefaults
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? wordCount = null,Object? separator = null,Object? capitalize = null,Object? addNumber = null,}) {
  return _then(PassphraseDefaults(
wordCount: null == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as int,separator: null == separator ? _self.separator : separator // ignore: cast_nullable_to_non_nullable
as String,capitalize: null == capitalize ? _self.capitalize : capitalize // ignore: cast_nullable_to_non_nullable
as bool,addNumber: null == addNumber ? _self.addNumber : addNumber // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PassphraseDefaults].
extension PassphraseDefaultsPatterns on PassphraseDefaults {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PassphraseDefaults value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PassphraseDefaults() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PassphraseDefaults value)  $default,){
final _that = this;
switch (_that) {
case _PassphraseDefaults():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PassphraseDefaults value)?  $default,){
final _that = this;
switch (_that) {
case _PassphraseDefaults() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int wordCount,  String separator,  bool capitalize,  bool addNumber)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PassphraseDefaults() when $default != null:
return $default(_that.wordCount,_that.separator,_that.capitalize,_that.addNumber);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int wordCount,  String separator,  bool capitalize,  bool addNumber)  $default,) {final _that = this;
switch (_that) {
case _PassphraseDefaults():
return $default(_that.wordCount,_that.separator,_that.capitalize,_that.addNumber);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int wordCount,  String separator,  bool capitalize,  bool addNumber)?  $default,) {final _that = this;
switch (_that) {
case _PassphraseDefaults() when $default != null:
return $default(_that.wordCount,_that.separator,_that.capitalize,_that.addNumber);case _:
  return null;

}
}

}

/// @nodoc


class _PassphraseDefaults implements PassphraseDefaults {
  const _PassphraseDefaults({this.wordCount = 6, this.separator = '-', this.capitalize = true, this.addNumber = true});
  

@override@JsonKey() final  int wordCount;
@override@JsonKey() final  String separator;
@override@JsonKey() final  bool capitalize;
@override@JsonKey() final  bool addNumber;

/// Create a copy of PassphraseDefaults
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PassphraseDefaultsCopyWith<_PassphraseDefaults> get copyWith => __$PassphraseDefaultsCopyWithImpl<_PassphraseDefaults>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PassphraseDefaults&&(identical(other.wordCount, wordCount) || other.wordCount == wordCount)&&(identical(other.separator, separator) || other.separator == separator)&&(identical(other.capitalize, capitalize) || other.capitalize == capitalize)&&(identical(other.addNumber, addNumber) || other.addNumber == addNumber));
}


@override
int get hashCode {
    return Object.hash(runtimeType,wordCount,separator,capitalize,addNumber);
}

@override
String toString() {
    return 'PassphraseDefaults(wordCount: $wordCount, separator: $separator, capitalize: $capitalize, addNumber: $addNumber)';
}


}

/// @nodoc
abstract mixin class _$PassphraseDefaultsCopyWith<$Res> implements $PassphraseDefaultsCopyWith<$Res> {
  factory _$PassphraseDefaultsCopyWith(_PassphraseDefaults value, $Res Function(_PassphraseDefaults) _then) = __$PassphraseDefaultsCopyWithImpl;
@override @useResult
$Res call({
 int wordCount, String separator, bool capitalize, bool addNumber
});




}
/// @nodoc
class __$PassphraseDefaultsCopyWithImpl<$Res>
    implements _$PassphraseDefaultsCopyWith<$Res> {
  __$PassphraseDefaultsCopyWithImpl(this._self, this._then);

  final _PassphraseDefaults _self;
  final $Res Function(_PassphraseDefaults) _then;

/// Create a copy of PassphraseDefaults
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? wordCount = null,Object? separator = null,Object? capitalize = null,Object? addNumber = null,}) {
  return _then(_PassphraseDefaults(
wordCount: null == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as int,separator: null == separator ? _self.separator : separator // ignore: cast_nullable_to_non_nullable
as String,capitalize: null == capitalize ? _self.capitalize : capitalize // ignore: cast_nullable_to_non_nullable
as bool,addNumber: null == addNumber ? _self.addNumber : addNumber // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
