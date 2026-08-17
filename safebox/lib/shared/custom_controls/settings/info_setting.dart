import 'package:flutter/material.dart';
import 'package:safebox/shared/custom_controls/settings/settings_item.dart';
import 'package:url_launcher/url_launcher.dart';

class InfoSetting extends SettingsItem<void> {
  final String? url;

  const InfoSetting({
    super.key,
    this.url,
    required super.title,
    required super.subtitle,
    required super.onInteract,
  }) : super(
    enabled: true,
    visible: true,
    disableTitle: null,
    disableReason: null,
  );

  @override
  Widget externalWidgets(Widget child) {
    return IgnorePointer(
      child: child,
    );
  }

  @override
  Widget buildSetting(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: () async {
        if (url != null && url!.isNotEmpty) {
          final uri = Uri.tryParse(url!);
          if (uri != null) {
            await launchUrl(uri);
          }
        }
      },
    );
  }
}