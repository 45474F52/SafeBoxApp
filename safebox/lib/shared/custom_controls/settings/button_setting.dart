import 'package:flutter/material.dart';
import 'package:safebox/shared/custom_controls/settings/settings_item.dart';

class ButtonSetting extends SettingsItem<void> {
  final Icon? trailingIcon;
  final TextStyle? titleStyle;

  const ButtonSetting({
    super.key,
    required super.title,
    super.subtitle = '',
    super.enabled = true,
    super.visible = true,
    super.disableTitle,
    super.disableReason,
    required super.onInteract,
    this.trailingIcon,
    this.titleStyle,
  });
  
  @override
  Widget buildSetting(BuildContext context) {
    return ListTile(
      title: Text(title, style: titleStyle),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
      trailing: trailingIcon,
      onTap: () => onInteract(null),
    );
  }
}