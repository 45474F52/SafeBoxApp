// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notes_edit_view_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SecureNoteDraft {

 String get title; Sensitive<String> get content; List<String> get tags; bool get favorite;
/// Create a copy of SecureNoteDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SecureNoteDraftCopyWith<SecureNoteDraft> get copyWith => _$SecureNoteDraftCopyWithImpl<SecureNoteDraft>(this as SecureNoteDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SecureNoteDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SecureNoteDraft&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.content, _this.content) || other.content == _this.content)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite));
}


@override
int get hashCode {
  final _this = this as SecureNoteDraft;
  return Object.hash(runtimeType,_this.title,_this.content,const DeepCollectionEquality().hash(_this.tags),_this.favorite);
}



}

/// @nodoc
abstract mixin class $SecureNoteDraftCopyWith<$Res>  {
  factory $SecureNoteDraftCopyWith(SecureNoteDraft value, $Res Function(SecureNoteDraft) _then) = _$SecureNoteDraftCopyWithImpl;
@useResult
$Res call({
 String title, Sensitive<String> content, List<String> tags, bool favorite
});




}
/// @nodoc
class _$SecureNoteDraftCopyWithImpl<$Res>
    implements $SecureNoteDraftCopyWith<$Res> {
  _$SecureNoteDraftCopyWithImpl(this._self, this._then);

  final SecureNoteDraft _self;
  final $Res Function(SecureNoteDraft) _then;

/// Create a copy of SecureNoteDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? content = null,Object? tags = null,Object? favorite = null,}) {
  return _then(SecureNoteDraft(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SecureNoteDraft].
extension SecureNoteDraftPatterns on SecureNoteDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SecureNoteDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SecureNoteDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SecureNoteDraft value)  $default,){
final _that = this;
switch (_that) {
case _SecureNoteDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SecureNoteDraft value)?  $default,){
final _that = this;
switch (_that) {
case _SecureNoteDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  Sensitive<String> content,  List<String> tags,  bool favorite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SecureNoteDraft() when $default != null:
return $default(_that.title,_that.content,_that.tags,_that.favorite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  Sensitive<String> content,  List<String> tags,  bool favorite)  $default,) {final _that = this;
switch (_that) {
case _SecureNoteDraft():
return $default(_that.title,_that.content,_that.tags,_that.favorite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  Sensitive<String> content,  List<String> tags,  bool favorite)?  $default,) {final _that = this;
switch (_that) {
case _SecureNoteDraft() when $default != null:
return $default(_that.title,_that.content,_that.tags,_that.favorite);case _:
  return null;

}
}

}

/// @nodoc


class _SecureNoteDraft extends SecureNoteDraft {
  const _SecureNoteDraft({this.title = '', required this.content,  List<String> tags = const <String>[], this.favorite = false}): _tags = tags,super._();
  

@override@JsonKey() final  String title;
@override final  Sensitive<String> content;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  bool favorite;

/// Create a copy of SecureNoteDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SecureNoteDraftCopyWith<_SecureNoteDraft> get copyWith => __$SecureNoteDraftCopyWithImpl<_SecureNoteDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SecureNoteDraft&&(identical(other.title, title) || other.title == title)&&(identical(other.content, content) || other.content == content)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.favorite, favorite) || other.favorite == favorite));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,content,const DeepCollectionEquality().hash(_tags),favorite);
}



}

