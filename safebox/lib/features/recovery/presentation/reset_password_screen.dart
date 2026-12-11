import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/recovery/application/reset_password_controller.dart';
import 'package:safebox/features/recovery/presentation/widgets/new_mnemonic_step.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_card.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});
  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _mnemonic = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();

  @override
  void dispose() {
    _mnemonic.dispose();
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(resetPasswordControllerProvider);
    final controller = ref.read(resetPasswordControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.resetPasswordTitle)),
      body: (state.step != 0 && state.newMnemonic != null)
          ? NewMnemonicStep(
              mnemonic: state.newMnemonic!,
              isSubmitting: state.isSubmitting,
              onConfirm: () => _confirmNewMnemonic(l10n),
            )
          : AbsorbPointer(
              absorbing: state.isSubmitting,
              child: CenteredScrollLayout(
                maxWidth: 560,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.help_outline,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.resetPasswordHelp,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppSecureField(
                      controller: _mnemonic,
                      label: l10n.recoveryPhrase,
                      hint: l10n.recoveryPhraseHint,
                      maxLines: 3,
                      obscure: false,
                      showToggle: false,
                      keyboardType: TextInputType.multiline,
                      errorText: state.mnemonicError == null
                          ? null
                          : _msg(l10n, state.mnemonicError!),
                      onChanged: controller.onMnemonicChanged,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    AppSecureField(
                      controller: _next,
                      label: l10n.newPassword,
                      errorText: state.passwordError == null
                          ? null
                          : _msg(l10n, state.passwordError!),
                      onChanged: (_) => controller.onPasswordChanged(
                        _next.text,
                        _repeat.text,
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    AppSecureField(
                      controller: _repeat,
                      label: l10n.repeatNewPassword,
                      onChanged: (_) => controller.onPasswordChanged(
                        _next.text,
                        _repeat.text,
                      ),
                      textInputAction: TextInputAction.done,
                    ),
                    if (state.submitError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _msg(l10n, state.submitError!),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: state.canSubmit
                          ? () => _submit(context, controller)
                          : null,
                      child: state.isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.resetPasswordAction),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _submit(
    BuildContext context,
    ResetPasswordController controller,
  ) async {
    final errorKey = await controller.submit(
      mnemonic: _mnemonic.text,
      newPassword: _next.text,
    );
    if (!context.mounted) return;
    if (errorKey == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).resetPasswordSuccess),
        ),
      );
      context.go('/login');
    }
  }

  String _msg(AppLocalizations s, String key) => switch (key) {
    'fieldRequired' => s.fieldRequired,
    'passwordTooShort' => s.passwordTooShort,
    'passwordsDoNotMatch' => s.passwordsDoNotMatch,
    'recoveryInvalidMnemonic' => s.recoveryInvalidMnemonic,
    'recovery_invalid_key' => s.recoveryInvalidKey,
    'resetPasswordFailed' => s.resetPasswordFailed,
    'resetPasswordCritical' => s.resetPasswordCritical,
    _ => s.resetPasswordFailed,
  };

  Future<void> _confirmNewMnemonic(AppLocalizations l10n) async {
    final errorKey = await ref
        .read(resetPasswordControllerProvider.notifier)
        .confirmNewMnemonic();

    if (!mounted) return;

    if (errorKey == null) {
      context.go('/login');
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_msg(l10n, errorKey))));
    }
  }
}
