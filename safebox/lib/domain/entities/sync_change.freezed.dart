// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_change.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncChange {

 SyncChangeKind get kind; VaultEntityType get entityType; String get entityId; Map<String, int> get vectorClock; DateTime get updatedAt; bool get isDeleted; VaultItem? get item; HistoryEntry? get history;
/// Create a copy of SyncChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncChangeCopyWith<SyncChange> get copyWith => _$SyncChangeCopyWithImpl<SyncChange>(this as SyncChange, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SyncChange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncChange&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.entityType, _this.entityType) || other.entityType == _this.entityType)&&(identical(other.entityId, _this.entityId) || other.entityId == _this.entityId)&&const DeepCollectionEquality().equals(other.vectorClock, _this.vectorClock)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.item, _this.item) || other.item == _this.item)&&(identical(other.history, _this.history) || other.history == _this.history));
}


@override
int get hashCode {
  final _this = this as SyncChange;
  return Object.hash(runtimeType,_this.kind,_this.entityType,_this.entityId,const DeepCollectionEquality().hash(_this.vectorClock),_this.updatedAt,_this.isDeleted,_this.item,_this.history);
}

@override
String toString() {
  final _this = this as SyncChange;
  return 'SyncChange(kind: ${_this.kind}, entityType: ${_this.entityType}, entityId: ${_this.entityId}, vectorClock: ${_this.vectorClock}, updatedAt: ${_this.updatedAt}, isDeleted: ${_this.isDeleted}, item: ${_this.item}, history: ${_this.history})';
}


}

/// @nodoc
abstract mixin class $SyncChangeCopyWith<$Res>  {
  factory $SyncChangeCopyWith(SyncChange value, $Res Function(SyncChange) _then) = _$SyncChangeCopyWithImpl;
@useResult
$Res call({
 SyncChangeKind kind, VaultEntityType entityType, String entityId, Map<String, int> vectorClock, DateTime updatedAt, bool isDeleted, VaultItem? item, HistoryEntry? history
});


$HistoryEntryCopyWith<$Res>? get history;

}
/// @nodoc
class _$SyncChangeCopyWithImpl<$Res>
    implements $SyncChangeCopyWith<$Res> {
  _$SyncChangeCopyWithImpl(this._self, this._then);

  final SyncChange _self;
  final $Res Function(SyncChange) _then;

/// Create a copy of SyncChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? entityType = null,Object? entityId = null,Object? vectorClock = null,Object? updatedAt = null,Object? isDeleted = null,Object? item = freezed,Object? history = freezed,}) {
  return _then(SyncChange(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SyncChangeKind,entityType: null == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as VaultEntityType,entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,vectorClock: null == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,item: freezed == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as VaultItem?,history: freezed == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as HistoryEntry?,
  ));
}
/// Create a copy of SyncChange
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HistoryEntryCopyWith<$Res>? get history {
    if (_self.history == null) {
    return null;
  }

  return $HistoryEntryCopyWith<$Res>(_self.history!, (value) {
    return _then(_self.copyWith(history: value));
  });
}
}


/// Adds pattern-matching-related methods to [SyncChange].
extension SyncChangePatterns on SyncChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncChange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncChange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncChange value)  $default,){
final _that = this;
switch (_that) {
case _SyncChange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncChange value)?  $default,){
final _that = this;
switch (_that) {
case _SyncChange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SyncChangeKind kind,  VaultEntityType entityType,  String entityId,  Map<String, int> vectorClock,  DateTime updatedAt,  bool isDeleted,  VaultItem? item,  HistoryEntry? history)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncChange() when $default != null:
return $default(_that.kind,_that.entityType,_that.entityId,_that.vectorClock,_that.updatedAt,_that.isDeleted,_that.item,_that.history);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SyncChangeKind kind,  VaultEntityType entityType,  String entityId,  Map<String, int> vectorClock,  DateTime updatedAt,  bool isDeleted,  VaultItem? item,  HistoryEntry? history)  $default,) {final _that = this;
switch (_that) {
case _SyncChange():
return $default(_that.kind,_that.entityType,_that.entityId,_that.vectorClock,_that.updatedAt,_that.isDeleted,_that.item,_that.history);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SyncChangeKind kind,  VaultEntityType entityType,  String entityId,  Map<String, int> vectorClock,  DateTime updatedAt,  bool isDeleted,  VaultItem? item,  HistoryEntry? history)?  $default,) {final _that = this;
switch (_that) {
case _SyncChange() when $default != null:
return $default(_that.kind,_that.entityType,_that.entityId,_that.vectorClock,_that.updatedAt,_that.isDeleted,_that.item,_that.history);case _:
  return null;

}
}

}

