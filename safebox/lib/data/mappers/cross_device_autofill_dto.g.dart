// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cross_device_autofill_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CrossDeviceAutofillLookupRequestDto
_$CrossDeviceAutofillLookupRequestDtoFromJson(Map<String, dynamic> json) =>
    CrossDeviceAutofillLookupRequestDto(
      url: json['url'] as String,
      requestId: json['requestId'] as String,
    );

Map<String, dynamic> _$CrossDeviceAutofillLookupRequestDtoToJson(
  CrossDeviceAutofillLookupRequestDto instance,
) => <String, dynamic>{'url': instance.url, 'requestId': instance.requestId};

CrossDeviceAutofillLookupResponseDto
_$CrossDeviceAutofillLookupResponseDtoFromJson(Map<String, dynamic> json) =>
    CrossDeviceAutofillLookupResponseDto(
      found: json['found'] as bool,
      id: json['id'] as String?,
      title: json['title'] as String?,
      login: json['login'] as String?,
      password: json['password'] as String?,
    );

Map<String, dynamic> _$CrossDeviceAutofillLookupResponseDtoToJson(
  CrossDeviceAutofillLookupResponseDto instance,
) => <String, dynamic>{
  'found': instance.found,
  'id': ?instance.id,
  'title': ?instance.title,
  'login': ?instance.login,
  'password': ?instance.password,
};
