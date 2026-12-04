// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_conflict.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncConflict {

 String get entityId; VaultEntityType get entityType; String get title; String get winnerNodeId; String get loserNodeId; DateTime get resolvedAt;
/// Create a copy of SyncConflict
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncConflictCopyWith<SyncConflict> get copyWith => _$SyncConflictCopyWithImpl<SyncConflict>(this as SyncConflict, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SyncConflict;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncConflict&&(identical(other.entityId, _this.entityId) || other.entityId == _this.entityId)&&(identical(other.entityType, _this.entityType) || other.entityType == _this.entityType)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.winnerNodeId, _this.winnerNodeId) || other.winnerNodeId == _this.winnerNodeId)&&(identical(other.loserNodeId, _this.loserNodeId) || other.loserNodeId == _this.loserNodeId)&&(identical(other.resolvedAt, _this.resolvedAt) || other.resolvedAt == _this.resolvedAt));
}


@override
int get hashCode {
  final _this = this as SyncConflict;
  return Object.hash(runtimeType,_this.entityId,_this.entityType,_this.title,_this.winnerNodeId,_this.loserNodeId,_this.resolvedAt);
}

@override
String toString() {
  final _this = this as SyncConflict;
  return 'SyncConflict(entityId: ${_this.entityId}, entityType: ${_this.entityType}, title: ${_this.title}, winnerNodeId: ${_this.winnerNodeId}, loserNodeId: ${_this.loserNodeId}, resolvedAt: ${_this.resolvedAt})';
}


}

/// @nodoc
abstract mixin class $SyncConflictCopyWith<$Res>  {
  factory $SyncConflictCopyWith(SyncConflict value, $Res Function(SyncConflict) _then) = _$SyncConflictCopyWithImpl;
@useResult
$Res call({
 String entityId, VaultEntityType entityType, String title, String winnerNodeId, String loserNodeId, DateTime resolvedAt
});




}
/// @nodoc
class _$SyncConflictCopyWithImpl<$Res>
    implements $SyncConflictCopyWith<$Res> {
  _$SyncConflictCopyWithImpl(this._self, this._then);

  final SyncConflict _self;
  final $Res Function(SyncConflict) _then;

/// Create a copy of SyncConflict
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entityId = null,Object? entityType = null,Object? title = null,Object? winnerNodeId = null,Object? loserNodeId = null,Object? resolvedAt = null,}) {
  return _then(SyncConflict(
entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,entityType: null == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as VaultEntityType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,winnerNodeId: null == winnerNodeId ? _self.winnerNodeId : winnerNodeId // ignore: cast_nullable_to_non_nullable
as String,loserNodeId: null == loserNodeId ? _self.loserNodeId : loserNodeId // ignore: cast_nullable_to_non_nullable
as String,resolvedAt: null == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncConflict].
extension SyncConflictPatterns on SyncConflict {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncConflict value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncConflict() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncConflict value)  $default,){
final _that = this;
switch (_that) {
case _SyncConflict():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncConflict value)?  $default,){
final _that = this;
switch (_that) {
case _SyncConflict() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String entityId,  VaultEntityType entityType,  String title,  String winnerNodeId,  String loserNodeId,  DateTime resolvedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncConflict() when $default != null:
return $default(_that.entityId,_that.entityType,_that.title,_that.winnerNodeId,_that.loserNodeId,_that.resolvedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String entityId,  VaultEntityType entityType,  String title,  String winnerNodeId,  String loserNodeId,  DateTime resolvedAt)  $default,) {final _that = this;
switch (_that) {
case _SyncConflict():
return $default(_that.entityId,_that.entityType,_that.title,_that.winnerNodeId,_that.loserNodeId,_that.resolvedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String entityId,  VaultEntityType entityType,  String title,  String winnerNodeId,  String loserNodeId,  DateTime resolvedAt)?  $default,) {final _that = this;
switch (_that) {
case _SyncConflict() when $default != null:
return $default(_that.entityId,_that.entityType,_that.title,_that.winnerNodeId,_that.loserNodeId,_that.resolvedAt);case _:
  return null;

}
}

}

/// @nodoc


class _SyncConflict implements SyncConflict {
  const _SyncConflict({required this.entityId, required this.entityType, required this.title, required this.winnerNodeId, required this.loserNodeId, required this.resolvedAt});
  

@override final  String entityId;
@override final  VaultEntityType entityType;
@override final  String title;
@override final  String winnerNodeId;
@override final  String loserNodeId;
@override final  DateTime resolvedAt;

/// Create a copy of SyncConflict
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncConflictCopyWith<_SyncConflict> get copyWith => __$SyncConflictCopyWithImpl<_SyncConflict>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncConflict&&(identical(other.entityId, entityId) || other.entityId == entityId)&&(identical(other.entityType, entityType) || other.entityType == entityType)&&(identical(other.title, title) || other.title == title)&&(identical(other.winnerNodeId, winnerNodeId) || other.winnerNodeId == winnerNodeId)&&(identical(other.loserNodeId, loserNodeId) || other.loserNodeId == loserNodeId)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,entityId,entityType,title,winnerNodeId,loserNodeId,resolvedAt);
}

@override
String toString() {
    return 'SyncConflict(entityId: $entityId, entityType: $entityType, title: $title, winnerNodeId: $winnerNodeId, loserNodeId: $loserNodeId, resolvedAt: $resolvedAt)';
}


}

/// @nodoc
abstract mixin class _$SyncConflictCopyWith<$Res> implements $SyncConflictCopyWith<$Res> {
  factory _$SyncConflictCopyWith(_SyncConflict value, $Res Function(_SyncConflict) _then) = __$SyncConflictCopyWithImpl;
@override @useResult
$Res call({
 String entityId, VaultEntityType entityType, String title, String winnerNodeId, String loserNodeId, DateTime resolvedAt
});




}
/// @nodoc
class __$SyncConflictCopyWithImpl<$Res>
    implements _$SyncConflictCopyWith<$Res> {
  __$SyncConflictCopyWithImpl(this._self, this._then);

  final _SyncConflict _self;
  final $Res Function(_SyncConflict) _then;

/// Create a copy of SyncConflict
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entityId = null,Object? entityType = null,Object? title = null,Object? winnerNodeId = null,Object? loserNodeId = null,Object? resolvedAt = null,}) {
  return _then(_SyncConflict(
entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,entityType: null == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as VaultEntityType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,winnerNodeId: null == winnerNodeId ? _self.winnerNodeId : winnerNodeId // ignore: cast_nullable_to_non_nullable
as String,loserNodeId: null == loserNodeId ? _self.loserNodeId : loserNodeId // ignore: cast_nullable_to_non_nullable
as String,resolvedAt: null == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
