import 'package:flutter/material.dart';
import 'package:safebox/shared/custom_controls/settings/settings_item.dart';

class IterableSetting<T> extends SettingsItem<T> {
  final String identifier;
  final T initialValue;
  final List<T> items;
  final String Function(T item) getItemAlias;
  final EdgeInsets padding;

  const IterableSetting({
    super.key,
    required super.title,
    required super.onInteract,
    super.subtitle = '',
    super.enabled = true,
    super.visible = true,
    super.disableTitle,
    super.disableReason,
    required this.identifier,
    required this.initialValue,
    required this.getItemAlias,
    required this.items,
    required this.padding,
  });
    
  @override
  Widget buildSetting(BuildContext context) {
    return Padding(
      padding: padding,
      child: DropdownButtonFormField(
        key: ValueKey(identifier),
        initialValue: initialValue,
        items: items.map((i) {
          return DropdownMenuItem(
            value: i,
            child: Text(getItemAlias(i))
          );
        }).toList(),
        onChanged: onInteract,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: title,
        ),
      ),
    );
  }
}