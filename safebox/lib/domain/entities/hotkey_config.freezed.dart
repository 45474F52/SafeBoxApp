// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hotkey_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HotKeyConfig {

 Set<HotkeyModifier> get modifiers;/// USB HID usage физической клавиши (PhysicalKeyboardKey.usbHidUsage).
 int get keyCode;/// Человекочитаемая метка клавиши для UI ("L", "F5", "←").
 String get keyLabel;
/// Create a copy of HotKeyConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HotKeyConfigCopyWith<HotKeyConfig> get copyWith => _$HotKeyConfigCopyWithImpl<HotKeyConfig>(this as HotKeyConfig, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HotKeyConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HotKeyConfig&&const DeepCollectionEquality().equals(other.modifiers, _this.modifiers)&&(identical(other.keyCode, _this.keyCode) || other.keyCode == _this.keyCode)&&(identical(other.keyLabel, _this.keyLabel) || other.keyLabel == _this.keyLabel));
}


@override
int get hashCode {
  final _this = this as HotKeyConfig;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.modifiers),_this.keyCode,_this.keyLabel);
}

@override
String toString() {
  final _this = this as HotKeyConfig;
  return 'HotKeyConfig(modifiers: ${_this.modifiers}, keyCode: ${_this.keyCode}, keyLabel: ${_this.keyLabel})';
}


}

/// @nodoc
abstract mixin class $HotKeyConfigCopyWith<$Res>  {
  factory $HotKeyConfigCopyWith(HotKeyConfig value, $Res Function(HotKeyConfig) _then) = _$HotKeyConfigCopyWithImpl;
@useResult
$Res call({
 Set<HotkeyModifier> modifiers, int keyCode, String keyLabel
});




}
/// @nodoc
class _$HotKeyConfigCopyWithImpl<$Res>
    implements $HotKeyConfigCopyWith<$Res> {
  _$HotKeyConfigCopyWithImpl(this._self, this._then);

  final HotKeyConfig _self;
  final $Res Function(HotKeyConfig) _then;

/// Create a copy of HotKeyConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? modifiers = null,Object? keyCode = null,Object? keyLabel = null,}) {
  return _then(HotKeyConfig(
modifiers: null == modifiers ? _self.modifiers : modifiers // ignore: cast_nullable_to_non_nullable
as Set<HotkeyModifier>,keyCode: null == keyCode ? _self.keyCode : keyCode // ignore: cast_nullable_to_non_nullable
as int,keyLabel: null == keyLabel ? _self.keyLabel : keyLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HotKeyConfig].
extension HotKeyConfigPatterns on HotKeyConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HotKeyConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HotKeyConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HotKeyConfig value)  $default,){
final _that = this;
switch (_that) {
case _HotKeyConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HotKeyConfig value)?  $default,){
final _that = this;
switch (_that) {
case _HotKeyConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Set<HotkeyModifier> modifiers,  int keyCode,  String keyLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HotKeyConfig() when $default != null:
return $default(_that.modifiers,_that.keyCode,_that.keyLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Set<HotkeyModifier> modifiers,  int keyCode,  String keyLabel)  $default,) {final _that = this;
switch (_that) {
case _HotKeyConfig():
return $default(_that.modifiers,_that.keyCode,_that.keyLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Set<HotkeyModifier> modifiers,  int keyCode,  String keyLabel)?  $default,) {final _that = this;
switch (_that) {
case _HotKeyConfig() when $default != null:
return $default(_that.modifiers,_that.keyCode,_that.keyLabel);case _:
  return null;

}
}

}

/// @nodoc


class _HotKeyConfig implements HotKeyConfig {
  const _HotKeyConfig({required  Set<HotkeyModifier> modifiers, required this.keyCode, required this.keyLabel}): _modifiers = modifiers;
  

 final  Set<HotkeyModifier> _modifiers;
@override Set<HotkeyModifier> get modifiers {
  if (_modifiers is EqualUnmodifiableSetView) return _modifiers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_modifiers);
}

/// USB HID usage физической клавиши (PhysicalKeyboardKey.usbHidUsage).
@override final  int keyCode;
/// Человекочитаемая метка клавиши для UI ("L", "F5", "←").
@override final  String keyLabel;

/// Create a copy of HotKeyConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HotKeyConfigCopyWith<_HotKeyConfig> get copyWith => __$HotKeyConfigCopyWithImpl<_HotKeyConfig>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HotKeyConfig&&const DeepCollectionEquality().equals(other.modifiers, _modifiers)&&(identical(other.keyCode, keyCode) || other.keyCode == keyCode)&&(identical(other.keyLabel, keyLabel) || other.keyLabel == keyLabel));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_modifiers),keyCode,keyLabel);
}

@override
String toString() {
    return 'HotKeyConfig(modifiers: $modifiers, keyCode: $keyCode, keyLabel: $keyLabel)';
}


}

/// @nodoc
abstract mixin class _$HotKeyConfigCopyWith<$Res> implements $HotKeyConfigCopyWith<$Res> {
  factory _$HotKeyConfigCopyWith(_HotKeyConfig value, $Res Function(_HotKeyConfig) _then) = __$HotKeyConfigCopyWithImpl;
@override @useResult
$Res call({
 Set<HotkeyModifier> modifiers, int keyCode, String keyLabel
});




}
/// @nodoc
class __$HotKeyConfigCopyWithImpl<$Res>
    implements _$HotKeyConfigCopyWith<$Res> {
  __$HotKeyConfigCopyWithImpl(this._self, this._then);

  final _HotKeyConfig _self;
  final $Res Function(_HotKeyConfig) _then;

/// Create a copy of HotKeyConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? modifiers = null,Object? keyCode = null,Object? keyLabel = null,}) {
  return _then(_HotKeyConfig(
modifiers: null == modifiers ? _self._modifiers : modifiers // ignore: cast_nullable_to_non_nullable
as Set<HotkeyModifier>,keyCode: null == keyCode ? _self.keyCode : keyCode // ignore: cast_nullable_to_non_nullable
as int,keyLabel: null == keyLabel ? _self.keyLabel : keyLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
