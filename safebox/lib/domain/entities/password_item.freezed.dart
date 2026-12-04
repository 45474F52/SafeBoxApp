// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'password_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PasswordItem {

 String get id; String get login; Sensitive<String> get password; String get url; String get title; Sensitive<String>? get notes; Sensitive<String>? get totpSeed; List<String> get tags; bool get favorite; double get strengthScore; DateTime get createdAt; DateTime get updatedAt; DateTime? get deletedAt; Map<String, int> get vectorClock;
/// Create a copy of PasswordItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PasswordItemCopyWith<PasswordItem> get copyWith => _$PasswordItemCopyWithImpl<PasswordItem>(this as PasswordItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PasswordItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.login, _this.login) || other.login == _this.login)&&(identical(other.password, _this.password) || other.password == _this.password)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.totpSeed, _this.totpSeed) || other.totpSeed == _this.totpSeed)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite)&&(identical(other.strengthScore, _this.strengthScore) || other.strengthScore == _this.strengthScore)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt)&&const DeepCollectionEquality().equals(other.vectorClock, _this.vectorClock));
}


@override
int get hashCode {
  final _this = this as PasswordItem;
  return Object.hash(runtimeType,_this.id,_this.login,_this.password,_this.url,_this.title,_this.notes,_this.totpSeed,const DeepCollectionEquality().hash(_this.tags),_this.favorite,_this.strengthScore,_this.createdAt,_this.updatedAt,_this.deletedAt,const DeepCollectionEquality().hash(_this.vectorClock));
}



}

/// @nodoc
abstract mixin class $PasswordItemCopyWith<$Res>  {
  factory $PasswordItemCopyWith(PasswordItem value, $Res Function(PasswordItem) _then) = _$PasswordItemCopyWithImpl;
@useResult
$Res call({
 String id, String login, Sensitive<String> password, String url, String title, Sensitive<String>? notes, Sensitive<String>? totpSeed, List<String> tags, bool favorite, double strengthScore, DateTime createdAt, DateTime updatedAt, DateTime? deletedAt, Map<String, int> vectorClock
});




}
/// @nodoc
class _$PasswordItemCopyWithImpl<$Res>
    implements $PasswordItemCopyWith<$Res> {
  _$PasswordItemCopyWithImpl(this._self, this._then);

  final PasswordItem _self;
  final $Res Function(PasswordItem) _then;

/// Create a copy of PasswordItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? login = null,Object? password = null,Object? url = null,Object? title = null,Object? notes = freezed,Object? totpSeed = freezed,Object? tags = null,Object? favorite = null,Object? strengthScore = null,Object? createdAt = null,Object? updatedAt = null,Object? deletedAt = freezed,Object? vectorClock = null,}) {
  return _then(PasswordItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,login: null == login ? _self.login : login // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,totpSeed: freezed == totpSeed ? _self.totpSeed : totpSeed // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,strengthScore: null == strengthScore ? _self.strengthScore : strengthScore // ignore: cast_nullable_to_non_nullable
as double,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,vectorClock: null == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [PasswordItem].
extension PasswordItemPatterns on PasswordItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PasswordItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PasswordItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PasswordItem value)  $default,){
final _that = this;
switch (_that) {
case _PasswordItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PasswordItem value)?  $default,){
final _that = this;
switch (_that) {
case _PasswordItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String login,  Sensitive<String> password,  String url,  String title,  Sensitive<String>? notes,  Sensitive<String>? totpSeed,  List<String> tags,  bool favorite,  double strengthScore,  DateTime createdAt,  DateTime updatedAt,  DateTime? deletedAt,  Map<String, int> vectorClock)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PasswordItem() when $default != null:
return $default(_that.id,_that.login,_that.password,_that.url,_that.title,_that.notes,_that.totpSeed,_that.tags,_that.favorite,_that.strengthScore,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.vectorClock);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String login,  Sensitive<String> password,  String url,  String title,  Sensitive<String>? notes,  Sensitive<String>? totpSeed,  List<String> tags,  bool favorite,  double strengthScore,  DateTime createdAt,  DateTime updatedAt,  DateTime? deletedAt,  Map<String, int> vectorClock)  $default,) {final _that = this;
switch (_that) {
case _PasswordItem():
return $default(_that.id,_that.login,_that.password,_that.url,_that.title,_that.notes,_that.totpSeed,_that.tags,_that.favorite,_that.strengthScore,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.vectorClock);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String login,  Sensitive<String> password,  String url,  String title,  Sensitive<String>? notes,  Sensitive<String>? totpSeed,  List<String> tags,  bool favorite,  double strengthScore,  DateTime createdAt,  DateTime updatedAt,  DateTime? deletedAt,  Map<String, int> vectorClock)?  $default,) {final _that = this;
switch (_that) {
case _PasswordItem() when $default != null:
return $default(_that.id,_that.login,_that.password,_that.url,_that.title,_that.notes,_that.totpSeed,_that.tags,_that.favorite,_that.strengthScore,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.vectorClock);case _:
  return null;

}
}

}

