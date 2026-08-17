import 'package:flutter/material.dart';
import 'package:safebox/shared/custom_controls/settings/settings_item.dart';

class SettingsGroup extends StatefulWidget {
  final Icon titleIcon;
  final String titleText;
  final List<SettingsItem> children;
  final double bottomPadding;

  const SettingsGroup({
    super.key,
    required this.titleIcon,
    required this.titleText,
    required this.children,
    this.bottomPadding = 24.0,
  });

  @override
  State<StatefulWidget> createState() => _SettingsGroupState();
}

class _SettingsGroupState extends State<SettingsGroup> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            widget.titleIcon,
            const SizedBox(width: 8.0),
            Text(
              widget.titleText,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16.0),
            ),
          ],
        ),
        const Divider(),
        ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: widget.children,
        ),
        SizedBox(height: widget.bottomPadding),
      ],
    );
  }
}
