// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_view_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncViewState {

 bool get busy; String? get messageKey; bool get isError; SyncReport? get report;
/// Create a copy of SyncViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncViewStateCopyWith<SyncViewState> get copyWith => _$SyncViewStateCopyWithImpl<SyncViewState>(this as SyncViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SyncViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncViewState&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.messageKey, _this.messageKey) || other.messageKey == _this.messageKey)&&(identical(other.isError, _this.isError) || other.isError == _this.isError)&&(identical(other.report, _this.report) || other.report == _this.report));
}


@override
int get hashCode {
  final _this = this as SyncViewState;
  return Object.hash(runtimeType,_this.busy,_this.messageKey,_this.isError,_this.report);
}

@override
String toString() {
  final _this = this as SyncViewState;
  return 'SyncViewState(busy: ${_this.busy}, messageKey: ${_this.messageKey}, isError: ${_this.isError}, report: ${_this.report})';
}


}

/// @nodoc
abstract mixin class $SyncViewStateCopyWith<$Res>  {
  factory $SyncViewStateCopyWith(SyncViewState value, $Res Function(SyncViewState) _then) = _$SyncViewStateCopyWithImpl;
@useResult
$Res call({
 bool busy, String? messageKey, bool isError, SyncReport? report
});


$SyncReportCopyWith<$Res>? get report;

}
/// @nodoc
class _$SyncViewStateCopyWithImpl<$Res>
    implements $SyncViewStateCopyWith<$Res> {
  _$SyncViewStateCopyWithImpl(this._self, this._then);

  final SyncViewState _self;
  final $Res Function(SyncViewState) _then;

/// Create a copy of SyncViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? busy = null,Object? messageKey = freezed,Object? isError = null,Object? report = freezed,}) {
  return _then(SyncViewState(
busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,messageKey: freezed == messageKey ? _self.messageKey : messageKey // ignore: cast_nullable_to_non_nullable
as String?,isError: null == isError ? _self.isError : isError // ignore: cast_nullable_to_non_nullable
as bool,report: freezed == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as SyncReport?,
  ));
}
/// Create a copy of SyncViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SyncReportCopyWith<$Res>? get report {
    if (_self.report == null) {
    return null;
  }

  return $SyncReportCopyWith<$Res>(_self.report!, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}


/// Adds pattern-matching-related methods to [SyncViewState].
extension SyncViewStatePatterns on SyncViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncViewState value)  $default,){
final _that = this;
switch (_that) {
case _SyncViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncViewState value)?  $default,){
final _that = this;
switch (_that) {
case _SyncViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool busy,  String? messageKey,  bool isError,  SyncReport? report)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncViewState() when $default != null:
return $default(_that.busy,_that.messageKey,_that.isError,_that.report);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool busy,  String? messageKey,  bool isError,  SyncReport? report)  $default,) {final _that = this;
switch (_that) {
case _SyncViewState():
return $default(_that.busy,_that.messageKey,_that.isError,_that.report);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool busy,  String? messageKey,  bool isError,  SyncReport? report)?  $default,) {final _that = this;
switch (_that) {
case _SyncViewState() when $default != null:
return $default(_that.busy,_that.messageKey,_that.isError,_that.report);case _:
  return null;

}
}

}

/// @nodoc


class _SyncViewState implements SyncViewState {
  const _SyncViewState({this.busy = false, this.messageKey, this.isError = false, this.report});
  

@override@JsonKey() final  bool busy;
@override final  String? messageKey;
@override@JsonKey() final  bool isError;
@override final  SyncReport? report;

/// Create a copy of SyncViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncViewStateCopyWith<_SyncViewState> get copyWith => __$SyncViewStateCopyWithImpl<_SyncViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncViewState&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.messageKey, messageKey) || other.messageKey == messageKey)&&(identical(other.isError, isError) || other.isError == isError)&&(identical(other.report, report) || other.report == report));
}


@override
int get hashCode {
    return Object.hash(runtimeType,busy,messageKey,isError,report);
}

@override
String toString() {
    return 'SyncViewState(busy: $busy, messageKey: $messageKey, isError: $isError, report: $report)';
}


}

/// @nodoc
abstract mixin class _$SyncViewStateCopyWith<$Res> implements $SyncViewStateCopyWith<$Res> {
  factory _$SyncViewStateCopyWith(_SyncViewState value, $Res Function(_SyncViewState) _then) = __$SyncViewStateCopyWithImpl;
@override @useResult
$Res call({
 bool busy, String? messageKey, bool isError, SyncReport? report
});


@override $SyncReportCopyWith<$Res>? get report;

}
/// @nodoc
class __$SyncViewStateCopyWithImpl<$Res>
    implements _$SyncViewStateCopyWith<$Res> {
  __$SyncViewStateCopyWithImpl(this._self, this._then);

  final _SyncViewState _self;
  final $Res Function(_SyncViewState) _then;

/// Create a copy of SyncViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? busy = null,Object? messageKey = freezed,Object? isError = null,Object? report = freezed,}) {
  return _then(_SyncViewState(
busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,messageKey: freezed == messageKey ? _self.messageKey : messageKey // ignore: cast_nullable_to_non_nullable
as String?,isError: null == isError ? _self.isError : isError // ignore: cast_nullable_to_non_nullable
as bool,report: freezed == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as SyncReport?,
  ));
}

/// Create a copy of SyncViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SyncReportCopyWith<$Res>? get report {
    if (_self.report == null) {
    return null;
  }

  return $SyncReportCopyWith<$Res>(_self.report!, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}

// dart format on
