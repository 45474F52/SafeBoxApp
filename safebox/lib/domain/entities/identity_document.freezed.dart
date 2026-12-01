// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'identity_document.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IdentityDocument {

 DocumentType get type; String get label; Sensitive<String> get number; String get issuedBy; DateTime? get expiresAt;
/// Create a copy of IdentityDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IdentityDocumentCopyWith<IdentityDocument> get copyWith => _$IdentityDocumentCopyWithImpl<IdentityDocument>(this as IdentityDocument, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IdentityDocument;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentityDocument&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.issuedBy, _this.issuedBy) || other.issuedBy == _this.issuedBy)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}


@override
int get hashCode {
  final _this = this as IdentityDocument;
  return Object.hash(runtimeType,_this.type,_this.label,_this.number,_this.issuedBy,_this.expiresAt);
}



}

/// @nodoc
abstract mixin class $IdentityDocumentCopyWith<$Res>  {
  factory $IdentityDocumentCopyWith(IdentityDocument value, $Res Function(IdentityDocument) _then) = _$IdentityDocumentCopyWithImpl;
@useResult
$Res call({
 DocumentType type, String label, Sensitive<String> number, String issuedBy, DateTime? expiresAt
});




}
/// @nodoc
class _$IdentityDocumentCopyWithImpl<$Res>
    implements $IdentityDocumentCopyWith<$Res> {
  _$IdentityDocumentCopyWithImpl(this._self, this._then);

  final IdentityDocument _self;
  final $Res Function(IdentityDocument) _then;

/// Create a copy of IdentityDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? label = null,Object? number = null,Object? issuedBy = null,Object? expiresAt = freezed,}) {
  return _then(IdentityDocument(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DocumentType,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,issuedBy: null == issuedBy ? _self.issuedBy : issuedBy // ignore: cast_nullable_to_non_nullable
as String,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [IdentityDocument].
extension IdentityDocumentPatterns on IdentityDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IdentityDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IdentityDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IdentityDocument value)  $default,){
final _that = this;
switch (_that) {
case _IdentityDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IdentityDocument value)?  $default,){
final _that = this;
switch (_that) {
case _IdentityDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DocumentType type,  String label,  Sensitive<String> number,  String issuedBy,  DateTime? expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IdentityDocument() when $default != null:
return $default(_that.type,_that.label,_that.number,_that.issuedBy,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DocumentType type,  String label,  Sensitive<String> number,  String issuedBy,  DateTime? expiresAt)  $default,) {final _that = this;
switch (_that) {
case _IdentityDocument():
return $default(_that.type,_that.label,_that.number,_that.issuedBy,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DocumentType type,  String label,  Sensitive<String> number,  String issuedBy,  DateTime? expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _IdentityDocument() when $default != null:
return $default(_that.type,_that.label,_that.number,_that.issuedBy,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc


class _IdentityDocument extends IdentityDocument {
  const _IdentityDocument({this.type = DocumentType.other, this.label = '', required this.number, this.issuedBy = '', this.expiresAt}): super._();
  

@override@JsonKey() final  DocumentType type;
@override@JsonKey() final  String label;
@override final  Sensitive<String> number;
@override@JsonKey() final  String issuedBy;
@override final  DateTime? expiresAt;

/// Create a copy of IdentityDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IdentityDocumentCopyWith<_IdentityDocument> get copyWith => __$IdentityDocumentCopyWithImpl<_IdentityDocument>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IdentityDocument&&(identical(other.type, type) || other.type == type)&&(identical(other.label, label) || other.label == label)&&(identical(other.number, number) || other.number == number)&&(identical(other.issuedBy, issuedBy) || other.issuedBy == issuedBy)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,type,label,number,issuedBy,expiresAt);
}



}

/// @nodoc
abstract mixin class _$IdentityDocumentCopyWith<$Res> implements $IdentityDocumentCopyWith<$Res> {
  factory _$IdentityDocumentCopyWith(_IdentityDocument value, $Res Function(_IdentityDocument) _then) = __$IdentityDocumentCopyWithImpl;
@override @useResult
$Res call({
 DocumentType type, String label, Sensitive<String> number, String issuedBy, DateTime? expiresAt
});




}
/// @nodoc
class __$IdentityDocumentCopyWithImpl<$Res>
    implements _$IdentityDocumentCopyWith<$Res> {
  __$IdentityDocumentCopyWithImpl(this._self, this._then);

  final _IdentityDocument _self;
  final $Res Function(_IdentityDocument) _then;

/// Create a copy of IdentityDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? label = null,Object? number = null,Object? issuedBy = null,Object? expiresAt = freezed,}) {
  return _then(_IdentityDocument(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DocumentType,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as Sensitive<String>,issuedBy: null == issuedBy ? _self.issuedBy : issuedBy // ignore: cast_nullable_to_non_nullable
as String,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
