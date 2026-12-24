import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/shared/layout/dialog_tokens.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';

class BackupPasswordDialog extends StatefulWidget {
  const BackupPasswordDialog({super.key});

  @override
  State<BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<BackupPasswordDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.cloudBackupPasswordTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: DialogTokens.small),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.cloudBackupPasswordHint),
            const SizedBox(height: 16),
            AppSecureField(
              controller: _controller,
              label: context.l10n.cloudBackupPasswordTitle,
              onChanged: (_) => setState(() => _error = null),
              errorText: _error,
              autofocus: true,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (_controller.text.length < 8) {
              setState(() => _error = context.l10n.cloudBackupPasswordTooShort);
              return;
            }
            Navigator.of(context).pop(_controller.text);
          },
          child: Text(context.l10n.commonConfirm),
        ),
      ],
    );
  }
}
