import 'package:flutter/material.dart';
import 'package:safebox/shared/custom_controls/settings/settings_item.dart';

class BooleanSetting extends SettingsItem<bool> {
  final bool value;

  const BooleanSetting({
    super.key,
    required this.value,
    required super.title,
    required super.onInteract,
    super.enabled = true,
    super.visible = true,
    super.subtitle = '',
    super.disableTitle,
    super.disableReason,
  });
  
  @override
  Widget buildSetting(BuildContext context) {
    return SwitchListTile(
      value: value,
      onChanged: onInteract,
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}