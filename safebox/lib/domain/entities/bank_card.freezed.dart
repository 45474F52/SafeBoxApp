// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bank_card.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BankCard {

 String get id; Sensitive<String> get number; Sensitive<String>? get cvv; int get expiryMonth; int get expiryYear; String get holderName; String get bank; Sensitive<String>? get notes; List<String> get tags; bool get favorite; DateTime get createdAt; DateTime get updatedAt; DateTime? get deletedAt; Map<String, int> get vectorClock;
/// Create a copy of BankCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BankCardCopyWith<BankCard> get copyWith => _$BankCardCopyWithImpl<BankCard>(this as BankCard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BankCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BankCard&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.cvv, _this.cvv) || other.cvv == _this.cvv)&&(identical(other.expiryMonth, _this.expiryMonth) || other.expiryMonth == _this.expiryMonth)&&(identical(other.expiryYear, _this.expiryYear) || other.expiryYear == _this.expiryYear)&&(identical(other.holderName, _this.holderName) || other.holderName == _this.holderName)&&(identical(other.bank, _this.bank) || other.bank == _this.bank)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt)&&const DeepCollectionEquality().equals(other.vectorClock, _this.vectorClock));
}


@override
int get hashCode {
  final _this = this as BankCard;
  return Object.hash(runtimeType,_this.id,_this.number,_this.cvv,_this.expiryMonth,_this.expiryYear,_this.holderName,_this.bank,_this.notes,const DeepCollectionEquality().hash(_this.tags),_this.favorite,_this.createdAt,_this.updatedAt,_this.deletedAt,const DeepCollectionEquality().hash(_this.vectorClock));
}



}

/// @nodoc
abstract mixin class $BankCardCopyWith<$Res>  {
  factory $BankCardCopyWith(BankCard value, $Res Function(BankCard) _then) = _$BankCardCopyWithImpl;
@useResult
$Res call({
 String id, Sensitive<String> number, Sensitive<String>? cvv, int expiryMonth, int expiryYear, String holderName, String bank, Sensitive<String>? notes, List<String> tags, bool favorite, DateTime createdAt, DateTime updatedAt, DateTime? deletedAt, Map<String, int> vectorClock
});




}
/// @nodoc
class _$BankCardCopyWithImpl<$Res>
    implements $BankCardCopyWith<$Res> {
  _$BankCardCopyWithImpl(this._self, this._then);

  final BankCard _self;
  final $Res Function(BankCard) _then;

/// Create a copy of BankCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? cvv = freezed,Object? expiryMonth = null,Object? expiryYear = null,Object? holderName = null,Object? bank = null,Object? notes = freezed,Object? tags = null,Object? favorite = null,Object? createdAt = null,Object? updatedAt = null,Object? deletedAt = freezed,Object? vectorClock = null,}) {
  return _then(BankCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,cvv: freezed == cvv ? _self.cvv : cvv // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,expiryMonth: null == expiryMonth ? _self.expiryMonth : expiryMonth // ignore: cast_nullable_to_non_nullable
as int,expiryYear: null == expiryYear ? _self.expiryYear : expiryYear // ignore: cast_nullable_to_non_nullable
as int,holderName: null == holderName ? _self.holderName : holderName // ignore: cast_nullable_to_non_nullable
as String,bank: null == bank ? _self.bank : bank // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,vectorClock: null == vectorClock ? _self.vectorClock : vectorClock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [BankCard].
extension BankCardPatterns on BankCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BankCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BankCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BankCard value)  $default,){
final _that = this;
switch (_that) {
case _BankCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BankCard value)?  $default,){
final _that = this;
switch (_that) {
case _BankCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  Sensitive<String> number,  Sensitive<String>? cvv,  int expiryMonth,  int expiryYear,  String holderName,  String bank,  Sensitive<String>? notes,  List<String> tags,  bool favorite,  DateTime createdAt,  DateTime updatedAt,  DateTime? deletedAt,  Map<String, int> vectorClock)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BankCard() when $default != null:
return $default(_that.id,_that.number,_that.cvv,_that.expiryMonth,_that.expiryYear,_that.holderName,_that.bank,_that.notes,_that.tags,_that.favorite,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.vectorClock);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  Sensitive<String> number,  Sensitive<String>? cvv,  int expiryMonth,  int expiryYear,  String holderName,  String bank,  Sensitive<String>? notes,  List<String> tags,  bool favorite,  DateTime createdAt,  DateTime updatedAt,  DateTime? deletedAt,  Map<String, int> vectorClock)  $default,) {final _that = this;
switch (_that) {
case _BankCard():
return $default(_that.id,_that.number,_that.cvv,_that.expiryMonth,_that.expiryYear,_that.holderName,_that.bank,_that.notes,_that.tags,_that.favorite,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.vectorClock);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  Sensitive<String> number,  Sensitive<String>? cvv,  int expiryMonth,  int expiryYear,  String holderName,  String bank,  Sensitive<String>? notes,  List<String> tags,  bool favorite,  DateTime createdAt,  DateTime updatedAt,  DateTime? deletedAt,  Map<String, int> vectorClock)?  $default,) {final _that = this;
switch (_that) {
case _BankCard() when $default != null:
return $default(_that.id,_that.number,_that.cvv,_that.expiryMonth,_that.expiryYear,_that.holderName,_that.bank,_that.notes,_that.tags,_that.favorite,_that.createdAt,_that.updatedAt,_that.deletedAt,_that.vectorClock);case _:
  return null;

}
}

}

