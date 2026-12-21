// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paired_device_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PairedDeviceDto _$PairedDeviceDtoFromJson(Map<String, dynamic> json) =>
    PairedDeviceDto(
      fingerprint: json['fingerprint'] as String,
      alias: json['alias'] as String,
      deviceIcon: json['deviceIcon'] as String?,
      publicKey: json['publicKey'] as String,
      pairedAt: DateTime.parse(json['pairedAt'] as String),
      lastSeenAt: json['lastSeenAt'] == null
          ? null
          : DateTime.parse(json['lastSeenAt'] as String),
    );

Map<String, dynamic> _$PairedDeviceDtoToJson(PairedDeviceDto instance) =>
    <String, dynamic>{
      'fingerprint': instance.fingerprint,
      'alias': instance.alias,
      'deviceIcon': instance.deviceIcon,
      'publicKey': instance.publicKey,
      'pairedAt': instance.pairedAt.toIso8601String(),
      'lastSeenAt': instance.lastSeenAt?.toIso8601String(),
    };

PairedDevicesFileDto _$PairedDevicesFileDtoFromJson(
  Map<String, dynamic> json,
) => PairedDevicesFileDto(
  version: (json['version'] as num).toInt(),
  devices: (json['devices'] as List<dynamic>)
      .map((e) => PairedDeviceDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$PairedDevicesFileDtoToJson(
  PairedDevicesFileDto instance,
) => <String, dynamic>{
  'version': instance.version,
  'devices': instance.devices,
};
