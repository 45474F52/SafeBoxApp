// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'history_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HistorySnapshot {

 VaultItem get item;



@override
bool operator ==(Object other) {
  final _this = this as HistorySnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistorySnapshot&&(identical(other.item, _this.item) || other.item == _this.item));
}


@override
int get hashCode {
  final _this = this as HistorySnapshot;
  return Object.hash(runtimeType,_this.item);
}

@override
String toString() {
  final _this = this as HistorySnapshot;
  return 'HistorySnapshot(item: ${_this.item})';
}


}

/// @nodoc
class $HistorySnapshotCopyWith<$Res>  {
$HistorySnapshotCopyWith(HistorySnapshot _, $Res Function(HistorySnapshot) __);
}


/// Adds pattern-matching-related methods to [HistorySnapshot].
extension HistorySnapshotPatterns on HistorySnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PasswordSnapshot value)?  password,TResult Function( CardSnapshot value)?  card,TResult Function( OtpSnapshot value)?  otp,TResult Function( NoteSnapshot value)?  note,TResult Function( IdentitySnapshot value)?  identity,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PasswordSnapshot() when password != null:
return password(_that);case CardSnapshot() when card != null:
return card(_that);case OtpSnapshot() when otp != null:
return otp(_that);case NoteSnapshot() when note != null:
return note(_that);case IdentitySnapshot() when identity != null:
return identity(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PasswordSnapshot value)  password,required TResult Function( CardSnapshot value)  card,required TResult Function( OtpSnapshot value)  otp,required TResult Function( NoteSnapshot value)  note,required TResult Function( IdentitySnapshot value)  identity,}){
final _that = this;
switch (_that) {
case PasswordSnapshot():
return password(_that);case CardSnapshot():
return card(_that);case OtpSnapshot():
return otp(_that);case NoteSnapshot():
return note(_that);case IdentitySnapshot():
return identity(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PasswordSnapshot value)?  password,TResult? Function( CardSnapshot value)?  card,TResult? Function( OtpSnapshot value)?  otp,TResult? Function( NoteSnapshot value)?  note,TResult? Function( IdentitySnapshot value)?  identity,}){
final _that = this;
switch (_that) {
case PasswordSnapshot() when password != null:
return password(_that);case CardSnapshot() when card != null:
return card(_that);case OtpSnapshot() when otp != null:
return otp(_that);case NoteSnapshot() when note != null:
return note(_that);case IdentitySnapshot() when identity != null:
return identity(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( PasswordItem item)?  password,TResult Function( BankCard item)?  card,TResult Function( OtpAccount item)?  otp,TResult Function( SecureNote item)?  note,TResult Function( Identity item)?  identity,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PasswordSnapshot() when password != null:
return password(_that.item);case CardSnapshot() when card != null:
return card(_that.item);case OtpSnapshot() when otp != null:
return otp(_that.item);case NoteSnapshot() when note != null:
return note(_that.item);case IdentitySnapshot() when identity != null:
return identity(_that.item);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( PasswordItem item)  password,required TResult Function( BankCard item)  card,required TResult Function( OtpAccount item)  otp,required TResult Function( SecureNote item)  note,required TResult Function( Identity item)  identity,}) {final _that = this;
switch (_that) {
case PasswordSnapshot():
return password(_that.item);case CardSnapshot():
return card(_that.item);case OtpSnapshot():
return otp(_that.item);case NoteSnapshot():
return note(_that.item);case IdentitySnapshot():
return identity(_that.item);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( PasswordItem item)?  password,TResult? Function( BankCard item)?  card,TResult? Function( OtpAccount item)?  otp,TResult? Function( SecureNote item)?  note,TResult? Function( Identity item)?  identity,}) {final _that = this;
switch (_that) {
case PasswordSnapshot() when password != null:
return password(_that.item);case CardSnapshot() when card != null:
return card(_that.item);case OtpSnapshot() when otp != null:
return otp(_that.item);case NoteSnapshot() when note != null:
return note(_that.item);case IdentitySnapshot() when identity != null:
return identity(_that.item);case _:
  return null;

}
}

}

/// @nodoc


class PasswordSnapshot implements HistorySnapshot {
  const PasswordSnapshot(this.item);
  

@override final  PasswordItem item;

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PasswordSnapshotCopyWith<PasswordSnapshot> get copyWith => _$PasswordSnapshotCopyWithImpl<PasswordSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordSnapshot&&(identical(other.item, item) || other.item == item));
}


@override
int get hashCode {
    return Object.hash(runtimeType,item);
}

@override
String toString() {
    return 'HistorySnapshot.password(item: $item)';
}


}

/// @nodoc
abstract mixin class $PasswordSnapshotCopyWith<$Res> implements $HistorySnapshotCopyWith<$Res> {
  factory $PasswordSnapshotCopyWith(PasswordSnapshot value, $Res Function(PasswordSnapshot) _then) = _$PasswordSnapshotCopyWithImpl;
@useResult
$Res call({
 PasswordItem item
});


$PasswordItemCopyWith<$Res> get item;

}
/// @nodoc
class _$PasswordSnapshotCopyWithImpl<$Res>
    implements $PasswordSnapshotCopyWith<$Res> {
  _$PasswordSnapshotCopyWithImpl(this._self, this._then);

  final PasswordSnapshot _self;
  final $Res Function(PasswordSnapshot) _then;

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? item = null,}) {
  return _then(PasswordSnapshot(
null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as PasswordItem,
  ));
}

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PasswordItemCopyWith<$Res> get item {
  
  return $PasswordItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}

/// @nodoc


