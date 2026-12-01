// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddressDto _$AddressDtoFromJson(Map<String, dynamic> json) => AddressDto(
  country: json['country'] as String?,
  region: json['region'] as String?,
  city: json['city'] as String?,
  street: json['street'] as String?,
  postalCode: json['postalCode'] as String?,
);

Map<String, dynamic> _$AddressDtoToJson(AddressDto instance) =>
    <String, dynamic>{
      'country': ?instance.country,
      'region': ?instance.region,
      'city': ?instance.city,
      'street': ?instance.street,
      'postalCode': ?instance.postalCode,
    };
