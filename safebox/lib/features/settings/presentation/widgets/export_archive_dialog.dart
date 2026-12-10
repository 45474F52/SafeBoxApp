import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/features/settings/application/encrypted_archive_export_controller.dart';
import 'package:safebox/features/settings/application/entity_labels.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';

final class ExportArchiveOptions {
  const ExportArchiveOptions({
    required this.entityType,
    required this.password,
  });

  final VaultEntityType entityType;
  final String password;
}

/// Чистый UI: возвращает тип и пароль архива через pop. Экспорт — снаружи.
class ExportArchiveDialog extends ConsumerStatefulWidget {
  const ExportArchiveDialog({super.key});

  @override
  ConsumerState<ExportArchiveDialog> createState() =>
      _ExportArchiveDialogState();
}

class _ExportArchiveDialogState extends ConsumerState<ExportArchiveDialog> {
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  VaultEntityType _entityType = VaultEntityType.password;
  String? _errorKey;

  @override
  void dispose() {
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  void _submit() {
    final invalid = ref
        .read(encryptedArchiveExportControllerProvider.notifier)
        .validate(password: _password.text, repeat: _repeat.text);
    if (invalid != null) {
      setState(() => _errorKey = invalid);
      return;
    }
    Navigator.of(context).pop(
      ExportArchiveOptions(entityType: _entityType, password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final errorText = _errorKey == null ? null : _message(l10n, _errorKey!);

    return AlertDialog(
      scrollable: true,
      title: Text(l10n.exportArchiveTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<VaultEntityType>(
              initialValue: _entityType,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.exportEntityType),
              onChanged: (v) => setState(() => _entityType = v ?? _entityType),
              items: [
                for (final t in VaultEntityType.values)
                  DropdownMenuItem(
                    value: t,
                    child: Text(entityTypeLabel(l10n, t)),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: scheme.error),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.exportArchiveWarning)),
              ],
            ),
            const SizedBox(height: 16),
            AppSecureField(
              controller: _password,
              label: l10n.exportArchivePassword,
              autofocus: true,
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_errorKey != null) setState(() => _errorKey = null);
              },
            ),
            const SizedBox(height: 12),
            AppSecureField(
              controller: _repeat,
              label: l10n.exportArchivePasswordRepeat,
              textInputAction: TextInputAction.done,
              onChanged: (_) {
                if (_errorKey != null) setState(() => _errorKey = null);
              },
            ),
            const SizedBox(height: 8),
            Text(
              l10n.exportArchivePasswordHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(errorText, style: TextStyle(color: scheme.error)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.exportArchiveConfirm),
        ),
      ],
    );
  }

  String _message(AppLocalizations s, String key) => switch (key) {
    'fieldRequired' => s.fieldRequired,
    'passwordTooShort' => s.passwordTooShort,
    _ => s.passwordsDoNotMatch,
  };
}
