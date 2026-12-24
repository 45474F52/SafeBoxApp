import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/security/master_password_strength.dart';
import 'package:safebox/domain/security/master_password_strength_service.dart';
import 'package:safebox/features/settings/application/change_master_password_controller.dart';
import 'package:safebox/shared/layout/dialog_tokens.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';
import 'package:safebox/shared/widgets/master_password_strength_bar.dart';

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

  MasterPasswordStrength? _strength;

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

    final outcome = await controller.submit(
      current: _current.text,
      next: _next.text,
    );
    if (!mounted) return;

    if (outcome == ChangeMasterPasswordOutcome.success ||
        outcome == ChangeMasterPasswordOutcome.successLegacyRequired) {
      _current.clear();
      _next.clear();
      _repeat.clear();
      Navigator.of(context).pop(outcome);
      return;
    }

    final errorKey = switch (outcome) {
      ChangeMasterPasswordOutcome.wrongCurrent =>
        'changeMasterPasswordWrongCurrent',
      _ => 'changeMasterPasswordFailed',
    };
    setState(() => _errorKey = errorKey);
  }

  Future<void> _onNextChanged(String value) async {
    if (value.isEmpty) {
      setState(() => _strength = null);
      return;
    }
    final strength = await ref
        .read(masterPasswordStrengthServiceProvider)
        .check(value);
    if (!mounted || _next.text != value) return;
    setState(() => _strength = strength);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(changeMasterPasswordControllerProvider);
    final errorText = _errorKey == null ? null : _message(_errorKey!);

    return PopScope(
      canPop: !state.isSubmitting,
      child: AlertDialog(
        scrollable: true,
        title: Text(context.l10n.changeMasterPasswordTitle),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: DialogTokens.large),
          child: AbsorbPointer(
            absorbing: state.isSubmitting,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSecureField(
                  controller: _current,
                  label: context.l10n.currentPassword,
                  onChanged: (_) {},
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                AppSecureField(
                  controller: _next,
                  label: context.l10n.newPassword,
                  onChanged: _onNextChanged,
                  textInputAction: TextInputAction.next,
                ),
                if (_strength != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: MasterPasswordStrengthBar(
                      score: _strength!.indicatorScore,
                      label: switch (_strength!) {
                        MasterPasswordStrength.weak =>
                          context.l10n.masterPasswordStrengthWeak,
                        MasterPasswordStrength.medium =>
                          context.l10n.masterPasswordStrengthMedium,
                        MasterPasswordStrength.strong =>
                          context.l10n.masterPasswordStrengthStrong,
                      },
                      warning: _strength == MasterPasswordStrength.weak
                          ? context.l10n.masterPasswordWeakWarning
                          : null,
                    ),
                  ),
                const SizedBox(height: 12),
                AppSecureField(
                  controller: _repeat,
                  label: context.l10n.repeatNewPassword,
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
                if (state.isSubmitting)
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
                        Expanded(
                          child: Text(context.l10n.changingMasterPassword),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: state.isSubmitting
                ? null
                : () => Navigator.of(context).pop(),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: state.isSubmitting ? null : _submit,
            child: Text(context.l10n.changeMasterPasswordAction),
          ),
        ],
      ),
    );
  }

  String _message(String key) => switch (key) {
    'fieldRequired' => context.l10n.fieldRequired,
    'passwordTooShort' => context.l10n.passwordTooShort,
    'passwordSameAsCurrent' => context.l10n.passwordSameAsCurrent,
    'passwordsDoNotMatch' => context.l10n.passwordsDoNotMatch,
    'changeMasterPasswordWrongCurrent' =>
      context.l10n.changeMasterPasswordWrongCurrent,
    _ => context.l10n.changeMasterPasswordFailed,
  };
}
