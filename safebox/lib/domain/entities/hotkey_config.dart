import 'package:freezed_annotation/freezed_annotation.dart';

part 'hotkey_config.freezed.dart';

/// Собственный enum: domain не знает о hotkey_manager/Flutter.
enum HotkeyModifier { control, shift, alt, meta }

@freezed
abstract class HotKeyConfig with _$HotKeyConfig {
  const factory HotKeyConfig({
    required Set<HotkeyModifier> modifiers,

    /// USB HID usage физической клавиши (PhysicalKeyboardKey.usbHidUsage).
    required int keyCode,

    /// Человекочитаемая метка клавиши для UI ("L", "F5", "←").
    required String keyLabel,
  }) = _HotKeyConfig;
}
