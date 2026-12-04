// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_report.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncReport {

 int get applied; int get skipped; int get purged; int get pushed; int get pulled; List<SyncConflict> get conflicts;
/// Create a copy of SyncReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncReportCopyWith<SyncReport> get copyWith => _$SyncReportCopyWithImpl<SyncReport>(this as SyncReport, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SyncReport;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncReport&&(identical(other.applied, _this.applied) || other.applied == _this.applied)&&(identical(other.skipped, _this.skipped) || other.skipped == _this.skipped)&&(identical(other.purged, _this.purged) || other.purged == _this.purged)&&(identical(other.pushed, _this.pushed) || other.pushed == _this.pushed)&&(identical(other.pulled, _this.pulled) || other.pulled == _this.pulled)&&const DeepCollectionEquality().equals(other.conflicts, _this.conflicts));
}


@override
int get hashCode {
  final _this = this as SyncReport;
  return Object.hash(runtimeType,_this.applied,_this.skipped,_this.purged,_this.pushed,_this.pulled,const DeepCollectionEquality().hash(_this.conflicts));
}

@override
String toString() {
  final _this = this as SyncReport;
  return 'SyncReport(applied: ${_this.applied}, skipped: ${_this.skipped}, purged: ${_this.purged}, pushed: ${_this.pushed}, pulled: ${_this.pulled}, conflicts: ${_this.conflicts})';
}


}

/// @nodoc
abstract mixin class $SyncReportCopyWith<$Res>  {
  factory $SyncReportCopyWith(SyncReport value, $Res Function(SyncReport) _then) = _$SyncReportCopyWithImpl;
@useResult
$Res call({
 int applied, int skipped, int purged, int pushed, int pulled, List<SyncConflict> conflicts
});




}
/// @nodoc
class _$SyncReportCopyWithImpl<$Res>
    implements $SyncReportCopyWith<$Res> {
  _$SyncReportCopyWithImpl(this._self, this._then);

  final SyncReport _self;
  final $Res Function(SyncReport) _then;

/// Create a copy of SyncReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? applied = null,Object? skipped = null,Object? purged = null,Object? pushed = null,Object? pulled = null,Object? conflicts = null,}) {
  return _then(SyncReport(
applied: null == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as int,purged: null == purged ? _self.purged : purged // ignore: cast_nullable_to_non_nullable
as int,pushed: null == pushed ? _self.pushed : pushed // ignore: cast_nullable_to_non_nullable
as int,pulled: null == pulled ? _self.pulled : pulled // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as List<SyncConflict>,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncReport].
extension SyncReportPatterns on SyncReport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncReport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncReport value)  $default,){
final _that = this;
switch (_that) {
case _SyncReport():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncReport value)?  $default,){
final _that = this;
switch (_that) {
case _SyncReport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int applied,  int skipped,  int purged,  int pushed,  int pulled,  List<SyncConflict> conflicts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncReport() when $default != null:
return $default(_that.applied,_that.skipped,_that.purged,_that.pushed,_that.pulled,_that.conflicts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int applied,  int skipped,  int purged,  int pushed,  int pulled,  List<SyncConflict> conflicts)  $default,) {final _that = this;
switch (_that) {
case _SyncReport():
return $default(_that.applied,_that.skipped,_that.purged,_that.pushed,_that.pulled,_that.conflicts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int applied,  int skipped,  int purged,  int pushed,  int pulled,  List<SyncConflict> conflicts)?  $default,) {final _that = this;
switch (_that) {
case _SyncReport() when $default != null:
return $default(_that.applied,_that.skipped,_that.purged,_that.pushed,_that.pulled,_that.conflicts);case _:
  return null;

}
}

}

/// @nodoc


class _SyncReport extends SyncReport {
  const _SyncReport({this.applied = 0, this.skipped = 0, this.purged = 0, this.pushed = 0, this.pulled = 0,  List<SyncConflict> conflicts = const <SyncConflict>[]}): _conflicts = conflicts,super._();
  

@override@JsonKey() final  int applied;
@override@JsonKey() final  int skipped;
@override@JsonKey() final  int purged;
@override@JsonKey() final  int pushed;
@override@JsonKey() final  int pulled;
 final  List<SyncConflict> _conflicts;
@override@JsonKey() List<SyncConflict> get conflicts {
  if (_conflicts is EqualUnmodifiableListView) return _conflicts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conflicts);
}


/// Create a copy of SyncReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncReportCopyWith<_SyncReport> get copyWith => __$SyncReportCopyWithImpl<_SyncReport>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncReport&&(identical(other.applied, applied) || other.applied == applied)&&(identical(other.skipped, skipped) || other.skipped == skipped)&&(identical(other.purged, purged) || other.purged == purged)&&(identical(other.pushed, pushed) || other.pushed == pushed)&&(identical(other.pulled, pulled) || other.pulled == pulled)&&const DeepCollectionEquality().equals(other.conflicts, _conflicts));
}


@override
int get hashCode {
    return Object.hash(runtimeType,applied,skipped,purged,pushed,pulled,const DeepCollectionEquality().hash(_conflicts));
}

@override
String toString() {
    return 'SyncReport(applied: $applied, skipped: $skipped, purged: $purged, pushed: $pushed, pulled: $pulled, conflicts: $conflicts)';
}


}

/// @nodoc
abstract mixin class _$SyncReportCopyWith<$Res> implements $SyncReportCopyWith<$Res> {
  factory _$SyncReportCopyWith(_SyncReport value, $Res Function(_SyncReport) _then) = __$SyncReportCopyWithImpl;
@override @useResult
$Res call({
 int applied, int skipped, int purged, int pushed, int pulled, List<SyncConflict> conflicts
});




}
/// @nodoc
class __$SyncReportCopyWithImpl<$Res>
    implements _$SyncReportCopyWith<$Res> {
  __$SyncReportCopyWithImpl(this._self, this._then);

  final _SyncReport _self;
  final $Res Function(_SyncReport) _then;

/// Create a copy of SyncReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? applied = null,Object? skipped = null,Object? purged = null,Object? pushed = null,Object? pulled = null,Object? conflicts = null,}) {
  return _then(_SyncReport(
applied: null == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as int,purged: null == purged ? _self.purged : purged // ignore: cast_nullable_to_non_nullable
as int,pushed: null == pushed ? _self.pushed : pushed // ignore: cast_nullable_to_non_nullable
as int,pulled: null == pulled ? _self.pulled : pulled // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self._conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as List<SyncConflict>,
  ));
}


}

// dart format on