/// @nodoc


class _BankCard extends BankCard {
  const _BankCard({required this.id, required this.number, this.cvv, required this.expiryMonth, required this.expiryYear, this.holderName = '', this.bank = '', this.notes,  List<String> tags = const <String>[], this.favorite = false, required this.createdAt, required this.updatedAt, this.deletedAt,  Map<String, int> vectorClock = const <String, int>{}}): assert(expiryMonth >= 1 && expiryMonth <= 12),assert(expiryYear > 0),_tags = tags,_vectorClock = vectorClock,super._();
  

@override final  String id;
@override final  Sensitive<String> number;
@override final  Sensitive<String>? cvv;
@override final  int expiryMonth;
@override final  int expiryYear;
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
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime? deletedAt;
 final  Map<String, int> _vectorClock;
@override@JsonKey() Map<String, int> get vectorClock {
  if (_vectorClock is EqualUnmodifiableMapView) return _vectorClock;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_vectorClock);
}


/// Create a copy of BankCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BankCardCopyWith<_BankCard> get copyWith => __$BankCardCopyWithImpl<_BankCard>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BankCard&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.cvv, cvv) || other.cvv == cvv)&&(identical(other.expiryMonth, expiryMonth) || other.expiryMonth == expiryMonth)&&(identical(other.expiryYear, expiryYear) || other.expiryYear == expiryYear)&&(identical(other.holderName, holderName) || other.holderName == holderName)&&(identical(other.bank, bank) || other.bank == bank)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.favorite, favorite) || other.favorite == favorite)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&const DeepCollectionEquality().equals(other.vectorClock, _vectorClock));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,number,cvv,expiryMonth,expiryYear,holderName,bank,notes,const DeepCollectionEquality().hash(_tags),favorite,createdAt,updatedAt,deletedAt,const DeepCollectionEquality().hash(_vectorClock));
}



}

/// @nodoc
abstract mixin class _$BankCardCopyWith<$Res> implements $BankCardCopyWith<$Res> {
  factory _$BankCardCopyWith(_BankCard value, $Res Function(_BankCard) _then) = __$BankCardCopyWithImpl;
@override @useResult
$Res call({
 String id, Sensitive<String> number, Sensitive<String>? cvv, int expiryMonth, int expiryYear, String holderName, String bank, Sensitive<String>? notes, List<String> tags, bool favorite, DateTime createdAt, DateTime updatedAt, DateTime? deletedAt, Map<String, int> vectorClock
});




}
/// @nodoc
class __$BankCardCopyWithImpl<$Res>
    implements _$BankCardCopyWith<$Res> {
  __$BankCardCopyWithImpl(this._self, this._then);

  final _BankCard _self;
  final $Res Function(_BankCard) _then;

/// Create a copy of BankCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? cvv = freezed,Object? expiryMonth = null,Object? expiryYear = null,Object? holderName = null,Object? bank = null,Object? notes = freezed,Object? tags = null,Object? favorite = null,Object? createdAt = null,Object? updatedAt = null,Object? deletedAt = freezed,Object? vectorClock = null,}) {
  return _then(_BankCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,cvv: freezed == cvv ? _self.cvv : cvv // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,expiryMonth: null == expiryMonth ? _self.expiryMonth : expiryMonth // ignore: cast_nullable_to_non_nullable
as int,expiryYear: null == expiryYear ? _self.expiryYear : expiryYear // ignore: cast_nullable_to_non_nullable
as int,holderName: null == holderName ? _self.holderName : holderName // ignore: cast_nullable_to_non_nullable
as String,bank: null == bank ? _self.bank : bank // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as Sensitive<String>?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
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
