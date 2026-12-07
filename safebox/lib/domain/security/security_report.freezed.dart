// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'security_report.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SecurityReport {

 List<PasswordItem> get weak; List<PasswordItem> get reused; List<PasswordItem> get compromised; List<PasswordItem> get old; int get total; int get goodCount; int get uniqueProblemCount;
/// Create a copy of SecurityReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SecurityReportCopyWith<SecurityReport> get copyWith => _$SecurityReportCopyWithImpl<SecurityReport>(this as SecurityReport, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SecurityReport;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SecurityReport&&const DeepCollectionEquality().equals(other.weak, _this.weak)&&const DeepCollectionEquality().equals(other.reused, _this.reused)&&const DeepCollectionEquality().equals(other.compromised, _this.compromised)&&const DeepCollectionEquality().equals(other.old, _this.old)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.goodCount, _this.goodCount) || other.goodCount == _this.goodCount)&&(identical(other.uniqueProblemCount, _this.uniqueProblemCount) || other.uniqueProblemCount == _this.uniqueProblemCount));
}


@override
int get hashCode {
  final _this = this as SecurityReport;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.weak),const DeepCollectionEquality().hash(_this.reused),const DeepCollectionEquality().hash(_this.compromised),const DeepCollectionEquality().hash(_this.old),_this.total,_this.goodCount,_this.uniqueProblemCount);
}

@override
String toString() {
  final _this = this as SecurityReport;
  return 'SecurityReport(weak: ${_this.weak}, reused: ${_this.reused}, compromised: ${_this.compromised}, old: ${_this.old}, total: ${_this.total}, goodCount: ${_this.goodCount}, uniqueProblemCount: ${_this.uniqueProblemCount})';
}


}

/// @nodoc
abstract mixin class $SecurityReportCopyWith<$Res>  {
  factory $SecurityReportCopyWith(SecurityReport value, $Res Function(SecurityReport) _then) = _$SecurityReportCopyWithImpl;
@useResult
$Res call({
 List<PasswordItem> weak, List<PasswordItem> reused, List<PasswordItem> compromised, List<PasswordItem> old, int total, int goodCount, int uniqueProblemCount
});




}
/// @nodoc
class _$SecurityReportCopyWithImpl<$Res>
    implements $SecurityReportCopyWith<$Res> {
  _$SecurityReportCopyWithImpl(this._self, this._then);

  final SecurityReport _self;
  final $Res Function(SecurityReport) _then;

/// Create a copy of SecurityReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? weak = null,Object? reused = null,Object? compromised = null,Object? old = null,Object? total = null,Object? goodCount = null,Object? uniqueProblemCount = null,}) {
  return _then(SecurityReport(
weak: null == weak ? _self.weak : weak // ignore: cast_nullable_to_non_nullable
as List<PasswordItem>,reused: null == reused ? _self.reused : reused // ignore: cast_nullable_to_non_nullable
as List<PasswordItem>,compromised: null == compromised ? _self.compromised : compromised // ignore: cast_nullable_to_non_nullable
as List<PasswordItem>,old: null == old ? _self.old : old // ignore: cast_nullable_to_non_nullable
as List<PasswordItem>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,goodCount: null == goodCount ? _self.goodCount : goodCount // ignore: cast_nullable_to_non_nullable
as int,uniqueProblemCount: null == uniqueProblemCount ? _self.uniqueProblemCount : uniqueProblemCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SecurityReport].
extension SecurityReportPatterns on SecurityReport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SecurityReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SecurityReport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SecurityReport value)  $default,){
final _that = this;
switch (_that) {
case _SecurityReport():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SecurityReport value)?  $default,){
final _that = this;
switch (_that) {
case _SecurityReport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PasswordItem> weak,  List<PasswordItem> reused,  List<PasswordItem> compromised,  List<PasswordItem> old,  int total,  int goodCount,  int uniqueProblemCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SecurityReport() when $default != null:
return $default(_that.weak,_that.reused,_that.compromised,_that.old,_that.total,_that.goodCount,_that.uniqueProblemCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PasswordItem> weak,  List<PasswordItem> reused,  List<PasswordItem> compromised,  List<PasswordItem> old,  int total,  int goodCount,  int uniqueProblemCount)  $default,) {final _that = this;
switch (_that) {
case _SecurityReport():
return $default(_that.weak,_that.reused,_that.compromised,_that.old,_that.total,_that.goodCount,_that.uniqueProblemCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PasswordItem> weak,  List<PasswordItem> reused,  List<PasswordItem> compromised,  List<PasswordItem> old,  int total,  int goodCount,  int uniqueProblemCount)?  $default,) {final _that = this;
switch (_that) {
case _SecurityReport() when $default != null:
return $default(_that.weak,_that.reused,_that.compromised,_that.old,_that.total,_that.goodCount,_that.uniqueProblemCount);case _:
  return null;

}
}

}

/// @nodoc


class _SecurityReport extends SecurityReport {
  const _SecurityReport({required  List<PasswordItem> weak, required  List<PasswordItem> reused, required  List<PasswordItem> compromised, required  List<PasswordItem> old, required this.total, required this.goodCount, required this.uniqueProblemCount}): _weak = weak,_reused = reused,_compromised = compromised,_old = old,super._();
  

 final  List<PasswordItem> _weak;
@override List<PasswordItem> get weak {
  if (_weak is EqualUnmodifiableListView) return _weak;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weak);
}

 final  List<PasswordItem> _reused;
@override List<PasswordItem> get reused {
  if (_reused is EqualUnmodifiableListView) return _reused;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reused);
}

 final  List<PasswordItem> _compromised;
