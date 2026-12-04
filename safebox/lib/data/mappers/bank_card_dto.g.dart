// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_card_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BankCardDto _$BankCardDtoFromJson(Map<String, dynamic> json) => BankCardDto(
  id: json['id'] as String,
  number: json['number'] as String,
  cvv: json['cvv'] as String?,
  expiryMonth: (json['expiryMonth'] as num).toInt(),
  expiryYear: (json['expiryYear'] as num).toInt(),
  holderName: json['holderName'] as String?,
  bank: json['bank'] as String?,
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

Map<String, dynamic> _$BankCardDtoToJson(BankCardDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'cvv': ?instance.cvv,
      'expiryMonth': instance.expiryMonth,
      'expiryYear': instance.expiryYear,
      'holderName': ?instance.holderName,
      'bank': ?instance.bank,
      'notes': ?instance.notes,
      'tags': ?instance.tags,
      'favorite': ?instance.favorite,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
      'deletedAt': ?instance.deletedAt,
      'vectorClock': ?instance.vectorClock,
    };
