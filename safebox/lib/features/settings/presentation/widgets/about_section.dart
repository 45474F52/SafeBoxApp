import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/utils/app_version.dart';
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
          subtitle: Text(l10n.settingsVersion(AppVersion.value)),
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
}
