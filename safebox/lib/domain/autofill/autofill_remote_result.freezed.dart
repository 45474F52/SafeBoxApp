// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'autofill_remote_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AutofillRemoteResult {

 String get id; String get title; String get login; Sensitive<String> get password; String get peerAlias; String get host;
/// Create a copy of AutofillRemoteResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutofillRemoteResultCopyWith<AutofillRemoteResult> get copyWith => _$AutofillRemoteResultCopyWithImpl<AutofillRemoteResult>(this as AutofillRemoteResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AutofillRemoteResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutofillRemoteResult&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.login, _this.login) || other.login == _this.login)&&(identical(other.password, _this.password) || other.password == _this.password)&&(identical(other.peerAlias, _this.peerAlias) || other.peerAlias == _this.peerAlias)&&(identical(other.host, _this.host) || other.host == _this.host));
}


@override
int get hashCode {
  final _this = this as AutofillRemoteResult;
  return Object.hash(runtimeType,_this.id,_this.title,_this.login,_this.password,_this.peerAlias,_this.host);
}



}

/// @nodoc
abstract mixin class $AutofillRemoteResultCopyWith<$Res>  {
  factory $AutofillRemoteResultCopyWith(AutofillRemoteResult value, $Res Function(AutofillRemoteResult) _then) = _$AutofillRemoteResultCopyWithImpl;
@useResult
$Res call({
 String id, String title, String login, Sensitive<String> password, String peerAlias, String host
});




}
/// @nodoc
class _$AutofillRemoteResultCopyWithImpl<$Res>
    implements $AutofillRemoteResultCopyWith<$Res> {
  _$AutofillRemoteResultCopyWithImpl(this._self, this._then);

  final AutofillRemoteResult _self;
  final $Res Function(AutofillRemoteResult) _then;

/// Create a copy of AutofillRemoteResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? login = null,Object? password = null,Object? peerAlias = null,Object? host = null,}) {
  return _then(AutofillRemoteResult(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,login: null == login ? _self.login : login // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,peerAlias: null == peerAlias ? _self.peerAlias : peerAlias // ignore: cast_nullable_to_non_nullable
as String,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AutofillRemoteResult].
extension AutofillRemoteResultPatterns on AutofillRemoteResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AutofillRemoteResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AutofillRemoteResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AutofillRemoteResult value)  $default,){
final _that = this;
switch (_that) {
case _AutofillRemoteResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AutofillRemoteResult value)?  $default,){
final _that = this;
switch (_that) {
case _AutofillRemoteResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String login,  Sensitive<String> password,  String peerAlias,  String host)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AutofillRemoteResult() when $default != null:
return $default(_that.id,_that.title,_that.login,_that.password,_that.peerAlias,_that.host);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String login,  Sensitive<String> password,  String peerAlias,  String host)  $default,) {final _that = this;
switch (_that) {
case _AutofillRemoteResult():
return $default(_that.id,_that.title,_that.login,_that.password,_that.peerAlias,_that.host);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String login,  Sensitive<String> password,  String peerAlias,  String host)?  $default,) {final _that = this;
switch (_that) {
case _AutofillRemoteResult() when $default != null:
return $default(_that.id,_that.title,_that.login,_that.password,_that.peerAlias,_that.host);case _:
  return null;

}
}

}

/// @nodoc


class _AutofillRemoteResult extends AutofillRemoteResult {
  const _AutofillRemoteResult({required this.id, required this.title, required this.login, required this.password, required this.peerAlias, required this.host}): super._();
  

@override final  String id;
@override final  String title;
@override final  String login;
@override final  Sensitive<String> password;
@override final  String peerAlias;
@override final  String host;

/// Create a copy of AutofillRemoteResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AutofillRemoteResultCopyWith<_AutofillRemoteResult> get copyWith => __$AutofillRemoteResultCopyWithImpl<_AutofillRemoteResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AutofillRemoteResult&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.login, login) || other.login == login)&&(identical(other.password, password) || other.password == password)&&(identical(other.peerAlias, peerAlias) || other.peerAlias == peerAlias)&&(identical(other.host, host) || other.host == host));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,login,password,peerAlias,host);
}



}

