import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/domain/entities/paired_device.dart';

part 'paired_device_dto.g.dart';

@JsonSerializable()
final class PairedDeviceDto {
  const PairedDeviceDto({
    required this.fingerprint,
    required this.alias,
    required this.publicKey,
    required this.pairedAt,
    this.lastSeenAt,
  });

  factory PairedDeviceDto.fromJson(Map<String, dynamic> json) =>
      _$PairedDeviceDtoFromJson(json);

  final String fingerprint;
  final String alias;
  final String publicKey;
  final DateTime pairedAt;
  final DateTime? lastSeenAt;

  Map<String, dynamic> toJson() => _$PairedDeviceDtoToJson(this);
}

@JsonSerializable()
final class PairedDevicesFileDto {
  const PairedDevicesFileDto({required this.version, required this.devices});

  factory PairedDevicesFileDto.fromJson(Map<String, dynamic> json) =>
      _$PairedDevicesFileDtoFromJson(json);

  final int version;
  final List<PairedDeviceDto> devices;

  Map<String, dynamic> toJson() => _$PairedDevicesFileDtoToJson(this);
}

extension PairedDeviceDtoMapper on PairedDeviceDto {
  PairedDevice toEntity() => PairedDevice(
    fingerprint: fingerprint,
    alias: alias,
    publicKeyBase64: publicKey,
    pairedAt: pairedAt,
    lastSeenAt: lastSeenAt,
  );
}

extension PairedDeviceMapper on PairedDevice {
  PairedDeviceDto toDto() => PairedDeviceDto(
    fingerprint: fingerprint,
    alias: alias,
    publicKey: publicKeyBase64,
    pairedAt: pairedAt,
    lastSeenAt: lastSeenAt,
  );
}
