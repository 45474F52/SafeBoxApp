import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/hotkey_config.dart';
import 'package:safebox/domain/entities/hotkeys_defaults.dart';
import 'package:safebox/features/settings/presentation/hotkey_labels.dart';
import 'package:safebox/shared/layout/dialog_tokens.dart';

class HotkeyRecordDialog extends StatefulWidget {
  const HotkeyRecordDialog({super.key, this.initial});
  final HotKeyConfig? initial;

  @override
  State<HotkeyRecordDialog> createState() => _HotkeyRecordDialogState();
}

class _HotkeyRecordDialogState extends State<HotkeyRecordDialog> {
  static final _modifierKeys = <PhysicalKeyboardKey>{
    PhysicalKeyboardKey.controlLeft,
    PhysicalKeyboardKey.controlRight,
    PhysicalKeyboardKey.shiftLeft,
    PhysicalKeyboardKey.shiftRight,
    PhysicalKeyboardKey.altLeft,
    PhysicalKeyboardKey.altRight,
    PhysicalKeyboardKey.metaLeft,
    PhysicalKeyboardKey.metaRight,
  };
  HotKeyConfig? _captured;
  Set<HotkeyModifier> _pressed = {};
  bool _modifierMissing = false;

  Set<HotkeyModifier> _currentModifiers() {
    final pressed = HardwareKeyboard.instance.physicalKeysPressed;
    return {
      if (pressed.contains(PhysicalKeyboardKey.controlLeft) ||
          pressed.contains(PhysicalKeyboardKey.controlRight))
        HotkeyModifier.control,
      if (pressed.contains(PhysicalKeyboardKey.shiftLeft) ||
          pressed.contains(PhysicalKeyboardKey.shiftRight))
        HotkeyModifier.shift,
      if (pressed.contains(PhysicalKeyboardKey.altLeft) ||
          pressed.contains(PhysicalKeyboardKey.altRight))
        HotkeyModifier.alt,
      if (pressed.contains(PhysicalKeyboardKey.metaLeft) ||
          pressed.contains(PhysicalKeyboardKey.metaRight))
        HotkeyModifier.meta,
    };
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) {
      setState(() => _pressed = _currentModifiers());
      return KeyEventResult.handled;
    }
    if (event is KeyRepeatEvent) return KeyEventResult.handled;
    final modifiers = _currentModifiers();
    if (_modifierKeys.contains(event.physicalKey)) {
      setState(() => _pressed = modifiers);
      return KeyEventResult.handled;
    }
    if (event.physicalKey == PhysicalKeyboardKey.escape && modifiers.isEmpty) {
      Navigator.of(context).pop();
      return KeyEventResult.handled;
    }
    final config = HotKeyConfig(
      modifiers: modifiers,
      keyCode: event.physicalKey.usbHidUsage,
      keyLabel: hotkeyPhysicalKeyLabel(event.physicalKey),
    );
    setState(() {
      _pressed = modifiers;
      _modifierMissing = !config.isValid;
      _captured = config.isValid ? config : null;
    });
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final theme = Theme.of(context);
    final preview = _captured != null
        ? hotkeyComboLabel(_captured!)
        : _pressed.isEmpty
        ? s.hotkeyRecordHint
        : '${_pressed.map(hotkeyModifierLabel).join(' + ')} + …';
    return AlertDialog(
      title: Text(s.hotkeyRecordTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: DialogTokens.small),
        child: Focus(
          autofocus: true,
          onKeyEvent: _onKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.initial != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${s.hotkeyCurrent}: ${hotkeyComboLabel(widget.initial!)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              Text(preview, style: theme.textTheme.titleMedium),
              if (_modifierMissing)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    s.hotkeyModifierRequired,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: _captured == null
              ? null
              : () => Navigator.of(context).pop(_captured),
          child: Text(MaterialLocalizations.of(context).saveButtonLabel),
        ),
      ],
    );
  }
}
