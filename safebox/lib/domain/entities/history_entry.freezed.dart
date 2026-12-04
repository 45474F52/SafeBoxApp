// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'history_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HistoryEntry {

 String get id; VaultEntityType get entityType; String get entityId; HistoryAction get action; String get title; Sensitive<HistorySnapshot> get snapshot; DateTime get createdAt; Sensitive<HistorySnapshot>? get previous; Map<String, int> get vectorClock; String? get conflictWinnerNodeId;
/// Create a copy of HistoryEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryEntryCopyWith<HistoryEntry> get copyWith => _$HistoryEntryCopyWithImpl<HistoryEntry>(this as HistoryEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HistoryEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.entityType, _this.entityType) || other.entityType == _this.entityType)&&(identical(other.entityId, _this.entityId) || other.entityId == _this.entityId)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.snapshot, _this.snapshot) || other.snapshot == _this.snapshot)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.previous, _this.previous) || other.previous == _this.previous)&&const DeepCollectionEquality().equals(other.vectorClock, _this.vectorClock)&&(identical(other.conflictWinnerNodeId, _this.conflictWinnerNodeId) || other.conflictWinnerNodeId == _this.conflictWinnerNodeId));
}


@override
int get hashCode {
  final _this = this as HistoryEntry;
  return Object.hash(runtimeType,_this.id,_this.entityType,_this.entityId,_this.action,_this.title,_this.snapshot,_this.createdAt,_this.previous,const DeepCollectionEquality().hash(_this.vectorClock),_this.conflictWinnerNodeId);
}



}

