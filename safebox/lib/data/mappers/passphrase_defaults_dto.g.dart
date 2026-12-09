// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passphrase_defaults_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PassphraseDefaultsDto _$PassphraseDefaultsDtoFromJson(
  Map<String, dynamic> json,
) => PassphraseDefaultsDto(
  wordCount: (json['wordCount'] as num?)?.toInt(),
  separator: json['separator'] as String?,
  capitalize: json['capitalize'] as bool?,
  addNumber: json['addNumber'] as bool?,
);

Map<String, dynamic> _$PassphraseDefaultsDtoToJson(
  PassphraseDefaultsDto instance,
) => <String, dynamic>{
  'wordCount': ?instance.wordCount,
  'separator': ?instance.separator,
  'capitalize': ?instance.capitalize,
  'addNumber': ?instance.addNumber,
};
