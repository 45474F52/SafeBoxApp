import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/shared/layout/dialog_tokens.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';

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
    return AlertDialog(
      scrollable: true,
      title: Text(context.l10n.biometricsConfirmTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: DialogTokens.small),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.biometricsConfirmMessage),
            const SizedBox(height: 16),
            AppSecureField(
              controller: _controller,
              label: context.l10n.masterPassword,
              autofocus: true,
              textInputAction: TextInputAction.done,
              errorText: _empty ? context.l10n.fieldRequired : null,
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
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(context.l10n.commonConfirm),
        ),
      ],
    );
  }
}
