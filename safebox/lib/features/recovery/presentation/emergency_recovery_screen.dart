import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/features/recovery/application/emergency_recovery_controller.dart';
import 'package:safebox/shared/widgets/app_password_field.dart';
import 'package:safebox/shared/widgets/app_text_field.dart';

class EmergencyRecoveryScreen extends ConsumerStatefulWidget {
  const EmergencyRecoveryScreen({super.key});
  @override
  ConsumerState<EmergencyRecoveryScreen> createState() =>
      _EmergencyRecoveryScreenState();
}

class _EmergencyRecoveryScreenState
    extends ConsumerState<EmergencyRecoveryScreen> {
  final List<TextEditingController> _controllers = [TextEditingController()];
  final _newPassword = TextEditingController();
  final _repeatPassword = TextEditingController();

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    _newPassword.dispose();
    _repeatPassword.dispose();
    super.dispose();
  }

  void _addShareField() {
    setState(() => _controllers.add(TextEditingController()));
  }

  void _syncShares() {
    final controller = ref.read(emergencyRecoveryControllerProvider.notifier);
    // Простая синхронизация: переписываем state из text.
    // В реальном приложении лучше debounced.
    for (final c in _controllers) {
      controller.addShare(c.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(emergencyRecoveryControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.emergencyRecoveryTitle)),
      body: state.config.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.emergencyConfigLoadFailed)),
        data: (config) {
          if (config == null || !config.isEnabled) {
            return Center(child: Text(l10n.emergencyNotConfigured));
          }
          return _buildBody(l10n, state);
        },
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n, EmergencyRecoveryState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            value: state.threshold > 0
                ? (state.shares.length / state.threshold).clamp(0.0, 1.0)
                : 0,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.sharesLoadingProgress(state.shares.length, state.threshold),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < _controllers.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppTextField(
                controller: _controllers[i],
                label: l10n.emergencyShareIndex(i + 1),
                hint: l10n.emergencyShareHint,
                onChanged: (_) => _syncShares(),
                suffixIcon: i >= state.threshold
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() => _controllers.removeAt(i));
                          ref
                              .read(
                                emergencyRecoveryControllerProvider.notifier,
                              )
                              .removeShare(i);
                        },
                      )
                    : null,
                textInputAction: TextInputAction.next,
              ),
            ),
          OutlinedButton.icon(
            onPressed: _addShareField,
            icon: const Icon(Icons.add),
            label: Text(l10n.emergencyAddShare),
          ),
          if (PlatformExtensions.isMobile) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                // Заглушка: mobile_scanner. Реализация в отдельной задаче.
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.qrScannerNotImplemented)),
                );
              },
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(l10n.scanQrCode),
            ),
          ],
          const SizedBox(height: 24),
          AppPasswordField(
            controller: _newPassword,
            label: l10n.newPassword,
            errorText: state.passwordError == null
                ? null
                : _msg(l10n, state.passwordError!),
            onChanged: (_) => ref
                .read(emergencyRecoveryControllerProvider.notifier)
                .onPasswordChanged(_newPassword.text, _repeatPassword.text),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          AppPasswordField(
            controller: _repeatPassword,
            label: l10n.repeatNewPassword,
            onChanged: (_) => ref
                .read(emergencyRecoveryControllerProvider.notifier)
                .onPasswordChanged(_newPassword.text, _repeatPassword.text),
            textInputAction: TextInputAction.done,
          ),
          if (state.errorKey != null) ...[
            const SizedBox(height: 12),
            Text(
              _msg(l10n, state.errorKey!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: state.canSubmit ? () => _submit(context) : null,
            child: state.isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.emergencyRestoreAction),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    final errorKey = await ref
        .read(emergencyRecoveryControllerProvider.notifier)
        .submit(
          newPassword: _newPassword.text,
          repeatPassword: _repeatPassword.text,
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
    'recoveryNotEnoughShares' => s.recoveryNotEnoughShares,
    'recovery_invalid_key' => s.recoveryInvalidKey,
    'resetPasswordFailed' => s.resetPasswordFailed,
    _ => s.resetPasswordFailed,
  };
}
