// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hotkey_config_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HotKeyConfigDto _$HotKeyConfigDtoFromJson(Map<String, dynamic> json) =>
    HotKeyConfigDto(
      modifiers: (json['modifiers'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      keyCode: (json['keyCode'] as num?)?.toInt(),
      keyLabel: json['keyLabel'] as String?,
    );

Map<String, dynamic> _$HotKeyConfigDtoToJson(HotKeyConfigDto instance) =>
    <String, dynamic>{
      'modifiers': ?instance.modifiers,
      'keyCode': ?instance.keyCode,
      'keyLabel': ?instance.keyLabel,
    };
