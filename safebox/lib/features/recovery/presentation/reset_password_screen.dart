import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/data/platform/usb_key_service.dart';
import 'package:safebox/features/recovery/application/reset_password_controller.dart';
import 'package:safebox/features/recovery/presentation/widgets/legacy_kit_flow.dart';
import 'package:safebox/features/recovery/presentation/widgets/legacy_kit_shares_step.dart';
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
    final state = ref.watch(resetPasswordControllerProvider);
    final controller = ref.read(resetPasswordControllerProvider.notifier);

    // «Назад» запрещён во время операций и до решения по kit:
    // dispose занулит ключ, незавершённый reset оставит пользователя без recovery.
    return PopScope(
      canPop: !state.isSubmitting && !state.legacyDecisionRequired,
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.resetPasswordTitle)),
        body: _buildBody(state, controller),
      ),
    );
  }

  Widget _buildBody(
    ResetPasswordState state,
    ResetPasswordController controller,
  ) {
    if (state.step == 2 && state.newShares.isNotEmpty) {
      return LegacyKitSharesStep(
        shares: state.newShares,
        onDone: () => context.go('/login'),
      );
    }

    if (state.step == 1 && state.newMnemonic != null) {
      return NewMnemonicStep(
        mnemonic: state.newMnemonic!,
        isSubmitting: state.isSubmitting,
        onConfirm: () => _confirmNewMnemonic(),
      );
    }

    return AbsorbPointer(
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
                      context.l10n.resetPasswordHelp,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppSecureField(
              controller: _mnemonic,
              label: context.l10n.recoveryPhrase,
              hint: context.l10n.recoveryPhraseHint,
              maxLines: 3,
              obscure: false,
              showToggle: false,
              keyboardType: TextInputType.multiline,
              errorText: state.mnemonicError == null
                  ? null
                  : _msg(state.mnemonicError!),
              onChanged: controller.onMnemonicChanged,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            AppSecureField(
              controller: _next,
              label: context.l10n.newPassword,
              errorText: state.passwordError == null
                  ? null
                  : _msg(state.passwordError!),
              onChanged: (_) =>
                  controller.onPasswordChanged(_next.text, _repeat.text),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            AppSecureField(
              controller: _repeat,
              label: context.l10n.repeatNewPassword,
              onChanged: (_) =>
                  controller.onPasswordChanged(_next.text, _repeat.text),
              textInputAction: TextInputAction.done,
            ),
            if (state.submitError != null) ...[
              const SizedBox(height: 12),
              Text(
                _msg(state.submitError!),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (UsbKeyService.isSupported) ...[
              const SizedBox(height: 16),
              AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.usb,
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.l10n.resetPasswordUsbKeyWarning,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: state.canSubmit ? () => _submit(controller) : null,
              child: state.isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.l10n.resetPasswordAction),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(ResetPasswordController controller) async {
    final errorKey = await controller.submit(
      mnemonic: _mnemonic.text,
      newPassword: _next.text,
    );

    if (!mounted) return;

    if (errorKey != null) {
      _toast(_msg(errorKey), isError: true);
      return;
    }

    // Reset выполнен: показываем новую мнемонику (step 1), не выходим сразу.
    _mnemonic.clear();
    _next.clear();
    _repeat.clear();
    _toast(context.l10n.resetPasswordSuccess);
  }

  Future<void> _confirmNewMnemonic() async {
    final errorKey = await ref
        .read(resetPasswordControllerProvider.notifier)
        .confirmNewMnemonic();

    if (!mounted) return;

    if (errorKey != null) {
      _toast(_msg(errorKey), isError: true);
      return;
    }

    final state = ref.read(resetPasswordControllerProvider);
    if (!state.legacyDecisionRequired) {
      context.go('/login');
      return;
    }

    // P0 №5: kit был настроен — выбор regen/disable до закрытия flow.
    final c = ref.read(resetPasswordControllerProvider.notifier);
    final outcome = await runLegacyKitDecisionFlow(
      context,
      regenerate: c.regenerateLegacyKit,
      disable: c.disableLegacyKit,
    );
    if (!mounted) return;

    switch (outcome) {
      case LegacyKitFlowOutcome.disabled:
        context.go('/login');
      case LegacyKitFlowOutcome.regenerated:
        break; // step 2 отрендерится через state.step
      case LegacyKitFlowOutcome.aborted:
        break;
    }
  }

  void _toast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError
              ? Theme.of(context).colorScheme.errorContainer
              : Theme.of(context).colorScheme.primaryContainer,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  String _msg(String key) => switch (key) {
    'fieldRequired' => context.l10n.fieldRequired,
    'passwordTooShort' => context.l10n.passwordTooShort,
    'passwordsDoNotMatch' => context.l10n.passwordsDoNotMatch,
    'recoveryInvalidMnemonic' => context.l10n.recoveryInvalidMnemonic,
    'recovery_invalid_key' => context.l10n.recoveryInvalidKey,
    'resetPasswordFailed' => context.l10n.resetPasswordFailed,
    'resetPasswordCritical' => context.l10n.resetPasswordCritical,
    'emergencyNotActive' => context.l10n.emergencyNotActive,
    'emergency_not_active' => context.l10n.emergencyNotActive,
    'kitRegenerationFailed' => context.l10n.kitRegenerationFailed,
    'kitDisableFailed' => context.l10n.kitDisableFailed,
    'legacyDisabledNoRecovery' => context.l10n.legacyDisabledNoRecovery,
    _ => context.l10n.resetPasswordFailed,
  };
}
