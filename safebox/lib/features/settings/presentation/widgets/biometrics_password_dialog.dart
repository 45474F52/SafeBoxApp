import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';

/// Чистый UI: возвращает введённый мастер-пароль через pop.
class BiometricsPasswordDialog extends StatefulWidget {
  const BiometricsPasswordDialog({super.key});

  @override
  State<BiometricsPasswordDialog> createState() =>
      _BiometricsPasswordDialogState();
}

class _BiometricsPasswordDialogState extends State<BiometricsPasswordDialog> {
  final _controller = TextEditingController();
  bool _empty = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_controller.text.isEmpty) {
      setState(() => _empty = true);
      return;
    }
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.biometricsConfirmTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.biometricsConfirmMessage),
            const SizedBox(height: 16),
            AppSecureField(
              controller: _controller,
              label: l10n.masterPassword,
              autofocus: true,
              textInputAction: TextInputAction.done,
              errorText: _empty ? l10n.fieldRequired : null,
              onChanged: (_) {
                if (_empty) setState(() => _empty = false);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.commonConfirm)),
      ],
    );
  }
}
