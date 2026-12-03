import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/settings/application/change_master_password_controller.dart';
import 'package:safebox/shared/widgets/app_password_field.dart';

/// Модальный диалог: пока идёт ротация — не закрывается и не принимает ввод.
class ChangeMasterPasswordDialog extends ConsumerStatefulWidget {
  const ChangeMasterPasswordDialog({super.key});

  @override
  ConsumerState<ChangeMasterPasswordDialog> createState() =>
      _ChangeMasterPasswordDialogState();
}

class _ChangeMasterPasswordDialogState
    extends ConsumerState<ChangeMasterPasswordDialog> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();
  String? _errorKey;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final controller = ref.read(
      changeMasterPasswordControllerProvider.notifier,
    );
    final invalid = controller.validate(
      current: _current.text,
      next: _next.text,
      repeat: _repeat.text,
    );
    if (invalid != null) {
      setState(() => _errorKey = invalid);
      return;
    }
    setState(() => _errorKey = null);

    final error = await controller.submit(
      current: _current.text,
      next: _next.text,
    );
    if (!mounted) return;
    if (error == null) {
      _current.clear();
      _next.clear();
      _repeat.clear();
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _errorKey = error);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(changeMasterPasswordControllerProvider);
    final errorText = _errorKey == null ? null : _message(l10n, _errorKey!);

    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        scrollable: true,
        title: Text(l10n.changeMasterPasswordTitle),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: AbsorbPointer(
            absorbing: busy,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppPasswordField(
                  controller: _current,
                  label: l10n.currentPassword,
                  onChanged: (_) {},
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                AppPasswordField(
                  controller: _next,
                  label: l10n.newPassword,
                  onChanged: (_) {},
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                AppPasswordField(
                  controller: _repeat,
                  label: l10n.repeatNewPassword,
                  onChanged: (_) {},
                  textInputAction: TextInputAction.done,
                ),
                if (errorText != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      errorText,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                if (busy)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(l10n.changingMasterPassword)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: busy ? null : _submit,
            child: Text(l10n.changeMasterPasswordAction),
          ),
        ],
      ),
    );
  }

  String _message(AppLocalizations s, String key) => switch (key) {
    'fieldRequired' => s.fieldRequired,
    'passwordTooShort' => s.passwordTooShort,
    'passwordSameAsCurrent' => s.passwordSameAsCurrent,
    'passwordsDoNotMatch' => s.passwordsDoNotMatch,
    'changeMasterPasswordWrongCurrent' => s.changeMasterPasswordWrongCurrent,
    _ => s.changeMasterPasswordFailed,
  };
}
