// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'import_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ImportState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ImportState()';
}


}

/// @nodoc
class $ImportStateCopyWith<$Res>  {
$ImportStateCopyWith(ImportState _, $Res Function(ImportState) __);
}


/// Adds pattern-matching-related methods to [ImportState].
extension ImportStatePatterns on ImportState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ImportIdle value)?  idle,TResult Function( ImportSuccess value)?  success,TResult Function( ImportFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ImportIdle() when idle != null:
return idle(_that);case ImportSuccess() when success != null:
return success(_that);case ImportFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ImportIdle value)  idle,required TResult Function( ImportSuccess value)  success,required TResult Function( ImportFailure value)  failure,}){
final _that = this;
switch (_that) {
case ImportIdle():
return idle(_that);case ImportSuccess():
return success(_that);case ImportFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ImportIdle value)?  idle,TResult? Function( ImportSuccess value)?  success,TResult? Function( ImportFailure value)?  failure,}){
final _that = this;
switch (_that) {
case ImportIdle() when idle != null:
return idle(_that);case ImportSuccess() when success != null:
return success(_that);case ImportFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function( ImportResult result)?  success,TResult Function( String messageKey)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ImportIdle() when idle != null:
return idle();case ImportSuccess() when success != null:
return success(_that.result);case ImportFailure() when failure != null:
return failure(_that.messageKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function( ImportResult result)  success,required TResult Function( String messageKey)  failure,}) {final _that = this;
switch (_that) {
case ImportIdle():
return idle();case ImportSuccess():
return success(_that.result);case ImportFailure():
return failure(_that.messageKey);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function( ImportResult result)?  success,TResult? Function( String messageKey)?  failure,}) {final _that = this;
switch (_that) {
case ImportIdle() when idle != null:
return idle();case ImportSuccess() when success != null:
return success(_that.result);case ImportFailure() when failure != null:
return failure(_that.messageKey);case _:
  return null;

}
}

}

/// @nodoc


class ImportIdle implements ImportState {
  const ImportIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ImportState.idle()';
}


}




/// @nodoc


class ImportSuccess implements ImportState {
  const ImportSuccess(this.result);
  

 final  ImportResult result;

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportSuccessCopyWith<ImportSuccess> get copyWith => _$ImportSuccessCopyWithImpl<ImportSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportSuccess&&(identical(other.result, result) || other.result == result));
}


@override
int get hashCode {
    return Object.hash(runtimeType,result);
}

@override
String toString() {
    return 'ImportState.success(result: $result)';
}


}

/// @nodoc
abstract mixin class $ImportSuccessCopyWith<$Res> implements $ImportStateCopyWith<$Res> {
  factory $ImportSuccessCopyWith(ImportSuccess value, $Res Function(ImportSuccess) _then) = _$ImportSuccessCopyWithImpl;
@useResult
$Res call({
 ImportResult result
});




}
/// @nodoc
class _$ImportSuccessCopyWithImpl<$Res>
    implements $ImportSuccessCopyWith<$Res> {
  _$ImportSuccessCopyWithImpl(this._self, this._then);

  final ImportSuccess _self;
  final $Res Function(ImportSuccess) _then;

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? result = null,}) {
  return _then(ImportSuccess(
null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as ImportResult,
  ));
}


}

/// @nodoc


class ImportFailure implements ImportState {
  const ImportFailure({required this.messageKey});
  

 final  String messageKey;

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportFailureCopyWith<ImportFailure> get copyWith => _$ImportFailureCopyWithImpl<ImportFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportFailure&&(identical(other.messageKey, messageKey) || other.messageKey == messageKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,messageKey);
}

@override
String toString() {
    return 'ImportState.failure(messageKey: $messageKey)';
}


}

/// @nodoc
abstract mixin class $ImportFailureCopyWith<$Res> implements $ImportStateCopyWith<$Res> {
  factory $ImportFailureCopyWith(ImportFailure value, $Res Function(ImportFailure) _then) = _$ImportFailureCopyWithImpl;
@useResult
$Res call({
 String messageKey
});




}
/// @nodoc
class _$ImportFailureCopyWithImpl<$Res>
    implements $ImportFailureCopyWith<$Res> {
  _$ImportFailureCopyWithImpl(this._self, this._then);

  final ImportFailure _self;
  final $Res Function(ImportFailure) _then;

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? messageKey = null,}) {
  return _then(ImportFailure(
messageKey: null == messageKey ? _self.messageKey : messageKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
