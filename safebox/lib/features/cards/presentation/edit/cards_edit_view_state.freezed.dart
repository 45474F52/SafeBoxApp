// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cards_edit_view_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BankCardDraft {

 Sensitive<String> get number; String get expiry; Sensitive<String>? get cvv; String get holderName; String get bank; Sensitive<String>? get notes; List<String> get tags; bool get favorite;
/// Create a copy of BankCardDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BankCardDraftCopyWith<BankCardDraft> get copyWith => _$BankCardDraftCopyWithImpl<BankCardDraft>(this as BankCardDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BankCardDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BankCardDraft&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.expiry, _this.expiry) || other.expiry == _this.expiry)&&(identical(other.cvv, _this.cvv) || other.cvv == _this.cvv)&&(identical(other.holderName, _this.holderName) || other.holderName == _this.holderName)&&(identical(other.bank, _this.bank) || other.bank == _this.bank)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite));
}


@override
int get hashCode {
  final _this = this as BankCardDraft;
  return Object.hash(runtimeType,_this.number,_this.expiry,_this.cvv,_this.holderName,_this.bank,_this.notes,const DeepCollectionEquality().hash(_this.tags),_this.favorite);
}



}

/// @nodoc
abstract mixin class $BankCardDraftCopyWith<$Res>  {
  factory $BankCardDraftCopyWith(BankCardDraft value, $Res Function(BankCardDraft) _then) = _$BankCardDraftCopyWithImpl;
@useResult
$Res call({
 Sensitive<String> number, String expiry, Sensitive<String>? cvv, String holderName, String bank, Sensitive<String>? notes, List<String> tags, bool favorite
});




}
/// @nodoc
class _$BankCardDraftCopyWithImpl<$Res>
    implements $BankCardDraftCopyWith<$Res> {
  _$BankCardDraftCopyWithImpl(this._self, this._then);

  final BankCardDraft _self;
  final $Res Function(BankCardDraft) _then;

/// Create a copy of BankCardDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? number = null,Object? expiry = null,Object? cvv = freezed,Object? holderName = null,Object? bank = null,Object? notes = freezed,Object? tags = null,Object? favorite = null,}) {
  return _then(BankCardDraft(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,expiry: null == expiry ? _self.expiry : expiry // ignore: cast_nullable_to_non_nullable
as String,cvv: freezed == cvv ? _self.cvv : cvv // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,holderName: null == holderName ? _self.holderName : holderName // ignore: cast_nullable_to_non_nullable
as String,bank: null == bank ? _self.bank : bank // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BankCardDraft].
extension BankCardDraftPatterns on BankCardDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BankCardDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BankCardDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BankCardDraft value)  $default,){
final _that = this;
switch (_that) {
case _BankCardDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BankCardDraft value)?  $default,){
final _that = this;
switch (_that) {
case _BankCardDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Sensitive<String> number,  String expiry,  Sensitive<String>? cvv,  String holderName,  String bank,  Sensitive<String>? notes,  List<String> tags,  bool favorite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BankCardDraft() when $default != null:
return $default(_that.number,_that.expiry,_that.cvv,_that.holderName,_that.bank,_that.notes,_that.tags,_that.favorite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Sensitive<String> number,  String expiry,  Sensitive<String>? cvv,  String holderName,  String bank,  Sensitive<String>? notes,  List<String> tags,  bool favorite)  $default,) {final _that = this;
switch (_that) {
case _BankCardDraft():
return $default(_that.number,_that.expiry,_that.cvv,_that.holderName,_that.bank,_that.notes,_that.tags,_that.favorite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Sensitive<String> number,  String expiry,  Sensitive<String>? cvv,  String holderName,  String bank,  Sensitive<String>? notes,  List<String> tags,  bool favorite)?  $default,) {final _that = this;
switch (_that) {
case _BankCardDraft() when $default != null:
return $default(_that.number,_that.expiry,_that.cvv,_that.holderName,_that.bank,_that.notes,_that.tags,_that.favorite);case _:
  return null;

}
}

}

/// @nodoc


class _BankCardDraft extends BankCardDraft {
  const _BankCardDraft({required this.number, this.expiry = '', this.cvv, this.holderName = '', this.bank = '', this.notes,  List<String> tags = const <String>[], this.favorite = false}): _tags = tags,super._();
  

@override final  Sensitive<String> number;
@override@JsonKey() final  String expiry;
@override final  Sensitive<String>? cvv;
@override@JsonKey() final  String holderName;
@override@JsonKey() final  String bank;
@override final  Sensitive<String>? notes;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  bool favorite;

/// Create a copy of BankCardDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BankCardDraftCopyWith<_BankCardDraft> get copyWith => __$BankCardDraftCopyWithImpl<_BankCardDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BankCardDraft&&(identical(other.number, number) || other.number == number)&&(identical(other.expiry, expiry) || other.expiry == expiry)&&(identical(other.cvv, cvv) || other.cvv == cvv)&&(identical(other.holderName, holderName) || other.holderName == holderName)&&(identical(other.bank, bank) || other.bank == bank)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.favorite, favorite) || other.favorite == favorite));
}


@override
int get hashCode {
    return Object.hash(runtimeType,number,expiry,cvv,holderName,bank,notes,const DeepCollectionEquality().hash(_tags),favorite);
}



}

/// @nodoc
abstract mixin class _$BankCardDraftCopyWith<$Res> implements $BankCardDraftCopyWith<$Res> {
  factory _$BankCardDraftCopyWith(_BankCardDraft value, $Res Function(_BankCardDraft) _then) = __$BankCardDraftCopyWithImpl;
@override @useResult
$Res call({
 Sensitive<String> number, String expiry, Sensitive<String>? cvv, String holderName, String bank, Sensitive<String>? notes, List<String> tags, bool favorite
});




}
/// @nodoc
class __$BankCardDraftCopyWithImpl<$Res>
    implements _$BankCardDraftCopyWith<$Res> {
  __$BankCardDraftCopyWithImpl(this._self, this._then);

  final _BankCardDraft _self;
  final $Res Function(_BankCardDraft) _then;

/// Create a copy of BankCardDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? number = null,Object? expiry = null,Object? cvv = freezed,Object? holderName = null,Object? bank = null,Object? notes = freezed,Object? tags = null,Object? favorite = null,}) {
  return _then(_BankCardDraft(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,expiry: null == expiry ? _self.expiry : expiry // ignore: cast_nullable_to_non_nullable
as String,cvv: freezed == cvv ? _self.cvv : cvv // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,holderName: null == holderName ? _self.holderName : holderName // ignore: cast_nullable_to_non_nullable
as String,bank: null == bank ? _self.bank : bank // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$CardsEditViewState {

 CardsEditMode get mode; BankCardDraft get draft; BankCardDraft? get original; bool get isLoading; bool get isSaving; Map<CardEditField, String> get errors; bool get isSaved; bool get isDeleted; String? get errorMessageKey;
/// Create a copy of CardsEditViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CardsEditViewStateCopyWith<CardsEditViewState> get copyWith => _$CardsEditViewStateCopyWithImpl<CardsEditViewState>(this as CardsEditViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CardsEditViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CardsEditViewState&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.original, _this.original) || other.original == _this.original)&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.isSaving, _this.isSaving) || other.isSaving == _this.isSaving)&&const DeepCollectionEquality().equals(other.errors, _this.errors)&&(identical(other.isSaved, _this.isSaved) || other.isSaved == _this.isSaved)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.errorMessageKey, _this.errorMessageKey) || other.errorMessageKey == _this.errorMessageKey));
}


@override
int get hashCode {
  final _this = this as CardsEditViewState;
  return Object.hash(runtimeType,_this.mode,_this.draft,_this.original,_this.isLoading,_this.isSaving,const DeepCollectionEquality().hash(_this.errors),_this.isSaved,_this.isDeleted,_this.errorMessageKey);
}



}

/// @nodoc
abstract mixin class $CardsEditViewStateCopyWith<$Res>  {
  factory $CardsEditViewStateCopyWith(CardsEditViewState value, $Res Function(CardsEditViewState) _then) = _$CardsEditViewStateCopyWithImpl;
@useResult
$Res call({
 CardsEditMode mode, BankCardDraft draft, BankCardDraft? original, bool isLoading, bool isSaving, Map<CardEditField, String> errors, bool isSaved, bool isDeleted, String? errorMessageKey
});


$BankCardDraftCopyWith<$Res> get draft;$BankCardDraftCopyWith<$Res>? get original;

}
/// @nodoc
class _$CardsEditViewStateCopyWithImpl<$Res>
    implements $CardsEditViewStateCopyWith<$Res> {
  _$CardsEditViewStateCopyWithImpl(this._self, this._then);

  final CardsEditViewState _self;
  final $Res Function(CardsEditViewState) _then;

/// Create a copy of CardsEditViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? draft = null,Object? original = freezed,Object? isLoading = null,Object? isSaving = null,Object? errors = null,Object? isSaved = null,Object? isDeleted = null,Object? errorMessageKey = freezed,}) {
  return _then(CardsEditViewState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as CardsEditMode,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as BankCardDraft,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as BankCardDraft?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as Map<CardEditField, String>,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of CardsEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankCardDraftCopyWith<$Res> get draft {
  
  return $BankCardDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of CardsEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankCardDraftCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $BankCardDraftCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}


/// Adds pattern-matching-related methods to [CardsEditViewState].
extension CardsEditViewStatePatterns on CardsEditViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CardsEditViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CardsEditViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CardsEditViewState value)  $default,){
final _that = this;
switch (_that) {
case _CardsEditViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CardsEditViewState value)?  $default,){
final _that = this;
switch (_that) {
case _CardsEditViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CardsEditMode mode,  BankCardDraft draft,  BankCardDraft? original,  bool isLoading,  bool isSaving,  Map<CardEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CardsEditViewState() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CardsEditMode mode,  BankCardDraft draft,  BankCardDraft? original,  bool isLoading,  bool isSaving,  Map<CardEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)  $default,) {final _that = this;
switch (_that) {
case _CardsEditViewState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CardsEditMode mode,  BankCardDraft draft,  BankCardDraft? original,  bool isLoading,  bool isSaving,  Map<CardEditField, String> errors,  bool isSaved,  bool isDeleted,  String? errorMessageKey)?  $default,) {final _that = this;
switch (_that) {
case _CardsEditViewState() when $default != null:
return $default(_that.mode,_that.draft,_that.original,_that.isLoading,_that.isSaving,_that.errors,_that.isSaved,_that.isDeleted,_that.errorMessageKey);case _:
  return null;

}
}

}

/// @nodoc


class _CardsEditViewState extends CardsEditViewState {
  const _CardsEditViewState({this.mode = CardsEditMode.create, this.draft = BankCardDraft.empty, this.original, this.isLoading = false, this.isSaving = false,  Map<CardEditField, String> errors = const {}, this.isSaved = false, this.isDeleted = false, this.errorMessageKey}): _errors = errors,super._();
  

@override@JsonKey() final  CardsEditMode mode;
@override@JsonKey() final  BankCardDraft draft;
@override final  BankCardDraft? original;
@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isSaving;
 final  Map<CardEditField, String> _errors;
@override@JsonKey() Map<CardEditField, String> get errors {
  if (_errors is EqualUnmodifiableMapView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_errors);
}

@override@JsonKey() final  bool isSaved;
@override@JsonKey() final  bool isDeleted;
@override final  String? errorMessageKey;

/// Create a copy of CardsEditViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CardsEditViewStateCopyWith<_CardsEditViewState> get copyWith => __$CardsEditViewStateCopyWithImpl<_CardsEditViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CardsEditViewState&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.original, original) || other.original == original)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&const DeepCollectionEquality().equals(other.errors, _errors)&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.errorMessageKey, errorMessageKey) || other.errorMessageKey == errorMessageKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,draft,original,isLoading,isSaving,const DeepCollectionEquality().hash(_errors),isSaved,isDeleted,errorMessageKey);
}



}

