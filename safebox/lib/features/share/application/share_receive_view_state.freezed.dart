// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'share_receive_view_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShareReceiveViewState {

 bool get isBusy; bool get isSaved; String? get qrData; ReceivedShare? get received; String? get errorMessageKey;
/// Create a copy of ShareReceiveViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShareReceiveViewStateCopyWith<ShareReceiveViewState> get copyWith => _$ShareReceiveViewStateCopyWithImpl<ShareReceiveViewState>(this as ShareReceiveViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShareReceiveViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShareReceiveViewState&&(identical(other.isBusy, _this.isBusy) || other.isBusy == _this.isBusy)&&(identical(other.isSaved, _this.isSaved) || other.isSaved == _this.isSaved)&&(identical(other.qrData, _this.qrData) || other.qrData == _this.qrData)&&(identical(other.received, _this.received) || other.received == _this.received)&&(identical(other.errorMessageKey, _this.errorMessageKey) || other.errorMessageKey == _this.errorMessageKey));
}


@override
int get hashCode {
  final _this = this as ShareReceiveViewState;
  return Object.hash(runtimeType,_this.isBusy,_this.isSaved,_this.qrData,_this.received,_this.errorMessageKey);
}



}

/// @nodoc
abstract mixin class $ShareReceiveViewStateCopyWith<$Res>  {
  factory $ShareReceiveViewStateCopyWith(ShareReceiveViewState value, $Res Function(ShareReceiveViewState) _then) = _$ShareReceiveViewStateCopyWithImpl;
@useResult
$Res call({
 bool isBusy, bool isSaved, String? qrData, ReceivedShare? received, String? errorMessageKey
});




}
/// @nodoc
class _$ShareReceiveViewStateCopyWithImpl<$Res>
    implements $ShareReceiveViewStateCopyWith<$Res> {
  _$ShareReceiveViewStateCopyWithImpl(this._self, this._then);

  final ShareReceiveViewState _self;
  final $Res Function(ShareReceiveViewState) _then;

/// Create a copy of ShareReceiveViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isBusy = null,Object? isSaved = null,Object? qrData = freezed,Object? received = freezed,Object? errorMessageKey = freezed,}) {
  return _then(ShareReceiveViewState(
isBusy: null == isBusy ? _self.isBusy : isBusy // ignore: cast_nullable_to_non_nullable
as bool,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,qrData: freezed == qrData ? _self.qrData : qrData // ignore: cast_nullable_to_non_nullable
as String?,received: freezed == received ? _self.received : received // ignore: cast_nullable_to_non_nullable
as ReceivedShare?,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ShareReceiveViewState].
extension ShareReceiveViewStatePatterns on ShareReceiveViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShareReceiveViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShareReceiveViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShareReceiveViewState value)  $default,){
final _that = this;
switch (_that) {
case _ShareReceiveViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShareReceiveViewState value)?  $default,){
final _that = this;
switch (_that) {
case _ShareReceiveViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isBusy,  bool isSaved,  String? qrData,  ReceivedShare? received,  String? errorMessageKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShareReceiveViewState() when $default != null:
return $default(_that.isBusy,_that.isSaved,_that.qrData,_that.received,_that.errorMessageKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isBusy,  bool isSaved,  String? qrData,  ReceivedShare? received,  String? errorMessageKey)  $default,) {final _that = this;
switch (_that) {
case _ShareReceiveViewState():
return $default(_that.isBusy,_that.isSaved,_that.qrData,_that.received,_that.errorMessageKey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isBusy,  bool isSaved,  String? qrData,  ReceivedShare? received,  String? errorMessageKey)?  $default,) {final _that = this;
switch (_that) {
case _ShareReceiveViewState() when $default != null:
return $default(_that.isBusy,_that.isSaved,_that.qrData,_that.received,_that.errorMessageKey);case _:
  return null;

}
}

}

/// @nodoc


class _ShareReceiveViewState extends ShareReceiveViewState {
  const _ShareReceiveViewState({this.isBusy = false, this.isSaved = false, this.qrData, this.received, this.errorMessageKey}): super._();
  

@override@JsonKey() final  bool isBusy;
@override@JsonKey() final  bool isSaved;
@override final  String? qrData;
@override final  ReceivedShare? received;
@override final  String? errorMessageKey;

/// Create a copy of ShareReceiveViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShareReceiveViewStateCopyWith<_ShareReceiveViewState> get copyWith => __$ShareReceiveViewStateCopyWithImpl<_ShareReceiveViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShareReceiveViewState&&(identical(other.isBusy, isBusy) || other.isBusy == isBusy)&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved)&&(identical(other.qrData, qrData) || other.qrData == qrData)&&(identical(other.received, received) || other.received == received)&&(identical(other.errorMessageKey, errorMessageKey) || other.errorMessageKey == errorMessageKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isBusy,isSaved,qrData,received,errorMessageKey);
}



}

/// @nodoc
abstract mixin class _$ShareReceiveViewStateCopyWith<$Res> implements $ShareReceiveViewStateCopyWith<$Res> {
  factory _$ShareReceiveViewStateCopyWith(_ShareReceiveViewState value, $Res Function(_ShareReceiveViewState) _then) = __$ShareReceiveViewStateCopyWithImpl;
@override @useResult
$Res call({
 bool isBusy, bool isSaved, String? qrData, ReceivedShare? received, String? errorMessageKey
});




}
/// @nodoc
class __$ShareReceiveViewStateCopyWithImpl<$Res>
    implements _$ShareReceiveViewStateCopyWith<$Res> {
  __$ShareReceiveViewStateCopyWithImpl(this._self, this._then);

  final _ShareReceiveViewState _self;
  final $Res Function(_ShareReceiveViewState) _then;

/// Create a copy of ShareReceiveViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isBusy = null,Object? isSaved = null,Object? qrData = freezed,Object? received = freezed,Object? errorMessageKey = freezed,}) {
  return _then(_ShareReceiveViewState(
isBusy: null == isBusy ? _self.isBusy : isBusy // ignore: cast_nullable_to_non_nullable
as bool,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,qrData: freezed == qrData ? _self.qrData : qrData // ignore: cast_nullable_to_non_nullable
as String?,received: freezed == received ? _self.received : received // ignore: cast_nullable_to_non_nullable
as ReceivedShare?,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
