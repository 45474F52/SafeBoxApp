import 'package:safebox/domain/entities/hotkey_config.dart';
import 'package:safebox/domain/entities/hotkey_action.dart';

abstract final class HotkeysDefaults {
  static const Map<HotkeyAction, HotKeyConfig> configs = {
    HotkeyAction.lockVault: HotKeyConfig(
      modifiers: {HotkeyModifier.control, HotkeyModifier.shift},
      keyCode: 0x0007000F, // Key L
      keyLabel: 'L',
    ),
    HotkeyAction.newEntry: HotKeyConfig(
      modifiers: {HotkeyModifier.control},
      keyCode: 0x00070011, // Key N
      keyLabel: 'N',
    ),
    HotkeyAction.focusSearch: HotKeyConfig(
      modifiers: {HotkeyModifier.control, HotkeyModifier.shift},
      keyCode: 0x00070009, // Key F
      keyLabel: 'F',
    ),
    HotkeyAction.showWindow: HotKeyConfig(
      modifiers: {HotkeyModifier.control, HotkeyModifier.shift},
      keyCode: 0x00070012, // Key O
      keyLabel: 'O',
    ),
    HotkeyAction.goBack: HotKeyConfig(
      modifiers: {HotkeyModifier.alt},
      keyCode: 0x00070050, // Arrow Left
      keyLabel: '←',
    ),
  };
}

extension HotKeyConfigX on HotKeyConfig {
  /// Shift в одиночку — не хоткей: нужен Ctrl/Alt/Meta.
  bool get isValid =>
      keyCode > 0 &&
      keyLabel.isNotEmpty &&
      modifiers.any(
        (m) =>
            m == HotkeyModifier.control ||
            m == HotkeyModifier.alt ||
            m == HotkeyModifier.meta,
      );

  /// Сигнатура для поиска конфликтов (keyLabel не участвует).
  String get signature {
    final mods = modifiers.map((m) => m.name).toList()..sort();
    return '${mods.join('+')}|$keyCode';
  }
}

extension ShortcutMapX on Map<HotkeyAction, HotKeyConfig> {
  /// Действие, уже занявшее сочетание (кроме [except]).
  HotkeyAction? conflictFor(HotKeyConfig config, {HotkeyAction? except}) {
    for (final entry in entries) {
      if (entry.key == except) continue;
      if (entry.value.signature == config.signature) return entry.key;
    }
    return null;
  }
}