/// @nodoc
abstract mixin class $HistoryEntryCopyWith<$Res>  {
  factory $HistoryEntryCopyWith(HistoryEntry value, $Res Function(HistoryEntry) _then) = _$HistoryEntryCopyWithImpl;
@useResult
$Res call({
 String id, VaultEntityType entityType, String entityId, HistoryAction action, String title, Sensitive<HistorySnapshot> snapshot, DateTime createdAt, Sensitive<HistorySnapshot>? previous, Map<String, int> vectorClock, String? conflictWinnerNodeId
});




}
/// @nodoc
class _$HistoryEntryCopyWithImpl<$Res>
    implements $HistoryEntryCopyWith<$Res> {
  _$HistoryEntryCopyWithImpl(this._self, this._then);

  final HistoryEntry _self;
  final $Res Function(HistoryEntry) _then;

/// Create a copy of HistoryEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? entityType = null,Object? entityId = null,Object? action = null,Object? title = null,Object? snapshot = null,Object? createdAt = null,Object? previous = freezed,Object? vectorClock = null,Object? conflictWinnerNodeId = freezed,}) {
  return _then(HistoryEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,entityType: null == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as VaultEntityType,entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as HistoryAction,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as Sensitive<HistorySnapshot>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,previous: freezed == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as Sensitive<HistorySnapshot>?,vectorClock: null == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,conflictWinnerNodeId: freezed == conflictWinnerNodeId ? _self.conflictWinnerNodeId : conflictWinnerNodeId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HistoryEntry].
extension HistoryEntryPatterns on HistoryEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryEntry value)  $default,){
final _that = this;
switch (_that) {
case _HistoryEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryEntry value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  VaultEntityType entityType,  String entityId,  HistoryAction action,  String title,  Sensitive<HistorySnapshot> snapshot,  DateTime createdAt,  Sensitive<HistorySnapshot>? previous,  Map<String, int> vectorClock,  String? conflictWinnerNodeId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryEntry() when $default != null:
return $default(_that.id,_that.entityType,_that.entityId,_that.action,_that.title,_that.snapshot,_that.createdAt,_that.previous,_that.vectorClock,_that.conflictWinnerNodeId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  VaultEntityType entityType,  String entityId,  HistoryAction action,  String title,  Sensitive<HistorySnapshot> snapshot,  DateTime createdAt,  Sensitive<HistorySnapshot>? previous,  Map<String, int> vectorClock,  String? conflictWinnerNodeId)  $default,) {final _that = this;
switch (_that) {
case _HistoryEntry():
return $default(_that.id,_that.entityType,_that.entityId,_that.action,_that.title,_that.snapshot,_that.createdAt,_that.previous,_that.vectorClock,_that.conflictWinnerNodeId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  VaultEntityType entityType,  String entityId,  HistoryAction action,  String title,  Sensitive<HistorySnapshot> snapshot,  DateTime createdAt,  Sensitive<HistorySnapshot>? previous,  Map<String, int> vectorClock,  String? conflictWinnerNodeId)?  $default,) {final _that = this;
switch (_that) {
case _HistoryEntry() when $default != null:
return $default(_that.id,_that.entityType,_that.entityId,_that.action,_that.title,_that.snapshot,_that.createdAt,_that.previous,_that.vectorClock,_that.conflictWinnerNodeId);case _:
  return null;

}
}

}

/// @nodoc


class _HistoryEntry extends HistoryEntry {
  const _HistoryEntry({required this.id, required this.entityType, required this.entityId, required this.action, required this.title, required this.snapshot, required this.createdAt, this.previous,  Map<String, int> vectorClock = const <String, int>{}, this.conflictWinnerNodeId}): _vectorClock = vectorClock,super._();
  

@override final  String id;
@override final  VaultEntityType entityType;
@override final  String entityId;
@override final  HistoryAction action;
@override final  String title;
@override final  Sensitive<HistorySnapshot> snapshot;
@override final  DateTime createdAt;
@override final  Sensitive<HistorySnapshot>? previous;
 final  Map<String, int> _vectorClock;
@override@JsonKey() Map<String, int> get vectorClock {
  if (_vectorClock is EqualUnmodifiableMapView) return _vectorClock;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_vectorClock);
}

@override final  String? conflictWinnerNodeId;

/// Create a copy of HistoryEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryEntryCopyWith<_HistoryEntry> get copyWith => __$HistoryEntryCopyWithImpl<_HistoryEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.entityType, entityType) || other.entityType == entityType)&&(identical(other.entityId, entityId) || other.entityId == entityId)&&(identical(other.action, action) || other.action == action)&&(identical(other.title, title) || other.title == title)&&(identical(other.snapshot, snapshot) || other.snapshot == snapshot)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.previous, previous) || other.previous == previous)&&const DeepCollectionEquality().equals(other.vectorClock, _vectorClock)&&(identical(other.conflictWinnerNodeId, conflictWinnerNodeId) || other.conflictWinnerNodeId == conflictWinnerNodeId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,entityType,entityId,action,title,snapshot,createdAt,previous,const DeepCollectionEquality().hash(_vectorClock),conflictWinnerNodeId);
}



}

/// @nodoc
abstract mixin class _$HistoryEntryCopyWith<$Res> implements $HistoryEntryCopyWith<$Res> {
  factory _$HistoryEntryCopyWith(_HistoryEntry value, $Res Function(_HistoryEntry) _then) = __$HistoryEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, VaultEntityType entityType, String entityId, HistoryAction action, String title, Sensitive<HistorySnapshot> snapshot, DateTime createdAt, Sensitive<HistorySnapshot>? previous, Map<String, int> vectorClock, String? conflictWinnerNodeId
});




}
/// @nodoc
class __$HistoryEntryCopyWithImpl<$Res>
    implements _$HistoryEntryCopyWith<$Res> {
  __$HistoryEntryCopyWithImpl(this._self, this._then);

  final _HistoryEntry _self;
  final $Res Function(_HistoryEntry) _then;

/// Create a copy of HistoryEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? entityType = null,Object? entityId = null,Object? action = null,Object? title = null,Object? snapshot = null,Object? createdAt = null,Object? previous = freezed,Object? vectorClock = null,Object? conflictWinnerNodeId = freezed,}) {
  return _then(_HistoryEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,entityType: null == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as VaultEntityType,entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as HistoryAction,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as Sensitive<HistorySnapshot>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,previous: freezed == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as Sensitive<HistorySnapshot>?,vectorClock: null == vectorClock ? _self._vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,conflictWinnerNodeId: freezed == conflictWinnerNodeId ? _self.conflictWinnerNodeId : conflictWinnerNodeId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
