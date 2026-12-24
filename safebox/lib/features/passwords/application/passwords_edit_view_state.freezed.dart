// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'passwords_edit_view_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PasswordItemDraft {

 String get title; String get username; Sensitive<String> get password; String get url; Sensitive<String>? get notes; Sensitive<String>? get totpSeed; List<String> get tags; bool get favorite; double get strengthScore;
/// Create a copy of PasswordItemDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PasswordItemDraftCopyWith<PasswordItemDraft> get copyWith => _$PasswordItemDraftCopyWithImpl<PasswordItemDraft>(this as PasswordItemDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PasswordItemDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordItemDraft&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.password, _this.password) || other.password == _this.password)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.totpSeed, _this.totpSeed) || other.totpSeed == _this.totpSeed)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite)&&(identical(other.strengthScore, _this.strengthScore) || other.strengthScore == _this.strengthScore));
}


@override
int get hashCode {
  final _this = this as PasswordItemDraft;
  return Object.hash(runtimeType,_this.title,_this.username,_this.password,_this.url,_this.notes,_this.totpSeed,const DeepCollectionEquality().hash(_this.tags),_this.favorite,_this.strengthScore);
}



}

/// @nodoc
abstract mixin class $PasswordItemDraftCopyWith<$Res>  {
  factory $PasswordItemDraftCopyWith(PasswordItemDraft value, $Res Function(PasswordItemDraft) _then) = _$PasswordItemDraftCopyWithImpl;
@useResult
$Res call({
 String title, String username, Sensitive<String> password, String url, Sensitive<String>? notes, Sensitive<String>? totpSeed, List<String> tags, bool favorite, double strengthScore
});




}
/// @nodoc
class _$PasswordItemDraftCopyWithImpl<$Res>
    implements $PasswordItemDraftCopyWith<$Res> {
  _$PasswordItemDraftCopyWithImpl(this._self, this._then);

  final PasswordItemDraft _self;
  final $Res Function(PasswordItemDraft) _then;

/// Create a copy of PasswordItemDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? username = null,Object? password = null,Object? url = null,Object? notes = freezed,Object? totpSeed = freezed,Object? tags = null,Object? favorite = null,Object? strengthScore = null,}) {
  return _then(PasswordItemDraft(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,totpSeed: freezed == totpSeed ? _self.totpSeed : totpSeed // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,strengthScore: null == strengthScore ? _self.strengthScore : strengthScore // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [PasswordItemDraft].
extension PasswordItemDraftPatterns on PasswordItemDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PasswordItemDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PasswordItemDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PasswordItemDraft value)  $default,){
final _that = this;
switch (_that) {
case _PasswordItemDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PasswordItemDraft value)?  $default,){
final _that = this;
switch (_that) {
case _PasswordItemDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String username,  Sensitive<String> password,  String url,  Sensitive<String>? notes,  Sensitive<String>? totpSeed,  List<String> tags,  bool favorite,  double strengthScore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PasswordItemDraft() when $default != null:
return $default(_that.title,_that.username,_that.password,_that.url,_that.notes,_that.totpSeed,_that.tags,_that.favorite,_that.strengthScore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String username,  Sensitive<String> password,  String url,  Sensitive<String>? notes,  Sensitive<String>? totpSeed,  List<String> tags,  bool favorite,  double strengthScore)  $default,) {final _that = this;
switch (_that) {
case _PasswordItemDraft():
return $default(_that.title,_that.username,_that.password,_that.url,_that.notes,_that.totpSeed,_that.tags,_that.favorite,_that.strengthScore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String username,  Sensitive<String> password,  String url,  Sensitive<String>? notes,  Sensitive<String>? totpSeed,  List<String> tags,  bool favorite,  double strengthScore)?  $default,) {final _that = this;
switch (_that) {
case _PasswordItemDraft() when $default != null:
return $default(_that.title,_that.username,_that.password,_that.url,_that.notes,_that.totpSeed,_that.tags,_that.favorite,_that.strengthScore);case _:
  return null;

}
}

}

/// @nodoc


class _PasswordItemDraft extends PasswordItemDraft {
  const _PasswordItemDraft({this.title = '', this.username = '', required this.password, this.url = '', this.notes, this.totpSeed,  List<String> tags = const <String>[], this.favorite = false, this.strengthScore = 0.0}): _tags = tags,super._();
  

@override@JsonKey() final  String title;
@override@JsonKey() final  String username;
@override final  Sensitive<String> password;
@override@JsonKey() final  String url;
@override final  Sensitive<String>? notes;
@override final  Sensitive<String>? totpSeed;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  bool favorite;
@override@JsonKey() final  double strengthScore;

/// Create a copy of PasswordItemDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PasswordItemDraftCopyWith<_PasswordItemDraft> get copyWith => __$PasswordItemDraftCopyWithImpl<_PasswordItemDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PasswordItemDraft&&(identical(other.title, title) || other.title == title)&&(identical(other.username, username) || other.username == username)&&(identical(other.password, password) || other.password == password)&&(identical(other.url, url) || other.url == url)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.totpSeed, totpSeed) || other.totpSeed == totpSeed)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.favorite, favorite) || other.favorite == favorite)&&(identical(other.strengthScore, strengthScore) || other.strengthScore == strengthScore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,username,password,url,notes,totpSeed,const DeepCollectionEquality().hash(_tags),favorite,strengthScore);
}



}

/// @nodoc
abstract mixin class _$PasswordItemDraftCopyWith<$Res> implements $PasswordItemDraftCopyWith<$Res> {
  factory _$PasswordItemDraftCopyWith(_PasswordItemDraft value, $Res Function(_PasswordItemDraft) _then) = __$PasswordItemDraftCopyWithImpl;
@override @useResult
$Res call({
 String title, String username, Sensitive<String> password, String url, Sensitive<String>? notes, Sensitive<String>? totpSeed, List<String> tags, bool favorite, double strengthScore
});




}
/// @nodoc
class __$PasswordItemDraftCopyWithImpl<$Res>
    implements _$PasswordItemDraftCopyWith<$Res> {
  __$PasswordItemDraftCopyWithImpl(this._self, this._then);

  final _PasswordItemDraft _self;
  final $Res Function(_PasswordItemDraft) _then;

/// Create a copy of PasswordItemDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? username = null,Object? password = null,Object? url = null,Object? notes = freezed,Object? totpSeed = freezed,Object? tags = null,Object? favorite = null,Object? strengthScore = null,}) {
  return _then(_PasswordItemDraft(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,totpSeed: freezed == totpSeed ? _self.totpSeed : totpSeed // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,strengthScore: null == strengthScore ? _self.strengthScore : strengthScore // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
mixin _$PasswordsEditViewState {

 PasswordsEditMode get mode; PasswordItemDraft get draft;/// Исходный черновик (для edit) — для сравнения и isDirty.
 PasswordItemDraft? get original; bool get isLoading; bool get isSaving; Map<PasswordEditField, String> get errors;/// Флаг: сохранение успешно завершено — сигнал виджету навигировать.
 bool get isSaved;/// Флаг: удаление запланировано — сигнал виджету навигировать.
 bool get isDeleted;/// Локализованный ключ сообщения об ошибке (snackbar).
 String? get errorMessageKey;
/// Create a copy of PasswordsEditViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PasswordsEditViewStateCopyWith<PasswordsEditViewState> get copyWith => _$PasswordsEditViewStateCopyWithImpl<PasswordsEditViewState>(this as PasswordsEditViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PasswordsEditViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordsEditViewState&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.original, _this.original) || other.original == _this.original)&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.isSaving, _this.isSaving) || other.isSaving == _this.isSaving)&&const DeepCollectionEquality().equals(other.errors, _this.errors)&&(identical(other.isSaved, _this.isSaved) || other.isSaved == _this.isSaved)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.errorMessageKey, _this.errorMessageKey) || other.errorMessageKey == _this.errorMessageKey));
}


@override
int get hashCode {
  final _this = this as PasswordsEditViewState;
  return Object.hash(runtimeType,_this.mode,_this.draft,_this.original,_this.isLoading,_this.isSaving,const DeepCollectionEquality().hash(_this.errors),_this.isSaved,_this.isDeleted,_this.errorMessageKey);
}



}

/// @nodoc
abstract mixin class $PasswordsEditViewStateCopyWith<$Res>  {
  factory $PasswordsEditViewStateCopyWith(PasswordsEditViewState value, $Res Function(PasswordsEditViewState) _then) = _$PasswordsEditViewStateCopyWithImpl;
@useResult
$Res call({
 PasswordsEditMode mode, PasswordItemDraft draft, PasswordItemDraft? original, bool isLoading, bool isSaving, Map<PasswordEditField, String> errors, bool isSaved, bool isDeleted, String? errorMessageKey
});


$PasswordItemDraftCopyWith<$Res> get draft;$PasswordItemDraftCopyWith<$Res>? get original;

}
/// @nodoc
class _$PasswordsEditViewStateCopyWithImpl<$Res>
    implements $PasswordsEditViewStateCopyWith<$Res> {
  _$PasswordsEditViewStateCopyWithImpl(this._self, this._then);

  final PasswordsEditViewState _self;
  final $Res Function(PasswordsEditViewState) _then;

/// Create a copy of PasswordsEditViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? draft = null,Object? original = freezed,Object? isLoading = null,Object? isSaving = null,Object? errors = null,Object? isSaved = null,Object? isDeleted = null,Object? errorMessageKey = freezed,}) {
  return _then(PasswordsEditViewState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PasswordsEditMode,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as PasswordItemDraft,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as PasswordItemDraft?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as Map<PasswordEditField, String>,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PasswordsEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PasswordItemDraftCopyWith<$Res> get draft {
  
  return $PasswordItemDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of PasswordsEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PasswordItemDraftCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $PasswordItemDraftCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}


/// Adds pattern-matching-related methods to [PasswordsEditViewState].
extension PasswordsEditViewStatePatterns on PasswordsEditViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PasswordsEditViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PasswordsEditViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PasswordsEditViewState value)  $default,){
final _that = this;
switch (_that) {
case _PasswordsEditViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PasswordsEditViewState value)?  $default,){
final _that = this;
switch (_that) {
case _PasswordsEditViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PasswordsEditMode mode,  PasswordItemDraft draft,  PasswordItemDraft? original,  bool isLoading,  bool isSaving,  Map<PasswordEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PasswordsEditViewState() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PasswordsEditMode mode,  PasswordItemDraft draft,  PasswordItemDraft? original,  bool isLoading,  bool isSaving,  Map<PasswordEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)  $default,) {final _that = this;
switch (_that) {
case _PasswordsEditViewState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PasswordsEditMode mode,  PasswordItemDraft draft,  PasswordItemDraft? original,  bool isLoading,  bool isSaving,  Map<PasswordEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)?  $default,) {final _that = this;
switch (_that) {
case _PasswordsEditViewState() when $default != null:
return $default(_that.mode,_that.draft,_that.original,_that.isLoading,_that.isSaving,_that.errors,_that.isSaved,_that.isDeleted,_that.errorMessageKey);case _:
  return null;

}
}

}

/// @nodoc


class _PasswordsEditViewState extends PasswordsEditViewState {
  const _PasswordsEditViewState({this.mode = PasswordsEditMode.create, this.draft = PasswordItemDraft.empty, this.original, this.isLoading = false, this.isSaving = false,  Map<PasswordEditField, String> errors = const {}, this.isSaved = false, this.isDeleted = false, this.errorMessageKey}): _errors = errors,super._();
  

@override@JsonKey() final  PasswordsEditMode mode;
@override@JsonKey() final  PasswordItemDraft draft;
/// Исходный черновик (для edit) — для сравнения и isDirty.
@override final  PasswordItemDraft? original;
@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isSaving;
 final  Map<PasswordEditField, String> _errors;
@override@JsonKey() Map<PasswordEditField, String> get errors {
  if (_errors is EqualUnmodifiableMapView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_errors);
}

/// Флаг: сохранение успешно завершено — сигнал виджету навигировать.
@override@JsonKey() final  bool isSaved;
/// Флаг: удаление запланировано — сигнал виджету навигировать.
@override@JsonKey() final  bool isDeleted;
/// Локализованный ключ сообщения об ошибке (snackbar).
@override final  String? errorMessageKey;

/// Create a copy of PasswordsEditViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PasswordsEditViewStateCopyWith<_PasswordsEditViewState> get copyWith => __$PasswordsEditViewStateCopyWithImpl<_PasswordsEditViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PasswordsEditViewState&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.original, original) || other.original == original)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&const DeepCollectionEquality().equals(other.errors, _errors)&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.errorMessageKey, errorMessageKey) || other.errorMessageKey == errorMessageKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,draft,original,isLoading,isSaving,const DeepCollectionEquality().hash(_errors),isSaved,isDeleted,errorMessageKey);
}



}

/// @nodoc
abstract mixin class _$PasswordsEditViewStateCopyWith<$Res> implements $PasswordsEditViewStateCopyWith<$Res> {
  factory _$PasswordsEditViewStateCopyWith(_PasswordsEditViewState value, $Res Function(_PasswordsEditViewState) _then) = __$PasswordsEditViewStateCopyWithImpl;
@override @useResult
$Res call({
 PasswordsEditMode mode, PasswordItemDraft draft, PasswordItemDraft? original, bool isLoading, bool isSaving, Map<PasswordEditField, String> errors, bool isSaved, bool isDeleted, String? errorMessageKey
});


@override $PasswordItemDraftCopyWith<$Res> get draft;@override $PasswordItemDraftCopyWith<$Res>? get original;

}
/// @nodoc
class __$PasswordsEditViewStateCopyWithImpl<$Res>
    implements _$PasswordsEditViewStateCopyWith<$Res> {
  __$PasswordsEditViewStateCopyWithImpl(this._self, this._then);

  final _PasswordsEditViewState _self;
  final $Res Function(_PasswordsEditViewState) _then;

/// Create a copy of PasswordsEditViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? draft = null,Object? original = freezed,Object? isLoading = null,Object? isSaving = null,Object? errors = null,Object? isSaved = null,Object? isDeleted = null,Object? errorMessageKey = freezed,}) {
  return _then(_PasswordsEditViewState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PasswordsEditMode,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as PasswordItemDraft,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as PasswordItemDraft?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as Map<PasswordEditField, String>,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PasswordsEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PasswordItemDraftCopyWith<$Res> get draft {
  
  return $PasswordItemDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of PasswordsEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PasswordItemDraftCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $PasswordItemDraftCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}

// dart format on
