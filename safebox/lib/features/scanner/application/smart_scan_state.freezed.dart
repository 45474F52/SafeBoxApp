// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'smart_scan_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SmartScanState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SmartScanState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SmartScanState()';
}


}

/// @nodoc
class $SmartScanStateCopyWith<$Res>  {
$SmartScanStateCopyWith(SmartScanState _, $Res Function(SmartScanState) __);
}


/// Adds pattern-matching-related methods to [SmartScanState].
extension SmartScanStatePatterns on SmartScanState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SmartScanScanning value)?  scanning,TResult Function( SmartScanDetected value)?  detected,TResult Function( SmartScanUnrecognized value)?  unrecognized,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SmartScanScanning() when scanning != null:
return scanning(_that);case SmartScanDetected() when detected != null:
return detected(_that);case SmartScanUnrecognized() when unrecognized != null:
return unrecognized(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SmartScanScanning value)  scanning,required TResult Function( SmartScanDetected value)  detected,required TResult Function( SmartScanUnrecognized value)  unrecognized,}){
final _that = this;
switch (_that) {
case SmartScanScanning():
return scanning(_that);case SmartScanDetected():
return detected(_that);case SmartScanUnrecognized():
return unrecognized(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SmartScanScanning value)?  scanning,TResult? Function( SmartScanDetected value)?  detected,TResult? Function( SmartScanUnrecognized value)?  unrecognized,}){
final _that = this;
switch (_that) {
case SmartScanScanning() when scanning != null:
return scanning(_that);case SmartScanDetected() when detected != null:
return detected(_that);case SmartScanUnrecognized() when unrecognized != null:
return unrecognized(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  scanning,TResult Function( QrPayload payload)?  detected,TResult Function()?  unrecognized,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SmartScanScanning() when scanning != null:
return scanning();case SmartScanDetected() when detected != null:
return detected(_that.payload);case SmartScanUnrecognized() when unrecognized != null:
return unrecognized();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  scanning,required TResult Function( QrPayload payload)  detected,required TResult Function()  unrecognized,}) {final _that = this;
switch (_that) {
case SmartScanScanning():
return scanning();case SmartScanDetected():
return detected(_that.payload);case SmartScanUnrecognized():
return unrecognized();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  scanning,TResult? Function( QrPayload payload)?  detected,TResult? Function()?  unrecognized,}) {final _that = this;
switch (_that) {
case SmartScanScanning() when scanning != null:
return scanning();case SmartScanDetected() when detected != null:
return detected(_that.payload);case SmartScanUnrecognized() when unrecognized != null:
return unrecognized();case _:
  return null;

}
}

}

/// @nodoc


class SmartScanScanning implements SmartScanState {
  const SmartScanScanning();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SmartScanScanning);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SmartScanState.scanning()';
}


}




/// @nodoc


class SmartScanDetected implements SmartScanState {
  const SmartScanDetected(this.payload);
  

 final  QrPayload payload;

/// Create a copy of SmartScanState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SmartScanDetectedCopyWith<SmartScanDetected> get copyWith => _$SmartScanDetectedCopyWithImpl<SmartScanDetected>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SmartScanDetected&&(identical(other.payload, payload) || other.payload == payload));
}


@override
int get hashCode {
    return Object.hash(runtimeType,payload);
}

@override
String toString() {
    return 'SmartScanState.detected(payload: $payload)';
}


}

/// @nodoc
abstract mixin class $SmartScanDetectedCopyWith<$Res> implements $SmartScanStateCopyWith<$Res> {
  factory $SmartScanDetectedCopyWith(SmartScanDetected value, $Res Function(SmartScanDetected) _then) = _$SmartScanDetectedCopyWithImpl;
@useResult
$Res call({
 QrPayload payload
});




}
/// @nodoc
class _$SmartScanDetectedCopyWithImpl<$Res>
    implements $SmartScanDetectedCopyWith<$Res> {
  _$SmartScanDetectedCopyWithImpl(this._self, this._then);

  final SmartScanDetected _self;
  final $Res Function(SmartScanDetected) _then;

/// Create a copy of SmartScanState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? payload = null,}) {
  return _then(SmartScanDetected(
null == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as QrPayload,
  ));
}


}

/// @nodoc


class SmartScanUnrecognized implements SmartScanState {
  const SmartScanUnrecognized();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SmartScanUnrecognized);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SmartScanState.unrecognized()';
}


}




// dart format on
