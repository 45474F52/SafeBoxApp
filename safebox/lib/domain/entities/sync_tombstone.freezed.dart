// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_tombstone.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncTombstone {

 String get entityId; VaultEntityType get entityType; Map<String, int> get vectorClock; DateTime get deletedAt; SyncChangeKind get kind;
/// Create a copy of SyncTombstone
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncTombstoneCopyWith<SyncTombstone> get copyWith => _$SyncTombstoneCopyWithImpl<SyncTombstone>(this as SyncTombstone, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SyncTombstone;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncTombstone&&(identical(other.entityId, _this.entityId) || other.entityId == _this.entityId)&&(identical(other.entityType, _this.entityType) || other.entityType == _this.entityType)&&const DeepCollectionEquality().equals(other.vectorClock, _this.vectorClock)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt)&&(identical(other.kind, _this.kind) || other.kind == _this.kind));
}


@override
int get hashCode {
  final _this = this as SyncTombstone;
  return Object.hash(runtimeType,_this.entityId,_this.entityType,const DeepCollectionEquality().hash(_this.vectorClock),_this.deletedAt,_this.kind);
}

@override
String toString() {
  final _this = this as SyncTombstone;
  return 'SyncTombstone(entityId: ${_this.entityId}, entityType: ${_this.entityType}, vectorClock: ${_this.vectorClock}, deletedAt: ${_this.deletedAt}, kind: ${_this.kind})';
}


}

/// @nodoc
abstract mixin class $SyncTombstoneCopyWith<$Res>  {
  factory $SyncTombstoneCopyWith(SyncTombstone value, $Res Function(SyncTombstone) _then) = _$SyncTombstoneCopyWithImpl;
@useResult
$Res call({
 String entityId, VaultEntityType entityType, Map<String, int> vectorClock, DateTime deletedAt, SyncChangeKind kind
});




}
/// @nodoc
class _$SyncTombstoneCopyWithImpl<$Res>
    implements $SyncTombstoneCopyWith<$Res> {
  _$SyncTombstoneCopyWithImpl(this._self, this._then);

  final SyncTombstone _self;
  final $Res Function(SyncTombstone) _then;

/// Create a copy of SyncTombstone
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entityId = null,Object? entityType = null,Object? vectorClock = null,Object? deletedAt = null,Object? kind = null,}) {
  return _then(SyncTombstone(
entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,entityType: null == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as VaultEntityType,vectorClock: null == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,deletedAt: null == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SyncChangeKind,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncTombstone].
extension SyncTombstonePatterns on SyncTombstone {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncTombstone value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncTombstone() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncTombstone value)  $default,){
final _that = this;
switch (_that) {
case _SyncTombstone():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncTombstone value)?  $default,){
final _that = this;
switch (_that) {
case _SyncTombstone() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String entityId,  VaultEntityType entityType,  Map<String, int> vectorClock,  DateTime deletedAt,  SyncChangeKind kind)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncTombstone() when $default != null:
return $default(_that.entityId,_that.entityType,_that.vectorClock,_that.deletedAt,_that.kind);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String entityId,  VaultEntityType entityType,  Map<String, int> vectorClock,  DateTime deletedAt,  SyncChangeKind kind)  $default,) {final _that = this;
switch (_that) {
case _SyncTombstone():
return $default(_that.entityId,_that.entityType,_that.vectorClock,_that.deletedAt,_that.kind);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String entityId,  VaultEntityType entityType,  Map<String, int> vectorClock,  DateTime deletedAt,  SyncChangeKind kind)?  $default,) {final _that = this;
switch (_that) {
case _SyncTombstone() when $default != null:
return $default(_that.entityId,_that.entityType,_that.vectorClock,_that.deletedAt,_that.kind);case _:
  return null;

}
}

}

/// @nodoc


class _SyncTombstone implements SyncTombstone {
  const _SyncTombstone({required this.entityId, required this.entityType, required  Map<String, int> vectorClock, required this.deletedAt, this.kind = SyncChangeKind.item}): _vectorClock = vectorClock;
  

@override final  String entityId;
@override final  VaultEntityType entityType;
 final  Map<String, int> _vectorClock;
@override Map<String, int> get vectorClock {
  if (_vectorClock is EqualUnmodifiableMapView) return _vectorClock;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_vectorClock);
}

@override final  DateTime deletedAt;
@override@JsonKey() final  SyncChangeKind kind;

/// Create a copy of SyncTombstone
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncTombstoneCopyWith<_SyncTombstone> get copyWith => __$SyncTombstoneCopyWithImpl<_SyncTombstone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncTombstone&&(identical(other.entityId, entityId) || other.entityId == entityId)&&(identical(other.entityType, entityType) || other.entityType == entityType)&&const DeepCollectionEquality().equals(other.vectorClock, _vectorClock)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode {
    return Object.hash(runtimeType,entityId,entityType,const DeepCollectionEquality().hash(_vectorClock),deletedAt,kind);
}

@override
String toString() {
    return 'SyncTombstone(entityId: $entityId, entityType: $entityType, vectorClock: $vectorClock, deletedAt: $deletedAt, kind: $kind)';
}


}

/// @nodoc
abstract mixin class _$SyncTombstoneCopyWith<$Res> implements $SyncTombstoneCopyWith<$Res> {
  factory _$SyncTombstoneCopyWith(_SyncTombstone value, $Res Function(_SyncTombstone) _then) = __$SyncTombstoneCopyWithImpl;
@override @useResult
$Res call({
 String entityId, VaultEntityType entityType, Map<String, int> vectorClock, DateTime deletedAt, SyncChangeKind kind
});




}
/// @nodoc
class __$SyncTombstoneCopyWithImpl<$Res>
    implements _$SyncTombstoneCopyWith<$Res> {
  __$SyncTombstoneCopyWithImpl(this._self, this._then);

  final _SyncTombstone _self;
  final $Res Function(_SyncTombstone) _then;

/// Create a copy of SyncTombstone
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entityId = null,Object? entityType = null,Object? vectorClock = null,Object? deletedAt = null,Object? kind = null,}) {
  return _then(_SyncTombstone(
entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,entityType: null == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as VaultEntityType,vectorClock: null == vectorClock ? _self._vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,deletedAt: null == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SyncChangeKind,
  ));
}


}

// dart format on
