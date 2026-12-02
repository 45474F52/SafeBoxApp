// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'identities_edit_view_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IdentityDraft {

 String get firstName; String get lastName; String get middleName; String get email; String get phone; Address get address; List<IdentityDocument> get documents; Sensitive<String>? get notes; List<String> get tags; bool get favorite;
/// Create a copy of IdentityDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IdentityDraftCopyWith<IdentityDraft> get copyWith => _$IdentityDraftCopyWithImpl<IdentityDraft>(this as IdentityDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IdentityDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentityDraft&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.middleName, _this.middleName) || other.middleName == _this.middleName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.address, _this.address) || other.address == _this.address)&&const DeepCollectionEquality().equals(other.documents, _this.documents)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite));
}


@override
int get hashCode {
  final _this = this as IdentityDraft;
  return Object.hash(runtimeType,_this.firstName,_this.lastName,_this.middleName,_this.email,_this.phone,_this.address,const DeepCollectionEquality().hash(_this.documents),_this.notes,const DeepCollectionEquality().hash(_this.tags),_this.favorite);
}



}

/// @nodoc
abstract mixin class $IdentityDraftCopyWith<$Res>  {
  factory $IdentityDraftCopyWith(IdentityDraft value, $Res Function(IdentityDraft) _then) = _$IdentityDraftCopyWithImpl;
@useResult
$Res call({
 String firstName, String lastName, String middleName, String email, String phone, Address address, List<IdentityDocument> documents, Sensitive<String>? notes, List<String> tags, bool favorite
});


$AddressCopyWith<$Res> get address;

}
/// @nodoc
class _$IdentityDraftCopyWithImpl<$Res>
    implements $IdentityDraftCopyWith<$Res> {
  _$IdentityDraftCopyWithImpl(this._self, this._then);

  final IdentityDraft _self;
  final $Res Function(IdentityDraft) _then;

/// Create a copy of IdentityDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = null,Object? lastName = null,Object? middleName = null,Object? email = null,Object? phone = null,Object? address = null,Object? documents = null,Object? notes = freezed,Object? tags = null,Object? favorite = null,}) {
  return _then(IdentityDraft(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,middleName: null == middleName ? _self.middleName : middleName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as Address,documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as List<IdentityDocument>,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of IdentityDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AddressCopyWith<$Res> get address {
  
  return $AddressCopyWith<$Res>(_self.address, (value) {
    return _then(_self.copyWith(address: value));
  });
}
}


/// Adds pattern-matching-related methods to [IdentityDraft].
extension IdentityDraftPatterns on IdentityDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IdentityDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IdentityDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IdentityDraft value)  $default,){
final _that = this;
switch (_that) {
case _IdentityDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IdentityDraft value)?  $default,){
final _that = this;
switch (_that) {
case _IdentityDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String firstName,  String lastName,  String middleName,  String email,  String phone,  Address address,  List<IdentityDocument> documents,  Sensitive<String>? notes,  List<String> tags,  bool favorite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IdentityDraft() when $default != null:
return $default(_that.firstName,_that.lastName,_that.middleName,_that.email,_that.phone,_that.address,_that.documents,_that.notes,_that.tags,_that.favorite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String firstName,  String lastName,  String middleName,  String email,  String phone,  Address address,  List<IdentityDocument> documents,  Sensitive<String>? notes,  List<String> tags,  bool favorite)  $default,) {final _that = this;
switch (_that) {
case _IdentityDraft():
return $default(_that.firstName,_that.lastName,_that.middleName,_that.email,_that.phone,_that.address,_that.documents,_that.notes,_that.tags,_that.favorite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String firstName,  String lastName,  String middleName,  String email,  String phone,  Address address,  List<IdentityDocument> documents,  Sensitive<String>? notes,  List<String> tags,  bool favorite)?  $default,) {final _that = this;
switch (_that) {
case _IdentityDraft() when $default != null:
return $default(_that.firstName,_that.lastName,_that.middleName,_that.email,_that.phone,_that.address,_that.documents,_that.notes,_that.tags,_that.favorite);case _:
  return null;

}
}

}

/// @nodoc


class _IdentityDraft extends IdentityDraft {
  const _IdentityDraft({this.firstName = '', this.lastName = '', this.middleName = '', this.email = '', this.phone = '', this.address = const Address(),  List<IdentityDocument> documents = const <IdentityDocument>[], this.notes,  List<String> tags = const <String>[], this.favorite = false}): _documents = documents,_tags = tags,super._();
  

@override@JsonKey() final  String firstName;
@override@JsonKey() final  String lastName;
@override@JsonKey() final  String middleName;
@override@JsonKey() final  String email;
@override@JsonKey() final  String phone;
@override@JsonKey() final  Address address;
 final  List<IdentityDocument> _documents;
@override@JsonKey() List<IdentityDocument> get documents {
  if (_documents is EqualUnmodifiableListView) return _documents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documents);
}

@override final  Sensitive<String>? notes;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  bool favorite;

/// Create a copy of IdentityDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IdentityDraftCopyWith<_IdentityDraft> get copyWith => __$IdentityDraftCopyWithImpl<_IdentityDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IdentityDraft&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.middleName, middleName) || other.middleName == middleName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address)&&const DeepCollectionEquality().equals(other.documents, _documents)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.favorite, favorite) || other.favorite == favorite));
}