/// @nodoc


class _SyncChange implements SyncChange {
  const _SyncChange({required this.kind, required this.entityType, required this.entityId, required  Map<String, int> vectorClock, required this.updatedAt, this.isDeleted = false, this.item, this.history}): _vectorClock = vectorClock;
  

@override final  SyncChangeKind kind;
@override final  VaultEntityType entityType;
@override final  String entityId;
 final  Map<String, int> _vectorClock;
@override Map<String, int> get vectorClock {
  if (_vectorClock is EqualUnmodifiableMapView) return _vectorClock;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_vectorClock);
}

@override final  DateTime updatedAt;
@override@JsonKey() final  bool isDeleted;
@override final  VaultItem? item;
@override final  HistoryEntry? history;

/// Create a copy of SyncChange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncChangeCopyWith<_SyncChange> get copyWith => __$SyncChangeCopyWithImpl<_SyncChange>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncChange&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.entityType, entityType) || other.entityType == entityType)&&(identical(other.entityId, entityId) || other.entityId == entityId)&&const DeepCollectionEquality().equals(other.vectorClock, _vectorClock)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.item, item) || other.item == item)&&(identical(other.history, history) || other.history == history));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,entityType,entityId,const DeepCollectionEquality().hash(_vectorClock),updatedAt,isDeleted,item,history);
}

@override
String toString() {
    return 'SyncChange(kind: $kind, entityType: $entityType, entityId: $entityId, vectorClock: $vectorClock, updatedAt: $updatedAt, isDeleted: $isDeleted, item: $item, history: $history)';
}


}

/// @nodoc
abstract mixin class _$SyncChangeCopyWith<$Res> implements $SyncChangeCopyWith<$Res> {
  factory _$SyncChangeCopyWith(_SyncChange value, $Res Function(_SyncChange) _then) = __$SyncChangeCopyWithImpl;
@override @useResult
$Res call({
 SyncChangeKind kind, VaultEntityType entityType, String entityId, Map<String, int> vectorClock, DateTime updatedAt, bool isDeleted, VaultItem? item, HistoryEntry? history
});


@override $HistoryEntryCopyWith<$Res>? get history;

}
/// @nodoc
class __$SyncChangeCopyWithImpl<$Res>
    implements _$SyncChangeCopyWith<$Res> {
  __$SyncChangeCopyWithImpl(this._self, this._then);

  final _SyncChange _self;
  final $Res Function(_SyncChange) _then;

/// Create a copy of SyncChange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? entityType = null,Object? entityId = null,Object? vectorClock = null,Object? updatedAt = null,Object? isDeleted = null,Object? item = freezed,Object? history = freezed,}) {
  return _then(_SyncChange(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SyncChangeKind,entityType: null == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as VaultEntityType,entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,vectorClock: null == vectorClock ? _self._vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,item: freezed == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as VaultItem?,history: freezed == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as HistoryEntry?,
  ));
}

/// Create a copy of SyncChange
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HistoryEntryCopyWith<$Res>? get history {
    if (_self.history == null) {
    return null;
  }

  return $HistoryEntryCopyWith<$Res>(_self.history!, (value) {
    return _then(_self.copyWith(history: value));
  });
}
}

// dart format on
