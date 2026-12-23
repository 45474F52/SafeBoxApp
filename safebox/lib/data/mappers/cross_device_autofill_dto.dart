import 'package:json_annotation/json_annotation.dart';

part 'cross_device_autofill_dto.g.dart';

/// Plain JSON внутри AES-GCM sync-канала. url = только sanitized host.
@JsonSerializable(includeIfNull: false)
final class CrossDeviceAutofillLookupRequestDto {
  const CrossDeviceAutofillLookupRequestDto({
    required this.url,
    required this.requestId,
  });

  factory CrossDeviceAutofillLookupRequestDto.fromJson(
    Map<String, dynamic> json,
  ) => _$CrossDeviceAutofillLookupRequestDtoFromJson(json);

  final String url;
  final String requestId;

  Map<String, dynamic> toJson() =>
      _$CrossDeviceAutofillLookupRequestDtoToJson(this);

  @override
  String toString() =>
      'CrossDeviceAutofillLookupRequestDto(requestId: $requestId)';
}

@JsonSerializable(includeIfNull: false)
final class CrossDeviceAutofillLookupResponseDto {
  const CrossDeviceAutofillLookupResponseDto({
    required this.found,
    this.id,
    this.title,
    this.login,
    this.password,
  });

  factory CrossDeviceAutofillLookupResponseDto.fromJson(
    Map<String, dynamic> json,
  ) => _$CrossDeviceAutofillLookupResponseDtoFromJson(json);

  final bool found;
  final String? id;
  final String? title;
  final String? login;
  final String? password;

  Map<String, dynamic> toJson() =>
      _$CrossDeviceAutofillLookupResponseDtoToJson(this);

  @override
  String toString() => 'CrossDeviceAutofillLookupResponseDto(found: $found)';
}
