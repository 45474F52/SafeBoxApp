import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/data/mappers/dto_utils.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/sync/vector_clock.dart';

part 'password_item_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class PasswordItemDto {
  const PasswordItemDto({
    required this.id,
    this.login,
    required this.password,
    this.url,
    this.title,
    this.notes,
    this.totpSeed,
    this.tags,
    this.favorite,
    this.strengthScore,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.vectorClock,
  });

  factory PasswordItemDto.fromJson(Map<String, dynamic> json) =>
      _$PasswordItemDtoFromJson(json);

  final String id;
  final String? login;
  final String password;
  final String? url;
  final String? title;
  final String? notes;
  final String? totpSeed;
  final List<String>? tags;
  final bool? favorite;
  final double? strengthScore;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  final Map<String, int>? vectorClock;

  Map<String, dynamic> toJson() => _$PasswordItemDtoToJson(this);
}

abstract final class PasswordItemMapper {
  static PasswordItem toEntity(PasswordItemDto dto) => PasswordItem(
    id: dto.id,
    login: dto.login ?? '',
    password: Sensitive(dto.password),
    url: dto.url ?? '',
    title: dto.title ?? '',
    notes: dto.notes == null ? null : Sensitive(dto.notes!),
    totpSeed: dto.totpSeed == null ? null : Sensitive(dto.totpSeed!),
    tags: dto.tags ?? const [],
    favorite: dto.favorite ?? false,
    strengthScore: dto.strengthScore ?? 0,
    createdAt: DtoUtils.requiredDate(dto.createdAt),
    updatedAt: DtoUtils.requiredDate(dto.updatedAt),
    deletedAt: DtoUtils.dateOrNull(dto.deletedAt),
    vectorClock: VectorClock.sanitize(dto.vectorClock),
  );

  static PasswordItemDto fromEntity(PasswordItem item) => PasswordItemDto(
    id: item.id,
    login: item.login,
    password: item.password.value,
    url: item.url,
    title: item.title,
    notes: item.notes?.value,
    totpSeed: item.totpSeed?.value,
    tags: item.tags,
    favorite: item.favorite,
    strengthScore: item.strengthScore,
    createdAt: DtoUtils.encodeDate(item.createdAt),
    updatedAt: DtoUtils.encodeDate(item.updatedAt),
    deletedAt: DtoUtils.encodeDateOrNull(item.deletedAt),
    vectorClock: item.vectorClock,
  );
}
