import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';

/// Показывает текст лицензии (MIT). Текст — юридический документ, не UI-строка,
/// поэтому лежит в assets/files/LICENSE и не локализуется.
class LicenseDialog extends StatelessWidget {
  const LicenseDialog({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.settingsLicense),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: SelectableText(
            text,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.commonClose),
        ),
      ],
    );
  }
}
