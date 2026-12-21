import 'dart:io';

import 'package:flutter/services.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/hotkey_config.dart';
import 'package:safebox/domain/entities/hotkey_action.dart';

String hotkeyActionLabel(AppLocalizations s, HotkeyAction action) =>
    switch (action) {
      HotkeyAction.lockVault => s.lockVault,
      HotkeyAction.newEntry => s.hotkeyActionNewEntry,
      HotkeyAction.focusSearch => s.hotkeyActionFocusSearch,
      HotkeyAction.showWindow => s.hotkeyActionShowWindow,
      HotkeyAction.goBack => s.hotkeyActionGoBack,
    };

/// Имена клавиш-модификаторов не локализуются (надписи на кейкапах).
String hotkeyModifierLabel(HotkeyModifier modifier) => switch (modifier) {
  HotkeyModifier.control => 'Ctrl',
  HotkeyModifier.shift => 'Shift',
  HotkeyModifier.alt => 'Alt',
  HotkeyModifier.meta => Platform.isWindows ? 'Win' : 'Super',
};

/// "Ctrl + Shift + L"
String hotkeyComboLabel(HotKeyConfig config) {
  const order = [
    HotkeyModifier.control,
    HotkeyModifier.shift,
    HotkeyModifier.alt,
    HotkeyModifier.meta,
  ];
  return [
    for (final modifier in order)
      if (config.modifiers.contains(modifier)) hotkeyModifierLabel(modifier),
    config.keyLabel,
  ].join(' + ');
}

/// Метка по физической клавише — не зависит от раскладки.
String hotkeyPhysicalKeyLabel(PhysicalKeyboardKey key) {
  final special = <PhysicalKeyboardKey, String>{
    PhysicalKeyboardKey.arrowLeft: '←',
    PhysicalKeyboardKey.arrowRight: '→',
    PhysicalKeyboardKey.arrowUp: '↑',
    PhysicalKeyboardKey.arrowDown: '↓',
    PhysicalKeyboardKey.space: 'Space',
    PhysicalKeyboardKey.enter: 'Enter',
    PhysicalKeyboardKey.tab: 'Tab',
    PhysicalKeyboardKey.backspace: 'Backspace',
    PhysicalKeyboardKey.delete: 'Delete',
    PhysicalKeyboardKey.escape: 'Esc',
    PhysicalKeyboardKey.home: 'Home',
    PhysicalKeyboardKey.end: 'End',
    PhysicalKeyboardKey.pageUp: 'Page Up',
    PhysicalKeyboardKey.pageDown: 'Page Down',
    PhysicalKeyboardKey.insert: 'Insert',
  };
  final named = special[key];
  if (named != null) return named;
  final name = key.debugName ?? '';
  if (name.startsWith('Key ')) return name.substring(4);
  if (name.startsWith('Digit ')) return name.substring(6);
  if (name.startsWith('Numpad ')) return 'Num ${name.substring(7)}';
  return name.isEmpty ? '?' : name;
}
