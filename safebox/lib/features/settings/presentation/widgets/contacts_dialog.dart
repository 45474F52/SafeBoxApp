import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/settings/presentation/widgets/about_links.dart';
import 'package:safebox/shared/layout/dialog_tokens.dart';

class ContactsDialog extends StatelessWidget {
  const ContactsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.settingsContacts),
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: DialogTokens.small),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: Text(context.l10n.settingsContactEmail),
              subtitle: const Text(AboutLinks.email),
              onTap: () => Navigator.of(context).pop(AboutLinks.emailUrl),
            ),
            ListTile(
              leading: const Icon(Icons.send_outlined),
              title: Text(context.l10n.settingsContactTelegram),
              subtitle: Text('@${AboutLinks.telegramHandle}'),
              onTap: () => Navigator.of(context).pop(AboutLinks.telegramUrl),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(context.l10n.settingsContactWebsite),
              subtitle: const Text(AboutLinks.website),
              onTap: () => Navigator.of(context).pop(AboutLinks.website),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
      ],
    );
  }
}