@override List<PasswordItem> get compromised {
  if (_compromised is EqualUnmodifiableListView) return _compromised;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_compromised);
}

 final  List<PasswordItem> _old;
@override List<PasswordItem> get old {
  if (_old is EqualUnmodifiableListView) return _old;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_old);
}

@override final  int total;
@override final  int goodCount;
@override final  int uniqueProblemCount;

/// Create a copy of SecurityReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SecurityReportCopyWith<_SecurityReport> get copyWith => __$SecurityReportCopyWithImpl<_SecurityReport>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SecurityReport&&const DeepCollectionEquality().equals(other.weak, _weak)&&const DeepCollectionEquality().equals(other.reused, _reused)&&const DeepCollectionEquality().equals(other.compromised, _compromised)&&const DeepCollectionEquality().equals(other.old, _old)&&(identical(other.total, total) || other.total == total)&&(identical(other.goodCount, goodCount) || other.goodCount == goodCount)&&(identical(other.uniqueProblemCount, uniqueProblemCount) || other.uniqueProblemCount == uniqueProblemCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_weak),const DeepCollectionEquality().hash(_reused),const DeepCollectionEquality().hash(_compromised),const DeepCollectionEquality().hash(_old),total,goodCount,uniqueProblemCount);
}

@override
String toString() {
    return 'SecurityReport(weak: $weak, reused: $reused, compromised: $compromised, old: $old, total: $total, goodCount: $goodCount, uniqueProblemCount: $uniqueProblemCount)';
}


}

/// @nodoc
abstract mixin class _$SecurityReportCopyWith<$Res> implements $SecurityReportCopyWith<$Res> {
  factory _$SecurityReportCopyWith(_SecurityReport value, $Res Function(_SecurityReport) _then) = __$SecurityReportCopyWithImpl;
@override @useResult
$Res call({
 List<PasswordItem> weak, List<PasswordItem> reused, List<PasswordItem> compromised, List<PasswordItem> old, int total, int goodCount, int uniqueProblemCount
});




}
/// @nodoc
class __$SecurityReportCopyWithImpl<$Res>
    implements _$SecurityReportCopyWith<$Res> {
  __$SecurityReportCopyWithImpl(this._self, this._then);

  final _SecurityReport _self;
  final $Res Function(_SecurityReport) _then;

/// Create a copy of SecurityReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? weak = null,Object? reused = null,Object? compromised = null,Object? old = null,Object? total = null,Object? goodCount = null,Object? uniqueProblemCount = null,}) {
  return _then(_SecurityReport(
weak: null == weak ? _self._weak : weak // ignore: cast_nullable_to_non_nullable
as List<PasswordItem>,reused: null == reused ? _self._reused : reused // ignore: cast_nullable_to_non_nullable
as List<PasswordItem>,compromised: null == compromised ? _self._compromised : compromised // ignore: cast_nullable_to_non_nullable
as List<PasswordItem>,old: null == old ? _self._old : old // ignore: cast_nullable_to_non_nullable
as List<PasswordItem>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,goodCount: null == goodCount ? _self.goodCount : goodCount // ignore: cast_nullable_to_non_nullable
as int,uniqueProblemCount: null == uniqueProblemCount ? _self.uniqueProblemCount : uniqueProblemCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