/// @nodoc
abstract mixin class _$SecureNoteDraftCopyWith<$Res> implements $SecureNoteDraftCopyWith<$Res> {
  factory _$SecureNoteDraftCopyWith(_SecureNoteDraft value, $Res Function(_SecureNoteDraft) _then) = __$SecureNoteDraftCopyWithImpl;
@override @useResult
$Res call({
 String title, Sensitive<String> content, List<String> tags, bool favorite
});




}
/// @nodoc
class __$SecureNoteDraftCopyWithImpl<$Res>
    implements _$SecureNoteDraftCopyWith<$Res> {
  __$SecureNoteDraftCopyWithImpl(this._self, this._then);

  final _SecureNoteDraft _self;
  final $Res Function(_SecureNoteDraft) _then;

/// Create a copy of SecureNoteDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? content = null,Object? tags = null,Object? favorite = null,}) {
  return _then(_SecureNoteDraft(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$NotesEditViewState {

 NotesEditMode get mode; SecureNoteDraft get draft; SecureNoteDraft? get original; bool get isLoading; bool get isSaving; Map<NoteEditField, String> get errors; bool get isSaved; bool get isDeleted; String? get errorMessageKey;
/// Create a copy of NotesEditViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotesEditViewStateCopyWith<NotesEditViewState> get copyWith => _$NotesEditViewStateCopyWithImpl<NotesEditViewState>(this as NotesEditViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotesEditViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotesEditViewState&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.original, _this.original) || other.original == _this.original)&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.isSaving, _this.isSaving) || other.isSaving == _this.isSaving)&&const DeepCollectionEquality().equals(other.errors, _this.errors)&&(identical(other.isSaved, _this.isSaved) || other.isSaved == _this.isSaved)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.errorMessageKey, _this.errorMessageKey) || other.errorMessageKey == _this.errorMessageKey));
}


@override
int get hashCode {
  final _this = this as NotesEditViewState;
  return Object.hash(runtimeType,_this.mode,_this.draft,_this.original,_this.isLoading,_this.isSaving,const DeepCollectionEquality().hash(_this.errors),_this.isSaved,_this.isDeleted,_this.errorMessageKey);
}



}

/// @nodoc
abstract mixin class $NotesEditViewStateCopyWith<$Res>  {
  factory $NotesEditViewStateCopyWith(NotesEditViewState value, $Res Function(NotesEditViewState) _then) = _$NotesEditViewStateCopyWithImpl;
@useResult
$Res call({
 NotesEditMode mode, SecureNoteDraft draft, SecureNoteDraft? original, bool isLoading, bool isSaving, Map<NoteEditField, String> errors, bool isSaved, bool isDeleted, String? errorMessageKey
});


$SecureNoteDraftCopyWith<$Res> get draft;$SecureNoteDraftCopyWith<$Res>? get original;

}
/// @nodoc
class _$NotesEditViewStateCopyWithImpl<$Res>
    implements $NotesEditViewStateCopyWith<$Res> {
  _$NotesEditViewStateCopyWithImpl(this._self, this._then);

  final NotesEditViewState _self;
  final $Res Function(NotesEditViewState) _then;

/// Create a copy of NotesEditViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? draft = null,Object? original = freezed,Object? isLoading = null,Object? isSaving = null,Object? errors = null,Object? isSaved = null,Object? isDeleted = null,Object? errorMessageKey = freezed,}) {
  return _then(NotesEditViewState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as NotesEditMode,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as SecureNoteDraft,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as SecureNoteDraft?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as Map<NoteEditField, String>,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of NotesEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SecureNoteDraftCopyWith<$Res> get draft {
  
  return $SecureNoteDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of NotesEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SecureNoteDraftCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $SecureNoteDraftCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}


/// Adds pattern-matching-related methods to [NotesEditViewState].
extension NotesEditViewStatePatterns on NotesEditViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotesEditViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotesEditViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotesEditViewState value)  $default,){
final _that = this;
switch (_that) {
case _NotesEditViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotesEditViewState value)?  $default,){
final _that = this;
switch (_that) {
case _NotesEditViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NotesEditMode mode,  SecureNoteDraft draft,  SecureNoteDraft? original,  bool isLoading,  bool isSaving,  Map<NoteEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotesEditViewState() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NotesEditMode mode,  SecureNoteDraft draft,  SecureNoteDraft? original,  bool isLoading,  bool isSaving,  Map<NoteEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)  $default,) {final _that = this;
switch (_that) {
case _NotesEditViewState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NotesEditMode mode,  SecureNoteDraft draft,  SecureNoteDraft? original,  bool isLoading,  bool isSaving,  Map<NoteEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)?  $default,) {final _that = this;
switch (_that) {
case _NotesEditViewState() when $default != null:
return $default(_that.mode,_that.draft,_that.original,_that.isLoading,_that.isSaving,_that.errors,_that.isSaved,_that.isDeleted,_that.errorMessageKey);case _:
  return null;

}
}

}

/// @nodoc


class _NotesEditViewState extends NotesEditViewState {
  const _NotesEditViewState({this.mode = NotesEditMode.create, this.draft = SecureNoteDraft.empty, this.original, this.isLoading = false, this.isSaving = false,  Map<NoteEditField, String> errors = const {}, this.isSaved = false, this.isDeleted = false, this.errorMessageKey}): _errors = errors,super._();
  

@override@JsonKey() final  NotesEditMode mode;
@override@JsonKey() final  SecureNoteDraft draft;
@override final  SecureNoteDraft? original;
@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isSaving;
 final  Map<NoteEditField, String> _errors;
@override@JsonKey() Map<NoteEditField, String> get errors {
  if (_errors is EqualUnmodifiableMapView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_errors);
}

@override@JsonKey() final  bool isSaved;
@override@JsonKey() final  bool isDeleted;
@override final  String? errorMessageKey;

/// Create a copy of NotesEditViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotesEditViewStateCopyWith<_NotesEditViewState> get copyWith => __$NotesEditViewStateCopyWithImpl<_NotesEditViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotesEditViewState&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.original, original) || other.original == original)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&const DeepCollectionEquality().equals(other.errors, _errors)&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.errorMessageKey, errorMessageKey) || other.errorMessageKey == errorMessageKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,draft,original,isLoading,isSaving,const DeepCollectionEquality().hash(_errors),isSaved,isDeleted,errorMessageKey);
}



}

/// @nodoc
abstract mixin class _$NotesEditViewStateCopyWith<$Res> implements $NotesEditViewStateCopyWith<$Res> {
  factory _$NotesEditViewStateCopyWith(_NotesEditViewState value, $Res Function(_NotesEditViewState) _then) = __$NotesEditViewStateCopyWithImpl;
@override @useResult
$Res call({
 NotesEditMode mode, SecureNoteDraft draft, SecureNoteDraft? original, bool isLoading, bool isSaving, Map<NoteEditField, String> errors, bool isSaved, bool isDeleted, String? errorMessageKey
});


@override $SecureNoteDraftCopyWith<$Res> get draft;@override $SecureNoteDraftCopyWith<$Res>? get original;

}
/// @nodoc
class __$NotesEditViewStateCopyWithImpl<$Res>
    implements _$NotesEditViewStateCopyWith<$Res> {
  __$NotesEditViewStateCopyWithImpl(this._self, this._then);

  final _NotesEditViewState _self;
  final $Res Function(_NotesEditViewState) _then;

/// Create a copy of NotesEditViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? draft = null,Object? original = freezed,Object? isLoading = null,Object? isSaving = null,Object? errors = null,Object? isSaved = null,Object? isDeleted = null,Object? errorMessageKey = freezed,}) {
  return _then(_NotesEditViewState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as NotesEditMode,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as SecureNoteDraft,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as SecureNoteDraft?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as Map<NoteEditField, String>,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of NotesEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SecureNoteDraftCopyWith<$Res> get draft {
  
  return $SecureNoteDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of NotesEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SecureNoteDraftCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $SecureNoteDraftCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}

// dart format on
