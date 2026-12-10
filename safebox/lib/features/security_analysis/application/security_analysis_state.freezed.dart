// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'security_analysis_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SecurityAnalysisState {

 SecurityReport get report; bool get isCheckingHibp; int get hibpChecked; int get hibpTotal; int get hibpFound; bool get hibpNetworkError;
/// Create a copy of SecurityAnalysisState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SecurityAnalysisStateCopyWith<SecurityAnalysisState> get copyWith => _$SecurityAnalysisStateCopyWithImpl<SecurityAnalysisState>(this as SecurityAnalysisState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SecurityAnalysisState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SecurityAnalysisState&&(identical(other.report, _this.report) || other.report == _this.report)&&(identical(other.isCheckingHibp, _this.isCheckingHibp) || other.isCheckingHibp == _this.isCheckingHibp)&&(identical(other.hibpChecked, _this.hibpChecked) || other.hibpChecked == _this.hibpChecked)&&(identical(other.hibpTotal, _this.hibpTotal) || other.hibpTotal == _this.hibpTotal)&&(identical(other.hibpFound, _this.hibpFound) || other.hibpFound == _this.hibpFound)&&(identical(other.hibpNetworkError, _this.hibpNetworkError) || other.hibpNetworkError == _this.hibpNetworkError));
}


@override
int get hashCode {
  final _this = this as SecurityAnalysisState;
  return Object.hash(runtimeType,_this.report,_this.isCheckingHibp,_this.hibpChecked,_this.hibpTotal,_this.hibpFound,_this.hibpNetworkError);
}

@override
String toString() {
  final _this = this as SecurityAnalysisState;
  return 'SecurityAnalysisState(report: ${_this.report}, isCheckingHibp: ${_this.isCheckingHibp}, hibpChecked: ${_this.hibpChecked}, hibpTotal: ${_this.hibpTotal}, hibpFound: ${_this.hibpFound}, hibpNetworkError: ${_this.hibpNetworkError})';
}


}

/// @nodoc
abstract mixin class $SecurityAnalysisStateCopyWith<$Res>  {
  factory $SecurityAnalysisStateCopyWith(SecurityAnalysisState value, $Res Function(SecurityAnalysisState) _then) = _$SecurityAnalysisStateCopyWithImpl;
@useResult
$Res call({
 SecurityReport report, bool isCheckingHibp, int hibpChecked, int hibpTotal, int hibpFound, bool hibpNetworkError
});


$SecurityReportCopyWith<$Res> get report;

}
/// @nodoc
class _$SecurityAnalysisStateCopyWithImpl<$Res>
    implements $SecurityAnalysisStateCopyWith<$Res> {
  _$SecurityAnalysisStateCopyWithImpl(this._self, this._then);

  final SecurityAnalysisState _self;
  final $Res Function(SecurityAnalysisState) _then;

/// Create a copy of SecurityAnalysisState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? report = null,Object? isCheckingHibp = null,Object? hibpChecked = null,Object? hibpTotal = null,Object? hibpFound = null,Object? hibpNetworkError = null,}) {
  return _then(SecurityAnalysisState(
report: null == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as SecurityReport,isCheckingHibp: null == isCheckingHibp ? _self.isCheckingHibp : isCheckingHibp // ignore: cast_nullable_to_non_nullable
as bool,hibpChecked: null == hibpChecked ? _self.hibpChecked : hibpChecked // ignore: cast_nullable_to_non_nullable
as int,hibpTotal: null == hibpTotal ? _self.hibpTotal : hibpTotal // ignore: cast_nullable_to_non_nullable
as int,hibpFound: null == hibpFound ? _self.hibpFound : hibpFound // ignore: cast_nullable_to_non_nullable
as int,hibpNetworkError: null == hibpNetworkError ? _self.hibpNetworkError : hibpNetworkError // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of SecurityAnalysisState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SecurityReportCopyWith<$Res> get report {
  
  return $SecurityReportCopyWith<$Res>(_self.report, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}


/// Adds pattern-matching-related methods to [SecurityAnalysisState].
extension SecurityAnalysisStatePatterns on SecurityAnalysisState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SecurityAnalysisState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SecurityAnalysisState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SecurityAnalysisState value)  $default,){
final _that = this;
switch (_that) {
case _SecurityAnalysisState():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SecurityAnalysisState value)?  $default,){
final _that = this;
switch (_that) {
case _SecurityAnalysisState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SecurityReport report,  bool isCheckingHibp,  int hibpChecked,  int hibpTotal,  int hibpFound,  bool hibpNetworkError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SecurityAnalysisState() when $default != null:
return $default(_that.report,_that.isCheckingHibp,_that.hibpChecked,_that.hibpTotal,_that.hibpFound,_that.hibpNetworkError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SecurityReport report,  bool isCheckingHibp,  int hibpChecked,  int hibpTotal,  int hibpFound,  bool hibpNetworkError)  $default,) {final _that = this;
switch (_that) {
case _SecurityAnalysisState():
return $default(_that.report,_that.isCheckingHibp,_that.hibpChecked,_that.hibpTotal,_that.hibpFound,_that.hibpNetworkError);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SecurityReport report,  bool isCheckingHibp,  int hibpChecked,  int hibpTotal,  int hibpFound,  bool hibpNetworkError)?  $default,) {final _that = this;
switch (_that) {
case _SecurityAnalysisState() when $default != null:
return $default(_that.report,_that.isCheckingHibp,_that.hibpChecked,_that.hibpTotal,_that.hibpFound,_that.hibpNetworkError);case _:
  return null;

}
}

}

/// @nodoc


class _SecurityAnalysisState implements SecurityAnalysisState {
  const _SecurityAnalysisState({required this.report, this.isCheckingHibp = false, this.hibpChecked = 0, this.hibpTotal = 0, this.hibpFound = 0, this.hibpNetworkError = false});
  

@override final  SecurityReport report;
@override@JsonKey() final  bool isCheckingHibp;
@override@JsonKey() final  int hibpChecked;
@override@JsonKey() final  int hibpTotal;
@override@JsonKey() final  int hibpFound;
@override@JsonKey() final  bool hibpNetworkError;

/// Create a copy of SecurityAnalysisState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SecurityAnalysisStateCopyWith<_SecurityAnalysisState> get copyWith => __$SecurityAnalysisStateCopyWithImpl<_SecurityAnalysisState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SecurityAnalysisState&&(identical(other.report, report) || other.report == report)&&(identical(other.isCheckingHibp, isCheckingHibp) || other.isCheckingHibp == isCheckingHibp)&&(identical(other.hibpChecked, hibpChecked) || other.hibpChecked == hibpChecked)&&(identical(other.hibpTotal, hibpTotal) || other.hibpTotal == hibpTotal)&&(identical(other.hibpFound, hibpFound) || other.hibpFound == hibpFound)&&(identical(other.hibpNetworkError, hibpNetworkError) || other.hibpNetworkError == hibpNetworkError));
}


@override
int get hashCode {
    return Object.hash(runtimeType,report,isCheckingHibp,hibpChecked,hibpTotal,hibpFound,hibpNetworkError);
}

@override
String toString() {
    return 'SecurityAnalysisState(report: $report, isCheckingHibp: $isCheckingHibp, hibpChecked: $hibpChecked, hibpTotal: $hibpTotal, hibpFound: $hibpFound, hibpNetworkError: $hibpNetworkError)';
}


}

