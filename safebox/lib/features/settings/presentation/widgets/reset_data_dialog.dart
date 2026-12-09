import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/settings/application/reset_all_data_controller.dart';

/// Чистый UI: возвращает true при подтверждённой фразе. Сброс — снаружи.
class ResetDataDialog extends ConsumerStatefulWidget {
  const ResetDataDialog({super.key});

  @override
  ConsumerState<ResetDataDialog> createState() => _ResetDataDialogState();
}

class _ResetDataDialogState extends ConsumerState<ResetDataDialog> {
  final _phrase = TextEditingController();
  String? _errorKey;

  @override
  void dispose() {
    _phrase.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final invalid = ref
        .read(resetAllDataControllerProvider.notifier)
        .validate(typed: _phrase.text, expected: l10n.resetDataPhrase);
    if (invalid != null) {
      setState(() => _errorKey = invalid);
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final errorText = _errorKey == null ? null : _message(l10n, _errorKey!);

    return AlertDialog(
      scrollable: true,
      icon: Icon(Icons.delete_forever_outlined, color: scheme.error),
      title: Text(l10n.resetDataTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.resetDataWarning),
            const SizedBox(height: 12),
            Text(
              l10n.resetDataBackupHint,
              style: TextStyle(color: scheme.error),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phrase,
              autofocus: true,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l10n.resetDataConfirmLabel(l10n.resetDataPhrase),
                errorText: errorText,
              ),
              onChanged: (_) {
                if (_errorKey != null) setState(() => _errorKey = null);
              },
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: _submit,
          child: Text(l10n.resetDataAction),
        ),
      ],
    );
  }

  String _message(AppLocalizations s, String key) => switch (key) {
    'fieldRequired' => s.fieldRequired,
    _ => s.resetDataPhraseMismatch,
  };
}