/// @nodoc
abstract mixin class _$AutofillRemoteResultCopyWith<$Res> implements $AutofillRemoteResultCopyWith<$Res> {
  factory _$AutofillRemoteResultCopyWith(_AutofillRemoteResult value, $Res Function(_AutofillRemoteResult) _then) = __$AutofillRemoteResultCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String login, Sensitive<String> password, String peerAlias, String host
});




}
/// @nodoc
class __$AutofillRemoteResultCopyWithImpl<$Res>
    implements _$AutofillRemoteResultCopyWith<$Res> {
  __$AutofillRemoteResultCopyWithImpl(this._self, this._then);

  final _AutofillRemoteResult _self;
  final $Res Function(_AutofillRemoteResult) _then;

/// Create a copy of AutofillRemoteResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? login = null,Object? password = null,Object? peerAlias = null,Object? host = null,}) {
  return _then(_AutofillRemoteResult(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,login: null == login ? _self.login : login // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,peerAlias: null == peerAlias ? _self.peerAlias : peerAlias // ignore: cast_nullable_to_non_nullable
as String,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$CrossDeviceAutofillOutcome {

 CrossDeviceAutofillReason get reason; AutofillRemoteResult? get result;
/// Create a copy of CrossDeviceAutofillOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CrossDeviceAutofillOutcomeCopyWith<CrossDeviceAutofillOutcome> get copyWith => _$CrossDeviceAutofillOutcomeCopyWithImpl<CrossDeviceAutofillOutcome>(this as CrossDeviceAutofillOutcome, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CrossDeviceAutofillOutcome;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CrossDeviceAutofillOutcome&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.result, _this.result) || other.result == _this.result));
}


@override
int get hashCode {
  final _this = this as CrossDeviceAutofillOutcome;
  return Object.hash(runtimeType,_this.reason,_this.result);
}



}

/// @nodoc
abstract mixin class $CrossDeviceAutofillOutcomeCopyWith<$Res>  {
  factory $CrossDeviceAutofillOutcomeCopyWith(CrossDeviceAutofillOutcome value, $Res Function(CrossDeviceAutofillOutcome) _then) = _$CrossDeviceAutofillOutcomeCopyWithImpl;
@useResult
$Res call({
 CrossDeviceAutofillReason reason, AutofillRemoteResult? result
});


$AutofillRemoteResultCopyWith<$Res>? get result;

}
/// @nodoc
class _$CrossDeviceAutofillOutcomeCopyWithImpl<$Res>
    implements $CrossDeviceAutofillOutcomeCopyWith<$Res> {
  _$CrossDeviceAutofillOutcomeCopyWithImpl(this._self, this._then);

  final CrossDeviceAutofillOutcome _self;
  final $Res Function(CrossDeviceAutofillOutcome) _then;

/// Create a copy of CrossDeviceAutofillOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reason = null,Object? result = freezed,}) {
  return _then(CrossDeviceAutofillOutcome(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as CrossDeviceAutofillReason,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as AutofillRemoteResult?,
  ));
}
/// Create a copy of CrossDeviceAutofillOutcome
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AutofillRemoteResultCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $AutofillRemoteResultCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}
}


/// Adds pattern-matching-related methods to [CrossDeviceAutofillOutcome].
extension CrossDeviceAutofillOutcomePatterns on CrossDeviceAutofillOutcome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CrossDeviceAutofillOutcome value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CrossDeviceAutofillOutcome() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CrossDeviceAutofillOutcome value)  $default,){
final _that = this;
switch (_that) {
case _CrossDeviceAutofillOutcome():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CrossDeviceAutofillOutcome value)?  $default,){
final _that = this;
switch (_that) {
case _CrossDeviceAutofillOutcome() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CrossDeviceAutofillReason reason,  AutofillRemoteResult? result)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CrossDeviceAutofillOutcome() when $default != null:
return $default(_that.reason,_that.result);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CrossDeviceAutofillReason reason,  AutofillRemoteResult? result)  $default,) {final _that = this;
switch (_that) {
case _CrossDeviceAutofillOutcome():
return $default(_that.reason,_that.result);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CrossDeviceAutofillReason reason,  AutofillRemoteResult? result)?  $default,) {final _that = this;
switch (_that) {
case _CrossDeviceAutofillOutcome() when $default != null:
return $default(_that.reason,_that.result);case _:
  return null;

}
}

}

/// @nodoc


class _CrossDeviceAutofillOutcome extends CrossDeviceAutofillOutcome {
  const _CrossDeviceAutofillOutcome({required this.reason, this.result}): super._();
  

@override final  CrossDeviceAutofillReason reason;
@override final  AutofillRemoteResult? result;

/// Create a copy of CrossDeviceAutofillOutcome
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CrossDeviceAutofillOutcomeCopyWith<_CrossDeviceAutofillOutcome> get copyWith => __$CrossDeviceAutofillOutcomeCopyWithImpl<_CrossDeviceAutofillOutcome>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CrossDeviceAutofillOutcome&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.result, result) || other.result == result));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason,result);
}



}

/// @nodoc
abstract mixin class _$CrossDeviceAutofillOutcomeCopyWith<$Res> implements $CrossDeviceAutofillOutcomeCopyWith<$Res> {
  factory _$CrossDeviceAutofillOutcomeCopyWith(_CrossDeviceAutofillOutcome value, $Res Function(_CrossDeviceAutofillOutcome) _then) = __$CrossDeviceAutofillOutcomeCopyWithImpl;
@override @useResult
$Res call({
 CrossDeviceAutofillReason reason, AutofillRemoteResult? result
});


@override $AutofillRemoteResultCopyWith<$Res>? get result;

}
/// @nodoc
class __$CrossDeviceAutofillOutcomeCopyWithImpl<$Res>
    implements _$CrossDeviceAutofillOutcomeCopyWith<$Res> {
  __$CrossDeviceAutofillOutcomeCopyWithImpl(this._self, this._then);

  final _CrossDeviceAutofillOutcome _self;
  final $Res Function(_CrossDeviceAutofillOutcome) _then;

/// Create a copy of CrossDeviceAutofillOutcome
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reason = null,Object? result = freezed,}) {
  return _then(_CrossDeviceAutofillOutcome(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as CrossDeviceAutofillReason,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as AutofillRemoteResult?,
  ));
}

/// Create a copy of CrossDeviceAutofillOutcome
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AutofillRemoteResultCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $AutofillRemoteResultCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}
}

// dart format on
