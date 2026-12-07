// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'password_item_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasswordItemDto _$PasswordItemDtoFromJson(Map<String, dynamic> json) =>
    PasswordItemDto(
      id: json['id'] as String,
      login: json['login'] as String?,
      password: json['password'] as String,
      url: json['url'] as String?,
      title: json['title'] as String?,
      notes: json['notes'] as String?,
      totpSeed: json['totpSeed'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
      favorite: json['favorite'] as bool?,
      strengthScore: (json['strengthScore'] as num?)?.toDouble(),
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
      deletedAt: json['deletedAt'] as String?,
      vectorClock: (json['vectorClock'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ),
    );

Map<String, dynamic> _$PasswordItemDtoToJson(PasswordItemDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'login': ?instance.login,
      'password': instance.password,
      'url': ?instance.url,
      'title': ?instance.title,
      'notes': ?instance.notes,
      'totpSeed': ?instance.totpSeed,
      'tags': ?instance.tags,
      'favorite': ?instance.favorite,
      'strengthScore': ?instance.strengthScore,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
      'deletedAt': ?instance.deletedAt,
      'vectorClock': ?instance.vectorClock,
    };
