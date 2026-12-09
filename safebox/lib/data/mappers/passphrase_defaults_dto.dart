import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/domain/entities/passphrase_defaults.dart';

part 'passphrase_defaults_dto.g.dart';

@JsonSerializable(includeIfNull: false)
final class PassphraseDefaultsDto {
  const PassphraseDefaultsDto({
    this.wordCount,
    this.separator,
    this.capitalize,
    this.addNumber,
  });

  factory PassphraseDefaultsDto.fromJson(Map<String, dynamic> json) =>
      _$PassphraseDefaultsDtoFromJson(json);

  final int? wordCount;
  final String? separator;
  final bool? capitalize;
  final bool? addNumber;

  Map<String, dynamic> toJson() => _$PassphraseDefaultsDtoToJson(this);
}

abstract final class PassphraseDefaultsMapper {
  static const _separators = {'-', ' ', '.', ','};

  /// Fallback-дефолты обязательны: старый файл настроек без этих ключей.
  static PassphraseDefaults toEntity(PassphraseDefaultsDto dto) =>
      PassphraseDefaults(
        wordCount: (dto.wordCount ?? 6).clamp(4, 8),
        separator: _separators.contains(dto.separator) ? dto.separator! : '-',
        capitalize: dto.capitalize ?? true,
        addNumber: dto.addNumber ?? true,
      );

  static PassphraseDefaultsDto fromEntity(PassphraseDefaults e) =>
      PassphraseDefaultsDto(
        wordCount: e.wordCount,
        separator: e.separator,
        capitalize: e.capitalize,
        addNumber: e.addNumber,
      );
}
