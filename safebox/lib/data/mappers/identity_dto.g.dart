// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'identity_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IdentityDto _$IdentityDtoFromJson(Map<String, dynamic> json) => IdentityDto(
  id: json['id'] as String,
  firstName: json['firstName'] as String?,
  lastName: json['lastName'] as String?,
  middleName: json['middleName'] as String?,
  email: json['email'] as String?,
  phone: json['phone'] as String?,
  address: json['address'] == null
      ? null
      : AddressDto.fromJson(json['address'] as Map<String, dynamic>),
  documents: (json['documents'] as List<dynamic>?)
      ?.map((e) => IdentityDocumentDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  notes: json['notes'] as String?,
  tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
  favorite: json['favorite'] as bool?,
  createdAt: json['createdAt'] as String,
  updatedAt: json['updatedAt'] as String,
  deletedAt: json['deletedAt'] as String?,
  vectorClock: (json['vectorClock'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, (e as num).toInt()),
  ),
);

Map<String, dynamic> _$IdentityDtoToJson(IdentityDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'firstName': ?instance.firstName,
      'lastName': ?instance.lastName,
      'middleName': ?instance.middleName,
      'email': ?instance.email,
      'phone': ?instance.phone,
      'address': ?instance.address?.toJson(),
      'documents': ?instance.documents?.map((e) => e.toJson()).toList(),
      'notes': ?instance.notes,
      'tags': ?instance.tags,
      'favorite': ?instance.favorite,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
      'deletedAt': ?instance.deletedAt,
      'vectorClock': ?instance.vectorClock,
    };
