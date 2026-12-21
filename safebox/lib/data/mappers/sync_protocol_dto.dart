import 'package:json_annotation/json_annotation.dart';

part 'sync_protocol_dto.g.dart';

/// UDP-анонс (порт 53317, группа 224.0.0.167).
@JsonSerializable()
final class DiscoveryAnnouncementDto {
  const DiscoveryAnnouncementDto({
    required this.alias,
    required this.deviceIcon,
    required this.version,
    required this.port,
    required this.fingerprint,
  });

  factory DiscoveryAnnouncementDto.fromJson(Map<String, dynamic> json) =>
      _$DiscoveryAnnouncementDtoFromJson(json);

  final String alias;
  final String deviceIcon;
  final String version;
  final int port;
  final String fingerprint;

  Map<String, dynamic> toJson() => _$DiscoveryAnnouncementDtoToJson(this);
}

@JsonSerializable()
final class SyncInfoDto {
  const SyncInfoDto({
    required this.alias,
    required this.deviceIcon,
    required this.version,
    required this.fingerprint,
  });

  factory SyncInfoDto.fromJson(Map<String, dynamic> json) =>
      _$SyncInfoDtoFromJson(json);

  final String alias;
  final String deviceIcon;
  final String version;
  final String fingerprint;

  Map<String, dynamic> toJson() => _$SyncInfoDtoToJson(this);
}

@JsonSerializable()
final class PairInitRequestDto {
  const PairInitRequestDto({
    required this.sessionId,
    required this.publicKey,
    required this.fingerprint,
    required this.alias,
    required this.deviceIcon,
    required this.nonce,
    required this.port,
    required this.version,
  });

  factory PairInitRequestDto.fromJson(Map<String, dynamic> json) =>
      _$PairInitRequestDtoFromJson(json);

  final String sessionId;
  final String publicKey;
  final String fingerprint;
  final String alias;
  final String deviceIcon;
  final String nonce;

  /// HTTP-порт инициатора (для обратного обмена).
  final int port;
  final String version;

  Map<String, dynamic> toJson() => _$PairInitRequestDtoToJson(this);
}

@JsonSerializable()
final class PairInitResponseDto {
  const PairInitResponseDto({
    required this.sessionId,
    required this.publicKey,
    required this.fingerprint,
    required this.alias,
    required this.deviceIcon,
    required this.nonce,
    required this.status,
  });

  factory PairInitResponseDto.fromJson(Map<String, dynamic> json) =>
      _$PairInitResponseDtoFromJson(json);

  final String sessionId;
  final String publicKey;
  final String fingerprint;
  final String alias;
  final String deviceIcon;
  final String nonce;

  /// 'pending' | 'paired'. SAS по сети НЕ передаётся.
  final String status;

  Map<String, dynamic> toJson() => _$PairInitResponseDtoToJson(this);
}

@JsonSerializable()
final class PairConfirmRequestDto {
  const PairConfirmRequestDto({required this.sessionId, required this.sas});

  factory PairConfirmRequestDto.fromJson(Map<String, dynamic> json) =>
      _$PairConfirmRequestDtoFromJson(json);

  final String sessionId;
  final String sas;

  Map<String, dynamic> toJson() => _$PairConfirmRequestDtoToJson(this);
}

@JsonSerializable()
final class PairStatusDto {
  const PairStatusDto({required this.status});

  factory PairStatusDto.fromJson(Map<String, dynamic> json) =>
      _$PairStatusDtoFromJson(json);

  /// 'pending' | 'paired' | 'rejected' | 'expired'.
  final String status;

  Map<String, dynamic> toJson() => _$PairStatusDtoToJson(this);
}

@JsonSerializable()
final class PairSessionRequestDto {
  const PairSessionRequestDto({required this.sessionId});

  factory PairSessionRequestDto.fromJson(Map<String, dynamic> json) =>
      _$PairSessionRequestDtoFromJson(json);

  final String sessionId;

  Map<String, dynamic> toJson() => _$PairSessionRequestDtoToJson(this);
}

/// Конверт зашифрованного тела /api/sync.
@JsonSerializable()
final class SyncEnvelopeDto {
  const SyncEnvelopeDto({
    required this.sessionId,
    required this.fingerprint,
    required this.iv,
    required this.data,
  });

  factory SyncEnvelopeDto.fromJson(Map<String, dynamic> json) =>
      _$SyncEnvelopeDtoFromJson(json);

  final String sessionId;
  final String fingerprint;
  final String iv;
  final String data;

  Map<String, dynamic> toJson() => _$SyncEnvelopeDtoToJson(this);
}

@JsonSerializable()
final class SyncRequestBodyDto {
  const SyncRequestBodyDto({required this.revision});

  factory SyncRequestBodyDto.fromJson(Map<String, dynamic> json) =>
      _$SyncRequestBodyDtoFromJson(json);

  final int revision;

  Map<String, dynamic> toJson() => _$SyncRequestBodyDtoToJson(this);
}

@JsonSerializable()
final class SyncResponseBodyDto {
  const SyncResponseBodyDto({required this.status, required this.revision});

  factory SyncResponseBodyDto.fromJson(Map<String, dynamic> json) =>
      _$SyncResponseBodyDtoFromJson(json);

  final String status;
  final int revision;

  Map<String, dynamic> toJson() => _$SyncResponseBodyDtoToJson(this);
}

@JsonSerializable()
final class SyncErrorDto {
  const SyncErrorDto({required this.error});

  factory SyncErrorDto.fromJson(Map<String, dynamic> json) =>
      _$SyncErrorDtoFromJson(json);

  final String error;

  Map<String, dynamic> toJson() => _$SyncErrorDtoToJson(this);
}
