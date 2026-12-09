// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'generator_view_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GeneratorViewState {

 GeneratorMode get mode; GeneratorDefaults get settings; PassphraseDefaults get passphrase; String get preview; bool get hasError; String? get errorMessageKey;
/// Create a copy of GeneratorViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GeneratorViewStateCopyWith<GeneratorViewState> get copyWith => _$GeneratorViewStateCopyWithImpl<GeneratorViewState>(this as GeneratorViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GeneratorViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GeneratorViewState&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.settings, _this.settings) || other.settings == _this.settings)&&(identical(other.passphrase, _this.passphrase) || other.passphrase == _this.passphrase)&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&(identical(other.hasError, _this.hasError) || other.hasError == _this.hasError)&&(identical(other.errorMessageKey, _this.errorMessageKey) || other.errorMessageKey == _this.errorMessageKey));
}


@override
int get hashCode {
  final _this = this as GeneratorViewState;
  return Object.hash(runtimeType,_this.mode,_this.settings,_this.passphrase,_this.preview,_this.hasError,_this.errorMessageKey);
}



}

/// @nodoc
abstract mixin class $GeneratorViewStateCopyWith<$Res>  {
  factory $GeneratorViewStateCopyWith(GeneratorViewState value, $Res Function(GeneratorViewState) _then) = _$GeneratorViewStateCopyWithImpl;
@useResult
$Res call({
 GeneratorMode mode, GeneratorDefaults settings, PassphraseDefaults passphrase, String preview, bool hasError, String? errorMessageKey
});


$GeneratorDefaultsCopyWith<$Res> get settings;$PassphraseDefaultsCopyWith<$Res> get passphrase;

}
/// @nodoc
class _$GeneratorViewStateCopyWithImpl<$Res>
    implements $GeneratorViewStateCopyWith<$Res> {
  _$GeneratorViewStateCopyWithImpl(this._self, this._then);

  final GeneratorViewState _self;
  final $Res Function(GeneratorViewState) _then;

/// Create a copy of GeneratorViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? settings = null,Object? passphrase = null,Object? preview = null,Object? hasError = null,Object? errorMessageKey = freezed,}) {
  return _then(GeneratorViewState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GeneratorMode,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as GeneratorDefaults,passphrase: null == passphrase ? _self.passphrase : passphrase // ignore: cast_nullable_to_non_nullable
as PassphraseDefaults,preview: null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as String,hasError: null == hasError ? _self.hasError : hasError // ignore: cast_nullable_to_non_nullable
as bool,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of GeneratorViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeneratorDefaultsCopyWith<$Res> get settings {
  
  return $GeneratorDefaultsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of GeneratorViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PassphraseDefaultsCopyWith<$Res> get passphrase {
  
  return $PassphraseDefaultsCopyWith<$Res>(_self.passphrase, (value) {
    return _then(_self.copyWith(passphrase: value));
  });
}
}


/// Adds pattern-matching-related methods to [GeneratorViewState].
extension GeneratorViewStatePatterns on GeneratorViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GeneratorViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GeneratorViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GeneratorViewState value)  $default,){
final _that = this;
switch (_that) {
case _GeneratorViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GeneratorViewState value)?  $default,){
final _that = this;
switch (_that) {
case _GeneratorViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GeneratorMode mode,  GeneratorDefaults settings,  PassphraseDefaults passphrase,  String preview,  bool hasError,  String? errorMessageKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GeneratorViewState() when $default != null:
return $default(_that.mode,_that.settings,_that.passphrase,_that.preview,_that.hasError,_that.errorMessageKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GeneratorMode mode,  GeneratorDefaults settings,  PassphraseDefaults passphrase,  String preview,  bool hasError,  String? errorMessageKey)  $default,) {final _that = this;
switch (_that) {
case _GeneratorViewState():
return $default(_that.mode,_that.settings,_that.passphrase,_that.preview,_that.hasError,_that.errorMessageKey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GeneratorMode mode,  GeneratorDefaults settings,  PassphraseDefaults passphrase,  String preview,  bool hasError,  String? errorMessageKey)?  $default,) {final _that = this;
switch (_that) {
case _GeneratorViewState() when $default != null:
return $default(_that.mode,_that.settings,_that.passphrase,_that.preview,_that.hasError,_that.errorMessageKey);case _:
  return null;

}
}

}

/// @nodoc


class _GeneratorViewState extends GeneratorViewState {
  const _GeneratorViewState({this.mode = GeneratorMode.password, this.settings = const GeneratorDefaults(), this.passphrase = const PassphraseDefaults(), this.preview = '', this.hasError = false, this.errorMessageKey}): super._();
  

@override@JsonKey() final  GeneratorMode mode;
@override@JsonKey() final  GeneratorDefaults settings;
@override@JsonKey() final  PassphraseDefaults passphrase;
@override@JsonKey() final  String preview;
@override@JsonKey() final  bool hasError;
@override final  String? errorMessageKey;

/// Create a copy of GeneratorViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GeneratorViewStateCopyWith<_GeneratorViewState> get copyWith => __$GeneratorViewStateCopyWithImpl<_GeneratorViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GeneratorViewState&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.settings, settings) || other.settings == settings)&&(identical(other.passphrase, passphrase) || other.passphrase == passphrase)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.hasError, hasError) || other.hasError == hasError)&&(identical(other.errorMessageKey, errorMessageKey) || other.errorMessageKey == errorMessageKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,settings,passphrase,preview,hasError,errorMessageKey);
}



}

/// @nodoc
abstract mixin class _$GeneratorViewStateCopyWith<$Res> implements $GeneratorViewStateCopyWith<$Res> {
  factory _$GeneratorViewStateCopyWith(_GeneratorViewState value, $Res Function(_GeneratorViewState) _then) = __$GeneratorViewStateCopyWithImpl;
@override @useResult
$Res call({
 GeneratorMode mode, GeneratorDefaults settings, PassphraseDefaults passphrase, String preview, bool hasError, String? errorMessageKey
});


@override $GeneratorDefaultsCopyWith<$Res> get settings;@override $PassphraseDefaultsCopyWith<$Res> get passphrase;

}
/// @nodoc
class __$GeneratorViewStateCopyWithImpl<$Res>
    implements _$GeneratorViewStateCopyWith<$Res> {
  __$GeneratorViewStateCopyWithImpl(this._self, this._then);

  final _GeneratorViewState _self;
  final $Res Function(_GeneratorViewState) _then;

/// Create a copy of GeneratorViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? settings = null,Object? passphrase = null,Object? preview = null,Object? hasError = null,Object? errorMessageKey = freezed,}) {
  return _then(_GeneratorViewState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GeneratorMode,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as GeneratorDefaults,passphrase: null == passphrase ? _self.passphrase : passphrase // ignore: cast_nullable_to_non_nullable
as PassphraseDefaults,preview: null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as String,hasError: null == hasError ? _self.hasError : hasError // ignore: cast_nullable_to_non_nullable
as bool,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of GeneratorViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeneratorDefaultsCopyWith<$Res> get settings {
  
  return $GeneratorDefaultsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of GeneratorViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PassphraseDefaultsCopyWith<$Res> get passphrase {
  
  return $PassphraseDefaultsCopyWith<$Res>(_self.passphrase, (value) {
    return _then(_self.copyWith(passphrase: value));
  });
}
}

// dart format on
