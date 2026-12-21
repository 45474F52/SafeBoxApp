import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/domain/entities/hotkey_config.dart';
import 'package:safebox/domain/entities/hotkeys_defaults.dart';

part 'hotkey_config_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class HotKeyConfigDto {
  const HotKeyConfigDto({this.modifiers, this.keyCode, this.keyLabel});

  factory HotKeyConfigDto.fromJson(Map<String, dynamic> json) =>
      _$HotKeyConfigDtoFromJson(json);

  final List<String>? modifiers;
  final int? keyCode;
  final String? keyLabel;

  Map<String, dynamic> toJson() => _$HotKeyConfigDtoToJson(this);
}

abstract final class HotKeyConfigMapper {
  /// null — невалидный конфиг, вызывающий код подставит дефолт.
  static HotKeyConfig? toEntity(HotKeyConfigDto dto) {
    final keyCode = dto.keyCode;
    final keyLabel = dto.keyLabel;
    if (keyCode == null || keyLabel == null || keyLabel.isEmpty) return null;
    final modifiers = <HotkeyModifier>{
      for (final name in dto.modifiers ?? const <String>[])
        for (final value in HotkeyModifier.values)
          if (value.name == name) value,
    };
    final config = HotKeyConfig(
      modifiers: modifiers,
      keyCode: keyCode,
      keyLabel: keyLabel,
    );
    return config.isValid ? config : null;
  }

  static HotKeyConfigDto fromEntity(HotKeyConfig config) => HotKeyConfigDto(
    modifiers: config.modifiers.map((m) => m.name).toList(),
    keyCode: config.keyCode,
    keyLabel: config.keyLabel,
  );
}