/// @nodoc


class _PasswordItem extends PasswordItem {
  const _PasswordItem({required this.id, this.login = '', required this.password, this.url = '', this.title = '', this.notes, this.totpSeed,  List<String> tags = const <String>[], this.favorite = false, this.strengthScore = 0, required this.createdAt, required this.updatedAt, this.deletedAt,  Map<String, int> vectorClock = const <String, int>{}}): assert(strengthScore >= 0 && strengthScore <= 1),_tags = tags,_vectorClock = vectorClock,super._();
  

@override final  String id;
@override@JsonKey() final  String login;
@override final  Sensitive<String> password;
@override@JsonKey() final  String url;
@override@JsonKey() final  String title;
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
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime? deletedAt;
 final  Map<String, int> _vectorClock;
@override@JsonKey() Map<String, int> get vectorClock {
  if (_vectorClock is EqualUnmodifiableMapView) return _vectorClock;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_vectorClock);
}


/// Create a copy of PasswordItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PasswordItemCopyWith<_PasswordItem> get copyWith => __$PasswordItemCopyWithImpl<_PasswordItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PasswordItem&&(identical(other.id, id) || other.id == id)&&(identical(other.login, login) || other.login == login)&&(identical(other.password, password) || other.password == password)&&(identical(other.url, url) || other.url == url)&&(identical(other.title, title) || other.title == title)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.totpSeed, totpSeed) || other.totpSeed == totpSeed)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.favorite, favorite) || other.favorite == favorite)&&(identical(other.strengthScore, strengthScore) || other.strengthScore == strengthScore)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&const DeepCollectionEquality().equals(other.vectorClock, _vectorClock));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,login,password,url,title,notes,totpSeed,const DeepCollectionEquality().hash(_tags),favorite,strengthScore,createdAt,updatedAt,deletedAt,const DeepCollectionEquality().hash(_vectorClock));
}



}

/// @nodoc
abstract mixin class _$PasswordItemCopyWith<$Res> implements $PasswordItemCopyWith<$Res> {
  factory _$PasswordItemCopyWith(_PasswordItem value, $Res Function(_PasswordItem) _then) = __$PasswordItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String login, Sensitive<String> password, String url, String title, Sensitive<String>? notes, Sensitive<String>? totpSeed, List<String> tags, bool favorite, double strengthScore, DateTime createdAt, DateTime updatedAt, DateTime? deletedAt, Map<String, int> vectorClock
});




}
/// @nodoc
class __$PasswordItemCopyWithImpl<$Res>
    implements _$PasswordItemCopyWith<$Res> {
  __$PasswordItemCopyWithImpl(this._self, this._then);

  final _PasswordItem _self;
  final $Res Function(_PasswordItem) _then;

/// Create a copy of PasswordItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? login = null,Object? password = null,Object? url = null,Object? title = null,Object? notes = freezed,Object? totpSeed = freezed,Object? tags = null,Object? favorite = null,Object? strengthScore = null,Object? createdAt = null,Object? updatedAt = null,Object? deletedAt = freezed,Object? vectorClock = null,}) {
  return _then(_PasswordItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,login: null == login ? _self.login : login // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,totpSeed: freezed == totpSeed ? _self.totpSeed : totpSeed // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,strengthScore: null == strengthScore ? _self.strengthScore : strengthScore // ignore: cast_nullable_to_non_nullable
as double,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,vectorClock: null == vectorClock ? _self._vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}


}

// dart format on
