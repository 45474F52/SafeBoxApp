// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_exchange_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncExchangeResult {

 String get status; int get revision; SyncReport get report;
/// Create a copy of SyncExchangeResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncExchangeResultCopyWith<SyncExchangeResult> get copyWith => _$SyncExchangeResultCopyWithImpl<SyncExchangeResult>(this as SyncExchangeResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SyncExchangeResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncExchangeResult&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.revision, _this.revision) || other.revision == _this.revision)&&(identical(other.report, _this.report) || other.report == _this.report));
}


@override
int get hashCode {
  final _this = this as SyncExchangeResult;
  return Object.hash(runtimeType,_this.status,_this.revision,_this.report);
}

@override
String toString() {
  final _this = this as SyncExchangeResult;
  return 'SyncExchangeResult(status: ${_this.status}, revision: ${_this.revision}, report: ${_this.report})';
}


}

/// @nodoc
abstract mixin class $SyncExchangeResultCopyWith<$Res>  {
  factory $SyncExchangeResultCopyWith(SyncExchangeResult value, $Res Function(SyncExchangeResult) _then) = _$SyncExchangeResultCopyWithImpl;
@useResult
$Res call({
 String status, int revision, SyncReport report
});


$SyncReportCopyWith<$Res> get report;

}
/// @nodoc
class _$SyncExchangeResultCopyWithImpl<$Res>
    implements $SyncExchangeResultCopyWith<$Res> {
  _$SyncExchangeResultCopyWithImpl(this._self, this._then);

  final SyncExchangeResult _self;
  final $Res Function(SyncExchangeResult) _then;

/// Create a copy of SyncExchangeResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? revision = null,Object? report = null,}) {
  return _then(SyncExchangeResult(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,report: null == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as SyncReport,
  ));
}
/// Create a copy of SyncExchangeResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SyncReportCopyWith<$Res> get report {
  
  return $SyncReportCopyWith<$Res>(_self.report, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}


/// Adds pattern-matching-related methods to [SyncExchangeResult].
extension SyncExchangeResultPatterns on SyncExchangeResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncExchangeResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncExchangeResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncExchangeResult value)  $default,){
final _that = this;
switch (_that) {
case _SyncExchangeResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncExchangeResult value)?  $default,){
final _that = this;
switch (_that) {
case _SyncExchangeResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  int revision,  SyncReport report)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncExchangeResult() when $default != null:
return $default(_that.status,_that.revision,_that.report);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  int revision,  SyncReport report)  $default,) {final _that = this;
switch (_that) {
case _SyncExchangeResult():
return $default(_that.status,_that.revision,_that.report);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  int revision,  SyncReport report)?  $default,) {final _that = this;
switch (_that) {
case _SyncExchangeResult() when $default != null:
return $default(_that.status,_that.revision,_that.report);case _:
  return null;

}
}

}

/// @nodoc


class _SyncExchangeResult implements SyncExchangeResult {
  const _SyncExchangeResult({required this.status, required this.revision, this.report = const SyncReport()});
  

@override final  String status;
@override final  int revision;
@override@JsonKey() final  SyncReport report;

/// Create a copy of SyncExchangeResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncExchangeResultCopyWith<_SyncExchangeResult> get copyWith => __$SyncExchangeResultCopyWithImpl<_SyncExchangeResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncExchangeResult&&(identical(other.status, status) || other.status == status)&&(identical(other.revision, revision) || other.revision == revision)&&(identical(other.report, report) || other.report == report));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,revision,report);
}

@override
String toString() {
    return 'SyncExchangeResult(status: $status, revision: $revision, report: $report)';
}


}

/// @nodoc
abstract mixin class _$SyncExchangeResultCopyWith<$Res> implements $SyncExchangeResultCopyWith<$Res> {
  factory _$SyncExchangeResultCopyWith(_SyncExchangeResult value, $Res Function(_SyncExchangeResult) _then) = __$SyncExchangeResultCopyWithImpl;
@override @useResult
$Res call({
 String status, int revision, SyncReport report
});


@override $SyncReportCopyWith<$Res> get report;

}
/// @nodoc
class __$SyncExchangeResultCopyWithImpl<$Res>
    implements _$SyncExchangeResultCopyWith<$Res> {
  __$SyncExchangeResultCopyWithImpl(this._self, this._then);

  final _SyncExchangeResult _self;
  final $Res Function(_SyncExchangeResult) _then;

/// Create a copy of SyncExchangeResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? revision = null,Object? report = null,}) {
  return _then(_SyncExchangeResult(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,report: null == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as SyncReport,
  ));
}

/// Create a copy of SyncExchangeResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SyncReportCopyWith<$Res> get report {
  
  return $SyncReportCopyWith<$Res>(_self.report, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}

// dart format on
