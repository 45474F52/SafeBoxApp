// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'otp_edit_view_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OtpAccountDraft {

 String get issuer; String get account; Sensitive<String> get secret; OtpType get type; OtpAlgorithm get algorithm; int get digits; int get periodSeconds; int get counter; List<String> get tags; bool get favorite;
/// Create a copy of OtpAccountDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OtpAccountDraftCopyWith<OtpAccountDraft> get copyWith => _$OtpAccountDraftCopyWithImpl<OtpAccountDraft>(this as OtpAccountDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OtpAccountDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OtpAccountDraft&&(identical(other.issuer, _this.issuer) || other.issuer == _this.issuer)&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.secret, _this.secret) || other.secret == _this.secret)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.algorithm, _this.algorithm) || other.algorithm == _this.algorithm)&&(identical(other.digits, _this.digits) || other.digits == _this.digits)&&(identical(other.periodSeconds, _this.periodSeconds) || other.periodSeconds == _this.periodSeconds)&&(identical(other.counter, _this.counter) || other.counter == _this.counter)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite));
}


@override
int get hashCode {
  final _this = this as OtpAccountDraft;
  return Object.hash(runtimeType,_this.issuer,_this.account,_this.secret,_this.type,_this.algorithm,_this.digits,_this.periodSeconds,_this.counter,const DeepCollectionEquality().hash(_this.tags),_this.favorite);
}



}

