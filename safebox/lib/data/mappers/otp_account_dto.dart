import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/data/mappers/dto_utils.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/sync/vector_clock.dart';

part 'otp_account_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class OtpAccountDto {
  const OtpAccountDto({
    required this.id,
    this.issuer,
    this.account,
    required this.secret,
    this.algorithm,
    this.digits,
    this.periodSeconds,
    this.tags,
    this.favorite,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.vectorClock,
  });

  factory OtpAccountDto.fromJson(Map<String, dynamic> json) =>
      _$OtpAccountDtoFromJson(json);

  final String id;
  final String? issuer;
  final String? account;
  final String secret;
  final String? algorithm;
  final int? digits;
  final int? periodSeconds;
  final List<String>? tags;
  final bool? favorite;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  final Map<String, int>? vectorClock;

  Map<String, dynamic> toJson() => _$OtpAccountDtoToJson(this);
}

abstract final class OtpAccountMapper {
  static OtpAccount toEntity(OtpAccountDto dto) => OtpAccount(
    id: dto.id,
    issuer: dto.issuer ?? '',
    account: dto.account ?? '',
    secret: Sensitive(dto.secret),
    algorithm: DtoUtils.enumOr(
      OtpAlgorithm.values,
      dto.algorithm,
      OtpAlgorithm.sha1,
    ),
    digits: dto.digits ?? 6,
    periodSeconds: dto.periodSeconds ?? 30,
    tags: dto.tags ?? const [],
    favorite: dto.favorite ?? false,
    createdAt: DtoUtils.requiredDate(dto.createdAt),
    updatedAt: DtoUtils.requiredDate(dto.updatedAt),
    deletedAt: DtoUtils.dateOrNull(dto.deletedAt),
    vectorClock: VectorClock.sanitize(dto.vectorClock),
  );

  static OtpAccountDto fromEntity(OtpAccount item) => OtpAccountDto(
    id: item.id,
    issuer: item.issuer,
    account: item.account,
    secret: item.secret.value,
    algorithm: item.algorithm.name,
    digits: item.digits,
    periodSeconds: item.periodSeconds,
    tags: item.tags,
    favorite: item.favorite,
    createdAt: DtoUtils.encodeDate(item.createdAt),
    updatedAt: DtoUtils.encodeDate(item.updatedAt),
    deletedAt: DtoUtils.encodeDateOrNull(item.deletedAt),
    vectorClock: item.vectorClock,
  );
}