/// @nodoc
abstract mixin class _$CardsEditViewStateCopyWith<$Res> implements $CardsEditViewStateCopyWith<$Res> {
  factory _$CardsEditViewStateCopyWith(_CardsEditViewState value, $Res Function(_CardsEditViewState) _then) = __$CardsEditViewStateCopyWithImpl;
@override @useResult
$Res call({
 CardsEditMode mode, BankCardDraft draft, BankCardDraft? original, bool isLoading, bool isSaving, Map<CardEditField, String> errors, bool isSaved, bool isDeleted, String? errorMessageKey
});


@override $BankCardDraftCopyWith<$Res> get draft;@override $BankCardDraftCopyWith<$Res>? get original;

}
/// @nodoc
class __$CardsEditViewStateCopyWithImpl<$Res>
    implements _$CardsEditViewStateCopyWith<$Res> {
  __$CardsEditViewStateCopyWithImpl(this._self, this._then);

  final _CardsEditViewState _self;
  final $Res Function(_CardsEditViewState) _then;

/// Create a copy of CardsEditViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? draft = null,Object? original = freezed,Object? isLoading = null,Object? isSaving = null,Object? errors = null,Object? isSaved = null,Object? isDeleted = null,Object? errorMessageKey = freezed,}) {
  return _then(_CardsEditViewState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as CardsEditMode,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as BankCardDraft,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as BankCardDraft?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as Map<CardEditField, String>,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,errorMessageKey: freezed == errorMessageKey ? _self.errorMessageKey : errorMessageKey // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of CardsEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankCardDraftCopyWith<$Res> get draft {
  
  return $BankCardDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of CardsEditViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankCardDraftCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $BankCardDraftCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}

// dart format on