/// @nodoc
abstract mixin class _$SecurityAnalysisStateCopyWith<$Res> implements $SecurityAnalysisStateCopyWith<$Res> {
  factory _$SecurityAnalysisStateCopyWith(_SecurityAnalysisState value, $Res Function(_SecurityAnalysisState) _then) = __$SecurityAnalysisStateCopyWithImpl;
@override @useResult
$Res call({
 SecurityReport report, bool isCheckingHibp, int hibpChecked, int hibpTotal, int hibpFound, bool hibpNetworkError
});


@override $SecurityReportCopyWith<$Res> get report;

}
/// @nodoc
class __$SecurityAnalysisStateCopyWithImpl<$Res>
    implements _$SecurityAnalysisStateCopyWith<$Res> {
  __$SecurityAnalysisStateCopyWithImpl(this._self, this._then);

  final _SecurityAnalysisState _self;
  final $Res Function(_SecurityAnalysisState) _then;

/// Create a copy of SecurityAnalysisState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? report = null,Object? isCheckingHibp = null,Object? hibpChecked = null,Object? hibpTotal = null,Object? hibpFound = null,Object? hibpNetworkError = null,}) {
  return _then(_SecurityAnalysisState(
report: null == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as SecurityReport,isCheckingHibp: null == isCheckingHibp ? _self.isCheckingHibp : isCheckingHibp // ignore: cast_nullable_to_non_nullable
as bool,hibpChecked: null == hibpChecked ? _self.hibpChecked : hibpChecked // ignore: cast_nullable_to_non_nullable
as int,hibpTotal: null == hibpTotal ? _self.hibpTotal : hibpTotal // ignore: cast_nullable_to_non_nullable
as int,hibpFound: null == hibpFound ? _self.hibpFound : hibpFound // ignore: cast_nullable_to_non_nullable
as int,hibpNetworkError: null == hibpNetworkError ? _self.hibpNetworkError : hibpNetworkError // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SecurityAnalysisState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SecurityReportCopyWith<$Res> get report {
  
  return $SecurityReportCopyWith<$Res>(_self.report, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}

// dart format on
