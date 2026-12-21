// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_protocol_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DiscoveryAnnouncementDto _$DiscoveryAnnouncementDtoFromJson(
  Map<String, dynamic> json,
) => DiscoveryAnnouncementDto(
  alias: json['alias'] as String,
  deviceIcon: json['deviceIcon'] as String,
  version: json['version'] as String,
  port: (json['port'] as num).toInt(),
  fingerprint: json['fingerprint'] as String,
);

Map<String, dynamic> _$DiscoveryAnnouncementDtoToJson(
  DiscoveryAnnouncementDto instance,
) => <String, dynamic>{
  'alias': instance.alias,
  'deviceIcon': instance.deviceIcon,
  'version': instance.version,
  'port': instance.port,
  'fingerprint': instance.fingerprint,
};

SyncInfoDto _$SyncInfoDtoFromJson(Map<String, dynamic> json) => SyncInfoDto(
  alias: json['alias'] as String,
  deviceIcon: json['deviceIcon'] as String,
  version: json['version'] as String,
  fingerprint: json['fingerprint'] as String,
);

Map<String, dynamic> _$SyncInfoDtoToJson(SyncInfoDto instance) =>
    <String, dynamic>{
      'alias': instance.alias,
      'deviceIcon': instance.deviceIcon,
      'version': instance.version,
      'fingerprint': instance.fingerprint,
    };

PairInitRequestDto _$PairInitRequestDtoFromJson(Map<String, dynamic> json) =>
    PairInitRequestDto(
      sessionId: json['sessionId'] as String,
      publicKey: json['publicKey'] as String,
      fingerprint: json['fingerprint'] as String,
      alias: json['alias'] as String,
      deviceIcon: json['deviceIcon'] as String,
      nonce: json['nonce'] as String,
      port: (json['port'] as num).toInt(),
      version: json['version'] as String,
    );

Map<String, dynamic> _$PairInitRequestDtoToJson(PairInitRequestDto instance) =>
    <String, dynamic>{
      'sessionId': instance.sessionId,
      'publicKey': instance.publicKey,
      'fingerprint': instance.fingerprint,
      'alias': instance.alias,
      'deviceIcon': instance.deviceIcon,
      'nonce': instance.nonce,
      'port': instance.port,
      'version': instance.version,
    };

PairInitResponseDto _$PairInitResponseDtoFromJson(Map<String, dynamic> json) =>
    PairInitResponseDto(
      sessionId: json['sessionId'] as String,
      publicKey: json['publicKey'] as String,
      fingerprint: json['fingerprint'] as String,
      alias: json['alias'] as String,
      deviceIcon: json['deviceIcon'] as String,
      nonce: json['nonce'] as String,
      status: json['status'] as String,
    );

Map<String, dynamic> _$PairInitResponseDtoToJson(
  PairInitResponseDto instance,
) => <String, dynamic>{
  'sessionId': instance.sessionId,
  'publicKey': instance.publicKey,
  'fingerprint': instance.fingerprint,
  'alias': instance.alias,
  'deviceIcon': instance.deviceIcon,
  'nonce': instance.nonce,
  'status': instance.status,
};

PairConfirmRequestDto _$PairConfirmRequestDtoFromJson(
  Map<String, dynamic> json,
) => PairConfirmRequestDto(
  sessionId: json['sessionId'] as String,
  sas: json['sas'] as String,
);

Map<String, dynamic> _$PairConfirmRequestDtoToJson(
  PairConfirmRequestDto instance,
) => <String, dynamic>{'sessionId': instance.sessionId, 'sas': instance.sas};

PairStatusDto _$PairStatusDtoFromJson(Map<String, dynamic> json) =>
    PairStatusDto(status: json['status'] as String);

Map<String, dynamic> _$PairStatusDtoToJson(PairStatusDto instance) =>
    <String, dynamic>{'status': instance.status};

PairSessionRequestDto _$PairSessionRequestDtoFromJson(
  Map<String, dynamic> json,
) => PairSessionRequestDto(sessionId: json['sessionId'] as String);

Map<String, dynamic> _$PairSessionRequestDtoToJson(
  PairSessionRequestDto instance,
) => <String, dynamic>{'sessionId': instance.sessionId};

SyncEnvelopeDto _$SyncEnvelopeDtoFromJson(Map<String, dynamic> json) =>
    SyncEnvelopeDto(
      sessionId: json['sessionId'] as String,
      fingerprint: json['fingerprint'] as String,
      iv: json['iv'] as String,
      data: json['data'] as String,
    );

Map<String, dynamic> _$SyncEnvelopeDtoToJson(SyncEnvelopeDto instance) =>
    <String, dynamic>{
      'sessionId': instance.sessionId,
      'fingerprint': instance.fingerprint,
      'iv': instance.iv,
      'data': instance.data,
    };

SyncRequestBodyDto _$SyncRequestBodyDtoFromJson(Map<String, dynamic> json) =>
    SyncRequestBodyDto(revision: (json['revision'] as num).toInt());

Map<String, dynamic> _$SyncRequestBodyDtoToJson(SyncRequestBodyDto instance) =>
    <String, dynamic>{'revision': instance.revision};

SyncResponseBodyDto _$SyncResponseBodyDtoFromJson(Map<String, dynamic> json) =>
    SyncResponseBodyDto(
      status: json['status'] as String,
      revision: (json['revision'] as num).toInt(),
    );

Map<String, dynamic> _$SyncResponseBodyDtoToJson(
  SyncResponseBodyDto instance,
) => <String, dynamic>{
  'status': instance.status,
  'revision': instance.revision,
};

SyncErrorDto _$SyncErrorDtoFromJson(Map<String, dynamic> json) =>
    SyncErrorDto(error: json['error'] as String);

Map<String, dynamic> _$SyncErrorDtoToJson(SyncErrorDto instance) =>
    <String, dynamic>{'error': instance.error};
