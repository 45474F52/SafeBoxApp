import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/settings/application/third_party_licenses.dart';
import 'package:safebox/features/settings/presentation/widgets/about_links.dart';
import 'package:safebox/features/settings/presentation/widgets/contacts_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/license_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';

/// advanced = false: версия, разработчик, контакты.
/// advanced = true: репозиторий, лицензия, сторонние лицензии.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key, this.advanced = false});

  final bool advanced;

  @override
  Widget build(BuildContext context) {
    final children = advanced
        ? <Widget>[
            ListTile(
              leading: const Icon(Icons.code),
              title: Text(context.l10n.settingsRepository),
              subtitle: Text(context.l10n.settingsRepositoryHint),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => _openLink(context, AboutLinks.repository),
            ),
            ListTile(
              leading: const Icon(Icons.gavel_outlined),
              title: Text(context.l10n.settingsLicense),
              subtitle: Text(context.l10n.settingsLicenseValue),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showLicense(context),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(context.l10n.settingsThirdPartyLicenses),
              subtitle: Text(context.l10n.settingsThirdPartyLicensesHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showThirdPartyLicenses(context),
            ),
          ]
        : <Widget>[
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(context.l10n.appName),
              subtitle: Text(
                context.l10n.settingsVersion(_buildVersionText(context.l10n)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(context.l10n.settingsDeveloper),
              subtitle: Text(context.l10n.settingsDeveloperValue),
            ),
            ListTile(
              leading: const Icon(Icons.alternate_email),
              title: Text(context.l10n.settingsContacts),
              subtitle: Text(context.l10n.settingsContactsHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showContacts(context),
            ),
          ];

    return SettingsSection(
      title: context.l10n.settingsAboutSection,
      children: children,
    );
  }

  Future<void> _openLink(BuildContext context, String url) async {
    bool ok = false;
    try {
      ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) {
      showSettingsMessage(context, context.l10n.settingsLinkError);
    }
  }

  Future<void> _showContacts(BuildContext context) async {
    final url = await showDialog<String>(
      context: context,
      builder: (_) => const ContactsDialog(),
    );
    if (url == null || !context.mounted) return;
    await _openLink(context, url);
  }

  Future<void> _showLicense(BuildContext context) async {
    final String text;
    try {
      text = await rootBundle.loadString('assets/files/LICENSE');
    } catch (_) {
      if (context.mounted) {
        showSettingsMessage(context, context.l10n.settingsLicenseLoadError);
      }
      return;
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => LicenseDialog(text: text),
    );
  }

  Future<void> _showThirdPartyLicenses(BuildContext context) async {
    await ensureThirdPartyLicensesLoaded();
    if (!context.mounted) return;
    showLicensePage(
      context: context,
      applicationName: context.l10n.appName,
      applicationVersion: _buildVersionText(context.l10n),
      applicationLegalese: context.l10n.settingsLicenseValue,
    );
  }

  static String _buildVersionText(AppLocalizations l10n) {
    final first = appBuildName ?? l10n.unknown;
    if (appBuildNumber == null || first == l10n.unknown) return first;
    return '$first + $appBuildNumber';
  }
}
