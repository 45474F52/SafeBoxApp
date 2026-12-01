import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/domain/entities/generator_defaults.dart';

part 'generator_defaults_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class GeneratorDefaultsDto {
  const GeneratorDefaultsDto({
    this.length,
    this.lowercase,
    this.uppercase,
    this.digits,
    this.symbols,
    this.excludeAmbiguous,
  });

  factory GeneratorDefaultsDto.fromJson(Map<String, dynamic> json) =>
      _$GeneratorDefaultsDtoFromJson(json);

  final int? length;
  final bool? lowercase;
  final bool? uppercase;
  final bool? digits;
  final bool? symbols;
  final bool? excludeAmbiguous;

  Map<String, dynamic> toJson() => _$GeneratorDefaultsDtoToJson(this);
}

abstract final class GeneratorDefaultsMapper {
  static GeneratorDefaults toEntity(GeneratorDefaultsDto dto) =>
      GeneratorDefaults(
        length: dto.length ?? 20,
        lowercase: dto.lowercase ?? true,
        uppercase: dto.uppercase ?? true,
        digits: dto.digits ?? true,
        symbols: dto.symbols ?? true,
        excludeAmbiguous: dto.excludeAmbiguous ?? false,
      );

  static GeneratorDefaultsDto fromEntity(GeneratorDefaults defaults) =>
      GeneratorDefaultsDto(
        length: defaults.length,
        lowercase: defaults.lowercase,
        uppercase: defaults.uppercase,
        digits: defaults.digits,
        symbols: defaults.symbols,
        excludeAmbiguous: defaults.excludeAmbiguous,
      );
}