@override
int get hashCode {
    return Object.hash(runtimeType,firstName,lastName,middleName,email,phone,address,const DeepCollectionEquality().hash(_documents),notes,const DeepCollectionEquality().hash(_tags),favorite);
}



}

/// @nodoc
abstract mixin class _$IdentityDraftCopyWith<$Res> implements $IdentityDraftCopyWith<$Res> {
  factory _$IdentityDraftCopyWith(_IdentityDraft value, $Res Function(_IdentityDraft) _then) = __$IdentityDraftCopyWithImpl;
@override @useResult
$Res call({
 String firstName, String lastName, String middleName, String email, String phone, Address address, List<IdentityDocument> documents, Sensitive<String>? notes, List<String> tags, bool favorite
});


@override $AddressCopyWith<$Res> get address;

}
/// @nodoc
class __$IdentityDraftCopyWithImpl<$Res>
    implements _$IdentityDraftCopyWith<$Res> {
  __$IdentityDraftCopyWithImpl(this._self, this._then);

  final _IdentityDraft _self;
  final $Res Function(_IdentityDraft) _then;

/// Create a copy of IdentityDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = null,Object? lastName = null,Object? middleName = null,Object? email = null,Object? phone = null,Object? address = null,Object? documents = null,Object? notes = freezed,Object? tags = null,Object? favorite = null,}) {
  return _then(_IdentityDraft(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,middleName: null == middleName ? _self.middleName : middleName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as Address,documents: null == documents ? _self._documents : documents // ignore: cast_nullable_to_non_nullable
as List<IdentityDocument>,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of IdentityDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AddressCopyWith<$Res> get address {
  
  return $AddressCopyWith<$Res>(_self.address, (value) {
    return _then(_self.copyWith(address: value));
  });
}
}

/// @nodoc
mixin _$IdentitiesEditViewState {

 IdentitiesEditMode get mode; IdentityDraft get draft; IdentityDraft? get original; bool get isLoading; bool get isSaving; Map<IdentityEditField, String> get errors; bool get isSaved; bool get isDeleted; String? get errorMessageKey;
/// Create a copy of IdentitiesEditViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IdentitiesEditViewStateCopyWith<IdentitiesEditViewState> get copyWith => _$IdentitiesEditViewStateCopyWithImpl<IdentitiesEditViewState>(this as IdentitiesEditViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IdentitiesEditViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentitiesEditViewState&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.original, _this.original) || other.original == _this.original)&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.isSaving, _this.isSaving) || other.isSaving == _this.isSaving)&&const DeepCollectionEquality().equals(other.errors, _this.errors)&&(identical(other.isSaved, _this.isSaved) || other.isSaved == _this.isSaved)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.errorMessageKey, _this.errorMessageKey) || other.errorMessageKey == _this.errorMessageKey));
}


@override
int get hashCode {
  final _this = this as IdentitiesEditViewState;
  return Object.hash(runtimeType,_this.mode,_this.draft,_this.original,_this.isLoading,_this.isSaving,const DeepCollectionEquality().hash(_this.errors),_this.isSaved,_this.isDeleted,_this.errorMessageKey);
}



}

/// @nodoc
abstract mixin class $IdentitiesEditViewStateCopyWith<$Res>  {
  factory $IdentitiesEditViewStateCopyWith(IdentitiesEditViewState value, $Res Function(IdentitiesEditViewState) _then) = _$IdentitiesEditViewStateCopyWithImpl;
@useResult
$Res call({
 IdentitiesEditMode mode, IdentityDraft draft, IdentityDraft? original, bool isLoading, bool isSaving, Map<IdentityEditField, String> errors, bool isSaved, bool isDeleted, String? errorMessageKey
});


$IdentityDraftCopyWith<$Res> get draft;$IdentityDraftCopyWith<$Res>? get original;

}
/// @nodoc
class _$IdentitiesEditViewStateCopyWithImpl<$Res>
    implements $IdentitiesEditViewStateCopyWith<$Res> {
  _$IdentitiesEditViewStateCopyWithImpl(this._self, this._then);

  final IdentitiesEditViewState _self;
  final $Res Function(IdentitiesEditViewState) _then;

/// Create a copy of IdentitiesEditViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? draft = null,Object? original = freezed,Object? isLoading = null,Object? isSaving = null,Object? errors = null,Object? isSaved = null,Object? isDeleted = null,Object? errorMessageKey = freezed,}) {
  return _then(IdentitiesEditViewState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as IdentitiesEditMode,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as IdentityDraft,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as IdentityDraft?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as Map<IdentityEditField, String>,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of IdentitiesEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdentityDraftCopyWith<$Res> get draft {
  
  return $IdentityDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of IdentitiesEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdentityDraftCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $IdentityDraftCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}


/// Adds pattern-matching-related methods to [IdentitiesEditViewState].
extension IdentitiesEditViewStatePatterns on IdentitiesEditViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IdentitiesEditViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IdentitiesEditViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IdentitiesEditViewState value)  $default,){
final _that = this;
switch (_that) {
case _IdentitiesEditViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IdentitiesEditViewState value)?  $default,){
final _that = this;
switch (_that) {
case _IdentitiesEditViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( IdentitiesEditMode mode,  IdentityDraft draft,  IdentityDraft? original,  bool isLoading,  bool isSaving,  Map<IdentityEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IdentitiesEditViewState() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( IdentitiesEditMode mode,  IdentityDraft draft,  IdentityDraft? original,  bool isLoading,  bool isSaving,  Map<IdentityEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)  $default,) {final _that = this;
switch (_that) {
case _IdentitiesEditViewState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( IdentitiesEditMode mode,  IdentityDraft draft,  IdentityDraft? original,  bool isLoading,  bool isSaving,  Map<IdentityEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)?  $default,) {final _that = this;
switch (_that) {
case _IdentitiesEditViewState() when $default != null:
return $default(_that.mode,_that.draft,_that.original,_that.isLoading,_that.isSaving,_that.errors,_that.isSaved,_that.isDeleted,_that.errorMessageKey);case _:
  return null;

}
}

}

/// @nodoc


class _IdentitiesEditViewState extends IdentitiesEditViewState {
  const _IdentitiesEditViewState({this.mode = IdentitiesEditMode.create, this.draft = IdentityDraft.empty, this.original, this.isLoading = false, this.isSaving = false,  Map<IdentityEditField, String> errors = const {}, this.isSaved = false, this.isDeleted = false, this.errorMessageKey}): _errors = errors,super._();
  

@override@JsonKey() final  IdentitiesEditMode mode;
@override@JsonKey() final  IdentityDraft draft;
@override final  IdentityDraft? original;
@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isSaving;
 final  Map<IdentityEditField, String> _errors;
@override@JsonKey() Map<IdentityEditField, String> get errors {
  if (_errors is EqualUnmodifiableMapView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_errors);
}

@override@JsonKey() final  bool isSaved;
@override@JsonKey() final  bool isDeleted;
@override final  String? errorMessageKey;

/// Create a copy of IdentitiesEditViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IdentitiesEditViewStateCopyWith<_IdentitiesEditViewState> get copyWith => __$IdentitiesEditViewStateCopyWithImpl<_IdentitiesEditViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IdentitiesEditViewState&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.original, original) || other.original == original)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&const DeepCollectionEquality().equals(other.errors, _errors)&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.errorMessageKey, errorMessageKey) || other.errorMessageKey == errorMessageKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,draft,original,isLoading,isSaving,const DeepCollectionEquality().hash(_errors),isSaved,isDeleted,errorMessageKey);
}



}

/// @nodoc
abstract mixin class _$IdentitiesEditViewStateCopyWith<$Res> implements $IdentitiesEditViewStateCopyWith<$Res> {
  factory _$IdentitiesEditViewStateCopyWith(_IdentitiesEditViewState value, $Res Function(_IdentitiesEditViewState) _then) = __$IdentitiesEditViewStateCopyWithImpl;
@override @useResult
$Res call({
 IdentitiesEditMode mode, IdentityDraft draft, IdentityDraft? original, bool isLoading, bool isSaving, Map<IdentityEditField, String> errors, bool isSaved, bool isDeleted, String? errorMessageKey
});


@override $IdentityDraftCopyWith<$Res> get draft;@override $IdentityDraftCopyWith<$Res>? get original;

}
/// @nodoc
class __$IdentitiesEditViewStateCopyWithImpl<$Res>
    implements _$IdentitiesEditViewStateCopyWith<$Res> {
  __$IdentitiesEditViewStateCopyWithImpl(this._self, this._then);

  final _IdentitiesEditViewState _self;
  final $Res Function(_IdentitiesEditViewState) _then;

/// Create a copy of IdentitiesEditViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? draft = null,Object? original = freezed,Object? isLoading = null,Object? isSaving = null,Object? errors = null,Object? isSaved = null,Object? isDeleted = null,Object? errorMessageKey = freezed,}) {
  return _then(_IdentitiesEditViewState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as IdentitiesEditMode,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as IdentityDraft,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as IdentityDraft?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as Map<IdentityEditField, String>,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of IdentitiesEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdentityDraftCopyWith<$Res> get draft {
  
  return $IdentityDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of IdentitiesEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdentityDraftCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $IdentityDraftCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}

// dart format on
