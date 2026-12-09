import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SettingsSection(
      title: l10n.settingsAboutSection,
      children: [
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: Text(l10n.appName),
          subtitle: Text(l10n.settingsVersion(_buildVersionText(l10n))),
        ),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(l10n.settingsDeveloper),
          subtitle: Text(l10n.settingsDeveloperValue),
        ),
        ListTile(
          leading: const Icon(Icons.gavel_outlined),
          title: Text(l10n.settingsLicense),
          subtitle: Text(l10n.settingsLicenseValue),
        ),
      ],
    );
  }

  static String _buildVersionText(AppLocalizations l10n) {
    final first = appBuildName ?? l10n.unknown;
    if (appBuildNumber == null || first == l10n.unknown) return first;
    return '$first + $appBuildNumber';
  }
}
