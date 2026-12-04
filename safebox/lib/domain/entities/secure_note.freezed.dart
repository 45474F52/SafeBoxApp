// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'secure_note.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SecureNote {

 String get id; String get title; Sensitive<String> get content; List<String> get tags; bool get favorite; DateTime get createdAt; DateTime get updatedAt; DateTime? get deletedAt; Map<String, int> get vectorClock;
/// Create a copy of SecureNote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SecureNoteCopyWith<SecureNote> get copyWith => _$SecureNoteCopyWithImpl<SecureNote>(this as SecureNote, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SecureNote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SecureNote&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.content, _this.content) || other.content == _this.content)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt)&&const DeepCollectionEquality().equals(other.vectorClock, _this.vectorClock));
}


@override
int get hashCode {
  final _this = this as SecureNote;
  return Object.hash(runtimeType,_this.id,_this.title,_this.content,const DeepCollectionEquality().hash(_this.tags),_this.favorite,_this.createdAt,_this.updatedAt,_this.deletedAt,const DeepCollectionEquality().hash(_this.vectorClock));
}



}

/// @nodoc
abstract mixin class $SecureNoteCopyWith<$Res>  {
  factory $SecureNoteCopyWith(SecureNote value, $Res Function(SecureNote) _then) = _$SecureNoteCopyWithImpl;
@useResult
$Res call({
 String id, String title, Sensitive<String> content, List<String> tags, bool favorite, DateTime createdAt, DateTime updatedAt, DateTime? deletedAt, Map<String, int> vectorClock
});




}
/// @nodoc
class _$SecureNoteCopyWithImpl<$Res>
    implements $SecureNoteCopyWith<$Res> {
  _$SecureNoteCopyWithImpl(this._self, this._then);

  final SecureNote _self;
  final $Res Function(SecureNote) _then;

/// Create a copy of SecureNote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? content = null,Object? tags = null,Object? favorite = null,Object? createdAt = null,Object? updatedAt = null,Object? deletedAt = freezed,Object? vectorClock = null,}) {
  return _then(SecureNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,vectorClock: null == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [SecureNote].
extension SecureNotePatterns on SecureNote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SecureNote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SecureNote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SecureNote value)  $default,){
final _that = this;
switch (_that) {
case _SecureNote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SecureNote value)?  $default,){
final _that = this;
switch (_that) {
case _SecureNote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  Sensitive<String> content,  List<String> tags,  bool favorite,  DateTime createdAt,  DateTime updatedAt,  DateTime? deletedAt,  Map<String, int> vectorClock)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SecureNote() when $default != null:
return $default(_that.id,_that.title,_that.content,_that.tags,_that.favorite,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.vectorClock);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  Sensitive<String> content,  List<String> tags,  bool favorite,  DateTime createdAt,  DateTime updatedAt,  DateTime? deletedAt,  Map<String, int> vectorClock)  $default,) {final _that = this;
switch (_that) {
case _SecureNote():
return $default(_that.id,_that.title,_that.content,_that.tags,_that.favorite,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.vectorClock);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  Sensitive<String> content,  List<String> tags,  bool favorite,  DateTime createdAt,  DateTime updatedAt,  DateTime? deletedAt,  Map<String, int> vectorClock)?  $default,) {final _that = this;
switch (_that) {
case _SecureNote() when $default != null:
return $default(_that.id,_that.title,_that.content,_that.tags,_that.favorite,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.vectorClock);case _:
  return null;

}
}

}

/// @nodoc


class _SecureNote extends SecureNote {
  const _SecureNote({required this.id, this.title = '', required this.content,  List<String> tags = const <String>[], this.favorite = false, required this.createdAt, required this.updatedAt, this.deletedAt,  Map<String, int> vectorClock = const <String, int>{}}): _tags = tags,_vectorClock = vectorClock,super._();
  

@override final  String id;
@override@JsonKey() final  String title;
@override final  Sensitive<String> content;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  bool favorite;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime? deletedAt;
 final  Map<String, int> _vectorClock;
@override@JsonKey() Map<String, int> get vectorClock {
  if (_vectorClock is EqualUnmodifiableMapView) return _vectorClock;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_vectorClock);
}


/// Create a copy of SecureNote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SecureNoteCopyWith<_SecureNote> get copyWith => __$SecureNoteCopyWithImpl<_SecureNote>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SecureNote&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.content, content) || other.content == content)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.favorite, favorite) || other.favorite == favorite)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&const DeepCollectionEquality().equals(other.vectorClock, _vectorClock));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,content,const DeepCollectionEquality().hash(_tags),favorite,createdAt,updatedAt,deletedAt,const DeepCollectionEquality().hash(_vectorClock));
}



}

/// @nodoc
abstract mixin class _$SecureNoteCopyWith<$Res> implements $SecureNoteCopyWith<$Res> {
  factory _$SecureNoteCopyWith(_SecureNote value, $Res Function(_SecureNote) _then) = __$SecureNoteCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, Sensitive<String> content, List<String> tags, bool favorite, DateTime createdAt, DateTime updatedAt, DateTime? deletedAt, Map<String, int> vectorClock
});




}
/// @nodoc
class __$SecureNoteCopyWithImpl<$Res>
    implements _$SecureNoteCopyWith<$Res> {
  __$SecureNoteCopyWithImpl(this._self, this._then);

  final _SecureNote _self;
  final $Res Function(_SecureNote) _then;

/// Create a copy of SecureNote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? content = null,Object? tags = null,Object? favorite = null,Object? createdAt = null,Object? updatedAt = null,Object? deletedAt = freezed,Object? vectorClock = null,}) {
  return _then(_SecureNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,vectorClock: null == vectorClock ? _self._vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}


}

// dart format on
