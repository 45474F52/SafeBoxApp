// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'secure_note_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SecureNoteDto _$SecureNoteDtoFromJson(Map<String, dynamic> json) =>
    SecureNoteDto(
      id: json['id'] as String,
      title: json['title'] as String?,
      content: json['content'] as String,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
      favorite: json['favorite'] as bool?,
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
      deletedAt: json['deletedAt'] as String?,
      vectorClock: (json['vectorClock'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ),
    );

Map<String, dynamic> _$SecureNoteDtoToJson(SecureNoteDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': ?instance.title,
      'content': instance.content,
      'tags': ?instance.tags,
      'favorite': ?instance.favorite,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
      'deletedAt': ?instance.deletedAt,
      'vectorClock': ?instance.vectorClock,
    };
