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

 int get imported; int get updated; int get deleted; int get skippedSelf; int get skippedDuplicate; int get pulled; int get pushed; List<SyncConflict> get conflicts;
/// Create a copy of SyncReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncReportCopyWith<SyncReport> get copyWith => _$SyncReportCopyWithImpl<SyncReport>(this as SyncReport, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SyncReport;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncReport&&(identical(other.imported, _this.imported) || other.imported == _this.imported)&&(identical(other.updated, _this.updated) || other.updated == _this.updated)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&(identical(other.skippedSelf, _this.skippedSelf) || other.skippedSelf == _this.skippedSelf)&&(identical(other.skippedDuplicate, _this.skippedDuplicate) || other.skippedDuplicate == _this.skippedDuplicate)&&(identical(other.pulled, _this.pulled) || other.pulled == _this.pulled)&&(identical(other.pushed, _this.pushed) || other.pushed == _this.pushed)&&const DeepCollectionEquality().equals(other.conflicts, _this.conflicts));
}


@override
int get hashCode {
  final _this = this as SyncReport;
  return Object.hash(runtimeType,_this.imported,_this.updated,_this.deleted,_this.skippedSelf,_this.skippedDuplicate,_this.pulled,_this.pushed,const DeepCollectionEquality().hash(_this.conflicts));
}

@override
String toString() {
  final _this = this as SyncReport;
  return 'SyncReport(imported: ${_this.imported}, updated: ${_this.updated}, deleted: ${_this.deleted}, skippedSelf: ${_this.skippedSelf}, skippedDuplicate: ${_this.skippedDuplicate}, pulled: ${_this.pulled}, pushed: ${_this.pushed}, conflicts: ${_this.conflicts})';
}


}

/// @nodoc
abstract mixin class $SyncReportCopyWith<$Res>  {
  factory $SyncReportCopyWith(SyncReport value, $Res Function(SyncReport) _then) = _$SyncReportCopyWithImpl;
@useResult
$Res call({
 int imported, int updated, int deleted, int skippedSelf, int skippedDuplicate, int pulled, int pushed, List<SyncConflict> conflicts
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
@pragma('vm:prefer-inline') @override $Res call({Object? imported = null,Object? updated = null,Object? deleted = null,Object? skippedSelf = null,Object? skippedDuplicate = null,Object? pulled = null,Object? pushed = null,Object? conflicts = null,}) {
  return _then(SyncReport(
imported: null == imported ? _self.imported : imported // ignore: cast_nullable_to_non_nullable
as int,updated: null == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as int,skippedSelf: null == skippedSelf ? _self.skippedSelf : skippedSelf // ignore: cast_nullable_to_non_nullable
as int,skippedDuplicate: null == skippedDuplicate ? _self.skippedDuplicate : skippedDuplicate // ignore: cast_nullable_to_non_nullable
as int,pulled: null == pulled ? _self.pulled : pulled // ignore: cast_nullable_to_non_nullable
as int,pushed: null == pushed ? _self.pushed : pushed // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int imported,  int updated,  int deleted,  int skippedSelf,  int skippedDuplicate,  int pulled,  int pushed,  List<SyncConflict> conflicts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncReport() when $default != null:
return $default(_that.imported,_that.updated,_that.deleted,_that.skippedSelf,_that.skippedDuplicate,_that.pulled,_that.pushed,_that.conflicts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int imported,  int updated,  int deleted,  int skippedSelf,  int skippedDuplicate,  int pulled,  int pushed,  List<SyncConflict> conflicts)  $default,) {final _that = this;
switch (_that) {
case _SyncReport():
return $default(_that.imported,_that.updated,_that.deleted,_that.skippedSelf,_that.skippedDuplicate,_that.pulled,_that.pushed,_that.conflicts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int imported,  int updated,  int deleted,  int skippedSelf,  int skippedDuplicate,  int pulled,  int pushed,  List<SyncConflict> conflicts)?  $default,) {final _that = this;
switch (_that) {
case _SyncReport() when $default != null:
return $default(_that.imported,_that.updated,_that.deleted,_that.skippedSelf,_that.skippedDuplicate,_that.pulled,_that.pushed,_that.conflicts);case _:
  return null;

}
}

}

/// @nodoc


class _SyncReport extends SyncReport {
  const _SyncReport({this.imported = 0, this.updated = 0, this.deleted = 0, this.skippedSelf = 0, this.skippedDuplicate = 0, this.pulled = 0, this.pushed = 0,  List<SyncConflict> conflicts = const <SyncConflict>[]}): _conflicts = conflicts,super._();
  

@override@JsonKey() final  int imported;
@override@JsonKey() final  int updated;
@override@JsonKey() final  int deleted;
@override@JsonKey() final  int skippedSelf;
@override@JsonKey() final  int skippedDuplicate;
@override@JsonKey() final  int pulled;
@override@JsonKey() final  int pushed;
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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncReport&&(identical(other.imported, imported) || other.imported == imported)&&(identical(other.updated, updated) || other.updated == updated)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.skippedSelf, skippedSelf) || other.skippedSelf == skippedSelf)&&(identical(other.skippedDuplicate, skippedDuplicate) || other.skippedDuplicate == skippedDuplicate)&&(identical(other.pulled, pulled) || other.pulled == pulled)&&(identical(other.pushed, pushed) || other.pushed == pushed)&&const DeepCollectionEquality().equals(other.conflicts, _conflicts));
}


@override
int get hashCode {
    return Object.hash(runtimeType,imported,updated,deleted,skippedSelf,skippedDuplicate,pulled,pushed,const DeepCollectionEquality().hash(_conflicts));
}

@override
String toString() {
    return 'SyncReport(imported: $imported, updated: $updated, deleted: $deleted, skippedSelf: $skippedSelf, skippedDuplicate: $skippedDuplicate, pulled: $pulled, pushed: $pushed, conflicts: $conflicts)';
}


}

/// @nodoc
abstract mixin class _$SyncReportCopyWith<$Res> implements $SyncReportCopyWith<$Res> {
  factory _$SyncReportCopyWith(_SyncReport value, $Res Function(_SyncReport) _then) = __$SyncReportCopyWithImpl;
@override @useResult
$Res call({
 int imported, int updated, int deleted, int skippedSelf, int skippedDuplicate, int pulled, int pushed, List<SyncConflict> conflicts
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
@override @pragma('vm:prefer-inline') $Res call({Object? imported = null,Object? updated = null,Object? deleted = null,Object? skippedSelf = null,Object? skippedDuplicate = null,Object? pulled = null,Object? pushed = null,Object? conflicts = null,}) {
  return _then(_SyncReport(
imported: null == imported ? _self.imported : imported // ignore: cast_nullable_to_non_nullable
as int,updated: null == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as int,skippedSelf: null == skippedSelf ? _self.skippedSelf : skippedSelf // ignore: cast_nullable_to_non_nullable
as int,skippedDuplicate: null == skippedDuplicate ? _self.skippedDuplicate : skippedDuplicate // ignore: cast_nullable_to_non_nullable
as int,pulled: null == pulled ? _self.pulled : pulled // ignore: cast_nullable_to_non_nullable
as int,pushed: null == pushed ? _self.pushed : pushed // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self._conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as List<SyncConflict>,
  ));
}


}

// dart format on
