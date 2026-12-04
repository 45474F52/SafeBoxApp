import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/data/mappers/dto_utils.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/domain/sync/vector_clock.dart';

part 'secure_note_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class SecureNoteDto {
  const SecureNoteDto({
    required this.id,
    this.title,
    required this.content,
    this.tags,
    this.favorite,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.vectorClock,
  });

  factory SecureNoteDto.fromJson(Map<String, dynamic> json) =>
      _$SecureNoteDtoFromJson(json);

  final String id;
  final String? title;
  final String content;
  final List<String>? tags;
  final bool? favorite;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  final Map<String, int>? vectorClock;

  Map<String, dynamic> toJson() => _$SecureNoteDtoToJson(this);
}

abstract final class SecureNoteMapper {
  static SecureNote toEntity(SecureNoteDto dto) => SecureNote(
    id: dto.id,
    title: dto.title ?? '',
    content: Sensitive(dto.content),
    tags: dto.tags ?? const [],
    favorite: dto.favorite ?? false,
    createdAt: DtoUtils.requiredDate(dto.createdAt),
    updatedAt: DtoUtils.requiredDate(dto.updatedAt),
    deletedAt: DtoUtils.dateOrNull(dto.deletedAt),
    vectorClock: VectorClock.sanitize(dto.vectorClock),
  );

  static SecureNoteDto fromEntity(SecureNote item) => SecureNoteDto(
    id: item.id,
    title: item.title,
    content: item.content.value,
    tags: item.tags,
    favorite: item.favorite,
    createdAt: DtoUtils.encodeDate(item.createdAt),
    updatedAt: DtoUtils.encodeDate(item.updatedAt),
    deletedAt: DtoUtils.encodeDateOrNull(item.deletedAt),
    vectorClock: item.vectorClock,
  );
}
