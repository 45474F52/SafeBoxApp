// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'otp_account_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OtpAccountDto _$OtpAccountDtoFromJson(Map<String, dynamic> json) =>
    OtpAccountDto(
      id: json['id'] as String,
      issuer: json['issuer'] as String?,
      account: json['account'] as String?,
      secret: json['secret'] as String,
      type: json['type'] as String?,
      algorithm: json['algorithm'] as String?,
      digits: (json['digits'] as num?)?.toInt(),
      periodSeconds: (json['periodSeconds'] as num?)?.toInt(),
      counter: (json['counter'] as num?)?.toInt(),
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
      favorite: json['favorite'] as bool?,
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
      deletedAt: json['deletedAt'] as String?,
      vectorClock: (json['vectorClock'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ),
    );

Map<String, dynamic> _$OtpAccountDtoToJson(OtpAccountDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'issuer': ?instance.issuer,
      'account': ?instance.account,
      'secret': instance.secret,
      'type': ?instance.type,
      'algorithm': ?instance.algorithm,
      'digits': ?instance.digits,
      'periodSeconds': ?instance.periodSeconds,
      'counter': ?instance.counter,
      'tags': ?instance.tags,
      'favorite': ?instance.favorite,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
      'deletedAt': ?instance.deletedAt,
      'vectorClock': ?instance.vectorClock,
    };