class CardSnapshot implements HistorySnapshot {
  const CardSnapshot(this.item);
  

@override final  BankCard item;

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CardSnapshotCopyWith<CardSnapshot> get copyWith => _$CardSnapshotCopyWithImpl<CardSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CardSnapshot&&(identical(other.item, item) || other.item == item));
}


@override
int get hashCode {
    return Object.hash(runtimeType,item);
}

@override
String toString() {
    return 'HistorySnapshot.card(item: $item)';
}


}

/// @nodoc
abstract mixin class $CardSnapshotCopyWith<$Res> implements $HistorySnapshotCopyWith<$Res> {
  factory $CardSnapshotCopyWith(CardSnapshot value, $Res Function(CardSnapshot) _then) = _$CardSnapshotCopyWithImpl;
@useResult
$Res call({
 BankCard item
});


$BankCardCopyWith<$Res> get item;

}
/// @nodoc
class _$CardSnapshotCopyWithImpl<$Res>
    implements $CardSnapshotCopyWith<$Res> {
  _$CardSnapshotCopyWithImpl(this._self, this._then);

  final CardSnapshot _self;
  final $Res Function(CardSnapshot) _then;

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? item = null,}) {
  return _then(CardSnapshot(
null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as BankCard,
  ));
}

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankCardCopyWith<$Res> get item {
  
  return $BankCardCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}

/// @nodoc


class OtpSnapshot implements HistorySnapshot {
  const OtpSnapshot(this.item);
  

@override final  OtpAccount item;

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OtpSnapshotCopyWith<OtpSnapshot> get copyWith => _$OtpSnapshotCopyWithImpl<OtpSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OtpSnapshot&&(identical(other.item, item) || other.item == item));
}


@override
int get hashCode {
    return Object.hash(runtimeType,item);
}

@override
String toString() {
    return 'HistorySnapshot.otp(item: $item)';
}


}

/// @nodoc
abstract mixin class $OtpSnapshotCopyWith<$Res> implements $HistorySnapshotCopyWith<$Res> {
  factory $OtpSnapshotCopyWith(OtpSnapshot value, $Res Function(OtpSnapshot) _then) = _$OtpSnapshotCopyWithImpl;
@useResult
$Res call({
 OtpAccount item
});


$OtpAccountCopyWith<$Res> get item;

}
/// @nodoc
class _$OtpSnapshotCopyWithImpl<$Res>
    implements $OtpSnapshotCopyWith<$Res> {
  _$OtpSnapshotCopyWithImpl(this._self, this._then);

  final OtpSnapshot _self;
  final $Res Function(OtpSnapshot) _then;

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? item = null,}) {
  return _then(OtpSnapshot(
null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as OtpAccount,
  ));
}

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OtpAccountCopyWith<$Res> get item {
  
  return $OtpAccountCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}

/// @nodoc


class NoteSnapshot implements HistorySnapshot {
  const NoteSnapshot(this.item);
  

@override final  SecureNote item;

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteSnapshotCopyWith<NoteSnapshot> get copyWith => _$NoteSnapshotCopyWithImpl<NoteSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteSnapshot&&(identical(other.item, item) || other.item == item));
}


@override
int get hashCode {
    return Object.hash(runtimeType,item);
}

@override
String toString() {
    return 'HistorySnapshot.note(item: $item)';
}


}

/// @nodoc
abstract mixin class $NoteSnapshotCopyWith<$Res> implements $HistorySnapshotCopyWith<$Res> {
  factory $NoteSnapshotCopyWith(NoteSnapshot value, $Res Function(NoteSnapshot) _then) = _$NoteSnapshotCopyWithImpl;
@useResult
$Res call({
 SecureNote item
});


$SecureNoteCopyWith<$Res> get item;

}
/// @nodoc
class _$NoteSnapshotCopyWithImpl<$Res>
    implements $NoteSnapshotCopyWith<$Res> {
  _$NoteSnapshotCopyWithImpl(this._self, this._then);

  final NoteSnapshot _self;
  final $Res Function(NoteSnapshot) _then;

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? item = null,}) {
  return _then(NoteSnapshot(
null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as SecureNote,
  ));
}

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SecureNoteCopyWith<$Res> get item {
  
  return $SecureNoteCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}

/// @nodoc


class IdentitySnapshot implements HistorySnapshot {
  const IdentitySnapshot(this.item);
  

@override final  Identity item;

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IdentitySnapshotCopyWith<IdentitySnapshot> get copyWith => _$IdentitySnapshotCopyWithImpl<IdentitySnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentitySnapshot&&(identical(other.item, item) || other.item == item));
}


@override
int get hashCode {
    return Object.hash(runtimeType,item);
}

@override
String toString() {
    return 'HistorySnapshot.identity(item: $item)';
}


}

/// @nodoc
abstract mixin class $IdentitySnapshotCopyWith<$Res> implements $HistorySnapshotCopyWith<$Res> {
  factory $IdentitySnapshotCopyWith(IdentitySnapshot value, $Res Function(IdentitySnapshot) _then) = _$IdentitySnapshotCopyWithImpl;
@useResult
$Res call({
 Identity item
});


$IdentityCopyWith<$Res> get item;

}
/// @nodoc
class _$IdentitySnapshotCopyWithImpl<$Res>
    implements $IdentitySnapshotCopyWith<$Res> {
  _$IdentitySnapshotCopyWithImpl(this._self, this._then);

  final IdentitySnapshot _self;
  final $Res Function(IdentitySnapshot) _then;

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? item = null,}) {
  return _then(IdentitySnapshot(
null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as Identity,
  ));
}

/// Create a copy of HistorySnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdentityCopyWith<$Res> get item {
  
  return $IdentityCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}

// dart format on
