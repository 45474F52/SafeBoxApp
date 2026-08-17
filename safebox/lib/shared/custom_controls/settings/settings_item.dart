import 'package:flutter/material.dart';
import 'package:safebox/shared/custom_controls/disabled_widget.dart';

abstract class SettingsItem<T> extends StatefulWidget {
  final String title;
  final String subtitle;
  final void Function(T? value) onInteract;
  final bool enabled;
  final bool visible;
  final String? disableTitle;
  final String? disableReason;

  const SettingsItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onInteract,
    required this.enabled,
    required this.visible,
    required this.disableTitle,
    required this.disableReason,
  });

  Widget buildSetting(BuildContext context);

  Widget externalWidgets(Widget child) {
    return Visibility(
      visible: visible,
        child: DisabledWidget(
        isActive: enabled,
        text: disableTitle ?? '',
        description: disableReason ?? '',
        useBottomPadding: false,
        child: child,
      ),
    );
  }

  @override
  State<StatefulWidget> createState() => _SettingsItemState<T>();
}

class _SettingsItemState<T> extends State<SettingsItem<T>> {
  @override
  Widget build(BuildContext context) =>
      widget.externalWidgets(widget.buildSetting(context));
}