/// @nodoc
abstract mixin class $OtpAccountDraftCopyWith<$Res>  {
  factory $OtpAccountDraftCopyWith(OtpAccountDraft value, $Res Function(OtpAccountDraft) _then) = _$OtpAccountDraftCopyWithImpl;
@useResult
$Res call({
 String issuer, String account, Sensitive<String> secret, OtpType type, OtpAlgorithm algorithm, int digits, int periodSeconds, int counter, List<String> tags, bool favorite
});




}
/// @nodoc
class _$OtpAccountDraftCopyWithImpl<$Res>
    implements $OtpAccountDraftCopyWith<$Res> {
  _$OtpAccountDraftCopyWithImpl(this._self, this._then);

  final OtpAccountDraft _self;
  final $Res Function(OtpAccountDraft) _then;

/// Create a copy of OtpAccountDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? issuer = null,Object? account = null,Object? secret = null,Object? type = null,Object? algorithm = null,Object? digits = null,Object? periodSeconds = null,Object? counter = null,Object? tags = null,Object? favorite = null,}) {
  return _then(OtpAccountDraft(
issuer: null == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String,secret: null == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as OtpType,algorithm: null == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as OtpAlgorithm,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,periodSeconds: null == periodSeconds ? _self.periodSeconds : periodSeconds // ignore: cast_nullable_to_non_nullable
as int,counter: null == counter ? _self.counter : counter // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OtpAccountDraft].
extension OtpAccountDraftPatterns on OtpAccountDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OtpAccountDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OtpAccountDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OtpAccountDraft value)  $default,){
final _that = this;
switch (_that) {
case _OtpAccountDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OtpAccountDraft value)?  $default,){
final _that = this;
switch (_that) {
case _OtpAccountDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String issuer,  String account,  Sensitive<String> secret,  OtpType type,  OtpAlgorithm algorithm,  int digits,  int periodSeconds,  int counter,  List<String> tags,  bool favorite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OtpAccountDraft() when $default != null:
return $default(_that.issuer,_that.account,_that.secret,_that.type,_that.algorithm,_that.digits,_that.periodSeconds,_that.counter,_that.tags,_that.favorite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String issuer,  String account,  Sensitive<String> secret,  OtpType type,  OtpAlgorithm algorithm,  int digits,  int periodSeconds,  int counter,  List<String> tags,  bool favorite)  $default,) {final _that = this;
switch (_that) {
case _OtpAccountDraft():
return $default(_that.issuer,_that.account,_that.secret,_that.type,_that.algorithm,_that.digits,_that.periodSeconds,_that.counter,_that.tags,_that.favorite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String issuer,  String account,  Sensitive<String> secret,  OtpType type,  OtpAlgorithm algorithm,  int digits,  int periodSeconds,  int counter,  List<String> tags,  bool favorite)?  $default,) {final _that = this;
switch (_that) {
case _OtpAccountDraft() when $default != null:
return $default(_that.issuer,_that.account,_that.secret,_that.type,_that.algorithm,_that.digits,_that.periodSeconds,_that.counter,_that.tags,_that.favorite);case _:
  return null;

}
}

}

/// @nodoc


class _OtpAccountDraft extends OtpAccountDraft {
  const _OtpAccountDraft({this.issuer = '', this.account = '', required this.secret, this.type = OtpType.totp, this.algorithm = OtpAlgorithm.sha1, this.digits = 6, this.periodSeconds = 30, this.counter = 0,  List<String> tags = const <String>[], this.favorite = false}): _tags = tags,super._();
  

@override@JsonKey() final  String issuer;
@override@JsonKey() final  String account;
@override final  Sensitive<String> secret;
@override@JsonKey() final  OtpType type;
@override@JsonKey() final  OtpAlgorithm algorithm;
@override@JsonKey() final  int digits;
@override@JsonKey() final  int periodSeconds;
@override@JsonKey() final  int counter;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  bool favorite;

/// Create a copy of OtpAccountDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OtpAccountDraftCopyWith<_OtpAccountDraft> get copyWith => __$OtpAccountDraftCopyWithImpl<_OtpAccountDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OtpAccountDraft&&(identical(other.issuer, issuer) || other.issuer == issuer)&&(identical(other.account, account) || other.account == account)&&(identical(other.secret, secret) || other.secret == secret)&&(identical(other.type, type) || other.type == type)&&(identical(other.algorithm, algorithm) || other.algorithm == algorithm)&&(identical(other.digits, digits) || other.digits == digits)&&(identical(other.periodSeconds, periodSeconds) || other.periodSeconds == periodSeconds)&&(identical(other.counter, counter) || other.counter == counter)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.favorite, favorite) || other.favorite == favorite));
}


@override
int get hashCode {
    return Object.hash(runtimeType,issuer,account,secret,type,algorithm,digits,periodSeconds,counter,const DeepCollectionEquality().hash(_tags),favorite);
}



}

/// @nodoc
abstract mixin class _$OtpAccountDraftCopyWith<$Res> implements $OtpAccountDraftCopyWith<$Res> {
  factory _$OtpAccountDraftCopyWith(_OtpAccountDraft value, $Res Function(_OtpAccountDraft) _then) = __$OtpAccountDraftCopyWithImpl;
@override @useResult
$Res call({
 String issuer, String account, Sensitive<String> secret, OtpType type, OtpAlgorithm algorithm, int digits, int periodSeconds, int counter, List<String> tags, bool favorite
});




}
/// @nodoc
class __$OtpAccountDraftCopyWithImpl<$Res>
    implements _$OtpAccountDraftCopyWith<$Res> {
  __$OtpAccountDraftCopyWithImpl(this._self, this._then);

  final _OtpAccountDraft _self;
  final $Res Function(_OtpAccountDraft) _then;

/// Create a copy of OtpAccountDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? issuer = null,Object? account = null,Object? secret = null,Object? type = null,Object? algorithm = null,Object? digits = null,Object? periodSeconds = null,Object? counter = null,Object? tags = null,Object? favorite = null,}) {
  return _then(_OtpAccountDraft(
issuer: null == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String,secret: null == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as OtpType,algorithm: null == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as OtpAlgorithm,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,periodSeconds: null == periodSeconds ? _self.periodSeconds : periodSeconds // ignore: cast_nullable_to_non_nullable
as int,counter: null == counter ? _self.counter : counter // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$OtpEditViewState {

 OtpEditMode get mode; OtpAccountDraft get draft;/// Исходный черновик (для edit) — для сравнения и isDirty.
 OtpAccountDraft? get original; bool get isLoading; bool get isSaving; Map<OtpEditField, String> get errors;/// Сигнал виджету навигировать.
 bool get isSaved; bool get isDeleted;/// Ключ локализованного сообщения (snackbar).
 String? get errorMessageKey;
/// Create a copy of OtpEditViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OtpEditViewStateCopyWith<OtpEditViewState> get copyWith => _$OtpEditViewStateCopyWithImpl<OtpEditViewState>(this as OtpEditViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OtpEditViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OtpEditViewState&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.original, _this.original) || other.original == _this.original)&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.isSaving, _this.isSaving) || other.isSaving == _this.isSaving)&&const DeepCollectionEquality().equals(other.errors, _this.errors)&&(identical(other.isSaved, _this.isSaved) || other.isSaved == _this.isSaved)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.errorMessageKey, _this.errorMessageKey) || other.errorMessageKey == _this.errorMessageKey));
}


@override
int get hashCode {
  final _this = this as OtpEditViewState;
  return Object.hash(runtimeType,_this.mode,_this.draft,_this.original,_this.isLoading,_this.isSaving,const DeepCollectionEquality().hash(_this.errors),_this.isSaved,_this.isDeleted,_this.errorMessageKey);
}



}

/// @nodoc
abstract mixin class $OtpEditViewStateCopyWith<$Res>  {
  factory $OtpEditViewStateCopyWith(OtpEditViewState value, $Res Function(OtpEditViewState) _then) = _$OtpEditViewStateCopyWithImpl;
@useResult
$Res call({
 OtpEditMode mode, OtpAccountDraft draft, OtpAccountDraft? original, bool isLoading, bool isSaving, Map<OtpEditField, String> errors, bool isSaved, bool isDeleted, String? errorMessageKey
});


$OtpAccountDraftCopyWith<$Res> get draft;$OtpAccountDraftCopyWith<$Res>? get original;

}
/// @nodoc
class _$OtpEditViewStateCopyWithImpl<$Res>
    implements $OtpEditViewStateCopyWith<$Res> {
  _$OtpEditViewStateCopyWithImpl(this._self, this._then);

  final OtpEditViewState _self;
  final $Res Function(OtpEditViewState) _then;

/// Create a copy of OtpEditViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? draft = null,Object? original = freezed,Object? isLoading = null,Object? isSaving = null,Object? errors = null,Object? isSaved = null,Object? isDeleted = null,Object? errorMessageKey = freezed,}) {
  return _then(OtpEditViewState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as OtpEditMode,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as OtpAccountDraft,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as OtpAccountDraft?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as Map<OtpEditField, String>,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of OtpEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OtpAccountDraftCopyWith<$Res> get draft {
  
  return $OtpAccountDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of OtpEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OtpAccountDraftCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $OtpAccountDraftCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}


/// Adds pattern-matching-related methods to [OtpEditViewState].
extension OtpEditViewStatePatterns on OtpEditViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OtpEditViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OtpEditViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OtpEditViewState value)  $default,){
final _that = this;
switch (_that) {
case _OtpEditViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OtpEditViewState value)?  $default,){
final _that = this;
switch (_that) {
case _OtpEditViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( OtpEditMode mode,  OtpAccountDraft draft,  OtpAccountDraft? original,  bool isLoading,  bool isSaving,  Map<OtpEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OtpEditViewState() when $default != null:
return $default(_that.mode,_that.draft,_that.original,_that.isLoading,_that.isSaving,_that.errors,_that.isSaved,_that.isDeleted,_that.errorMessageKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( OtpEditMode mode,  OtpAccountDraft draft,  OtpAccountDraft? original,  bool isLoading,  bool isSaving,  Map<OtpEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)  $default,) {final _that = this;
switch (_that) {
case _OtpEditViewState():
return $default(_that.mode,_that.draft,_that.original,_that.isLoading,_that.isSaving,_that.errors,_that.isSaved,_that.isDeleted,_that.errorMessageKey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( OtpEditMode mode,  OtpAccountDraft draft,  OtpAccountDraft? original,  bool isLoading,  bool isSaving,  Map<OtpEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)?  $default,) {final _that = this;
switch (_that) {
case _OtpEditViewState() when $default != null:
return $default(_that.mode,_that.draft,_that.original,_that.isLoading,_that.isSaving,_that.errors,_that.isSaved,_that.isDeleted,_that.errorMessageKey);case _:
  return null;

}
}

}

/// @nodoc


class _OtpEditViewState extends OtpEditViewState {
  const _OtpEditViewState({this.mode = OtpEditMode.create, this.draft = OtpAccountDraft.empty, this.original, this.isLoading = false, this.isSaving = false,  Map<OtpEditField, String> errors = const {}, this.isSaved = false, this.isDeleted = false, this.errorMessageKey}): _errors = errors,super._();
  

@override@JsonKey() final  OtpEditMode mode;
@override@JsonKey() final  OtpAccountDraft draft;
/// Исходный черновик (для edit) — для сравнения и isDirty.
@override final  OtpAccountDraft? original;
@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isSaving;
 final  Map<OtpEditField, String> _errors;
@override@JsonKey() Map<OtpEditField, String> get errors {
  if (_errors is EqualUnmodifiableMapView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_errors);
}

/// Сигнал виджету навигировать.
@override@JsonKey() final  bool isSaved;
@override@JsonKey() final  bool isDeleted;
/// Ключ локализованного сообщения (snackbar).
@override final  String? errorMessageKey;

/// Create a copy of OtpEditViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OtpEditViewStateCopyWith<_OtpEditViewState> get copyWith => __$OtpEditViewStateCopyWithImpl<_OtpEditViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OtpEditViewState&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.original, original) || other.original == original)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&const DeepCollectionEquality().equals(other.errors, _errors)&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.errorMessageKey, errorMessageKey) || other.errorMessageKey == errorMessageKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,draft,original,isLoading,isSaving,const DeepCollectionEquality().hash(_errors),isSaved,isDeleted,errorMessageKey);
}



}

/// @nodoc
abstract mixin class _$OtpEditViewStateCopyWith<$Res> implements $OtpEditViewStateCopyWith<$Res> {
  factory _$OtpEditViewStateCopyWith(_OtpEditViewState value, $Res Function(_OtpEditViewState) _then) = __$OtpEditViewStateCopyWithImpl;
@override @useResult
$Res call({
 OtpEditMode mode, OtpAccountDraft draft, OtpAccountDraft? original, bool isLoading, bool isSaving, Map<OtpEditField, String> errors, bool isSaved, bool isDeleted, String? errorMessageKey
});


@override $OtpAccountDraftCopyWith<$Res> get draft;@override $OtpAccountDraftCopyWith<$Res>? get original;

}
/// @nodoc
class __$OtpEditViewStateCopyWithImpl<$Res>
    implements _$OtpEditViewStateCopyWith<$Res> {
  __$OtpEditViewStateCopyWithImpl(this._self, this._then);

  final _OtpEditViewState _self;
  final $Res Function(_OtpEditViewState) _then;

/// Create a copy of OtpEditViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? draft = null,Object? original = freezed,Object? isLoading = null,Object? isSaving = null,Object? errors = null,Object? isSaved = null,Object? isDeleted = null,Object? errorMessageKey = freezed,}) {
  return _then(_OtpEditViewState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as OtpEditMode,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as OtpAccountDraft,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as OtpAccountDraft?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as Map<OtpEditField, String>,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of OtpEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OtpAccountDraftCopyWith<$Res> get draft {
  
  return $OtpAccountDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of OtpEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OtpAccountDraftCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $OtpAccountDraftCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}

// dart format on
