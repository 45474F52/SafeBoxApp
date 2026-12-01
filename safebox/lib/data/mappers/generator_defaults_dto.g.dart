// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'generator_defaults_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GeneratorDefaultsDto _$GeneratorDefaultsDtoFromJson(
  Map<String, dynamic> json,
) => GeneratorDefaultsDto(
  length: (json['length'] as num?)?.toInt(),
  lowercase: json['lowercase'] as bool?,
  uppercase: json['uppercase'] as bool?,
  digits: json['digits'] as bool?,
  symbols: json['symbols'] as bool?,
  excludeAmbiguous: json['excludeAmbiguous'] as bool?,
);

Map<String, dynamic> _$GeneratorDefaultsDtoToJson(
  GeneratorDefaultsDto instance,
) => <String, dynamic>{
  'length': ?instance.length,
  'lowercase': ?instance.lowercase,
  'uppercase': ?instance.uppercase,
  'digits': ?instance.digits,
  'symbols': ?instance.symbols,
  'excludeAmbiguous': ?instance.excludeAmbiguous,
};
