import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/security/master_password_strength.dart';
import 'package:safebox/domain/security/master_password_strength_service.dart';
import 'package:safebox/features/auth/application/create_master_controller.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_card.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';
import 'package:safebox/shared/widgets/master_password_strength_bar.dart';

class CreateMasterPasswordScreen extends ConsumerStatefulWidget {
  const CreateMasterPasswordScreen({super.key});
  @override
  ConsumerState<CreateMasterPasswordScreen> createState() =>
      _CreateMasterPasswordScreenState();
}

class _CreateMasterPasswordScreenState
    extends ConsumerState<CreateMasterPasswordScreen> {
  final _next = TextEditingController();
  final _repeat = TextEditingController();
  String? _password;
  bool _confirmed = false;
  bool _isCopied = false;

  MasterPasswordStrength? _strength;

  @override
  void dispose() {
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(createMasterControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.createMasterTitle)),
      body: state.step == 0
          ? _PasswordStep(
              next: _next,
              repeat: _repeat,
              state: state,
              strength: _strength,
              onPasswordChanged: _onPasswordChanged,
              onSubmit: () => _create(l10n),
            )
          : _MnemonicStep(
              mnemonic: state.mnemonic!.value,
              isSubmitting: state.isSubmitting,
              confirmed: _confirmed,
              onConfirmed: (v) => setState(() => _confirmed = v),
              onContinue: () => _confirm(l10n),
              onCopy: _copyMnemonic,
              isCopied: _isCopied,
              onSkip: () => _skip(l10n),
            ),
    );
  }

  Future<void> _create(AppLocalizations l10n) async {
    final controller = ref.read(createMasterControllerProvider.notifier);
    final err = controller.validate(_next.text, _repeat.text);
    if (err != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_msg(l10n, err))));
      return;
    }
    _password = _next.text;
    final errorKey = await controller.create(_next.text);
    if (!mounted) return;
    if (errorKey != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_msg(l10n, errorKey))));
    }
  }

  Future<void> _confirm(AppLocalizations l10n) async {
    if (_password == null) return;
    final controller = ref.read(createMasterControllerProvider.notifier);
    final errorKey = await controller.confirmMnemonic(_password!);
    if (!mounted) return;
    if (errorKey == null) {
      context.go('/vault/passwords');
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_msg(l10n, errorKey))));
    }
  }

  Future<void> _copyMnemonic() async {
    final mnemonic = ref.read(createMasterControllerProvider).mnemonic;
    if (mnemonic == null) return;
    await Clipboard.setData(ClipboardData(text: mnemonic.value));
    setState(() => _isCopied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isCopied = false);
    });
  }

  String _msg(AppLocalizations s, String key) => switch (key) {
    'fieldRequired' => s.fieldRequired,
    'passwordTooShort' => s.passwordTooShort,
    'passwordsDoNotMatch' => s.passwordsDoNotMatch,
    _ => s.createMasterFailed,
  };

  Future<void> _skip(AppLocalizations l10n) async {
    if (_password == null) return;
    final controller = ref.read(createMasterControllerProvider.notifier);
    final errorKey = await controller.skipMnemonic(_password!);
    if (!mounted) return;
    if (errorKey == null) {
      context.go('/vault/passwords');
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_msg(l10n, errorKey))));
    }
  }

  Future<void> _onPasswordChanged(String value) async {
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
}

class _PasswordStep extends StatelessWidget {
  const _PasswordStep({
    required this.next,
    required this.repeat,
    required this.state,
    required this.strength,
    required this.onPasswordChanged,
    required this.onSubmit,
  });

  final TextEditingController next;
  final TextEditingController repeat;
  final CreateMasterState state;
  final MasterPasswordStrength? strength;
  final ValueChanged<String> onPasswordChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AbsorbPointer(
      absorbing: state.isSubmitting,
      child: CenteredScrollLayout(
        maxWidth: 520,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 32),
            Icon(
              Icons.lock_outline,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              l10n.createMasterDescription,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),
            AppSecureField(
              key: const ValueKey('create-master-new'),
              controller: next,
              label: l10n.newPassword,
              onChanged: onPasswordChanged,
              textInputAction: TextInputAction.next,
            ),
            if (strength != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: MasterPasswordStrengthBar(
                  score: strength!.indicatorScore,
                  label: switch (strength!) {
                    MasterPasswordStrength.weak =>
                      l10n.masterPasswordStrengthWeak,
                    MasterPasswordStrength.medium =>
                      l10n.masterPasswordStrengthMedium,
                    MasterPasswordStrength.strong =>
                      l10n.masterPasswordStrengthStrong,
                  },
                  warning: strength == MasterPasswordStrength.weak
                      ? l10n.masterPasswordWeakWarning
                      : null,
                ),
              ),
            const SizedBox(height: 16),
            AppSecureField(
              key: const ValueKey('create-master-repeat'),
              controller: repeat,
              label: l10n.repeatNewPassword,
              onChanged: (_) {},
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: state.isSubmitting ? null : onSubmit,
              child: state.isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.createMasterAction),
            ),
          ],
        ),
      ),
    );
  }
}

class _MnemonicStep extends StatelessWidget {
  const _MnemonicStep({
    required this.mnemonic,
    required this.isSubmitting,
    required this.confirmed,
    required this.onConfirmed,
    required this.onContinue,
    required this.onCopy,
    required this.isCopied,
    required this.onSkip,
  });
  final String mnemonic;
  final bool isSubmitting;
  final bool confirmed;
  final ValueChanged<bool> onConfirmed;
  final VoidCallback onContinue;
  final VoidCallback onCopy;
  final bool isCopied;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final words = mnemonic.split(' ');

    return AbsorbPointer(
      absorbing: isSubmitting,
      child: CenteredScrollLayout(
        maxWidth: 560,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.backupWarningWriteDown,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < words.length; i++)
                    Chip(
                      label: Text(
                        '${i + 1}. ${words[i]}',
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onCopy,
              icon: Icon(isCopied ? Icons.check : Icons.copy),
              label: Text(isCopied ? l10n.copied : l10n.copy),
            ),
            const SizedBox(height: 24),
            CheckboxListTile(
              value: confirmed,
              onChanged: (v) => onConfirmed(v ?? false),
              title: Text(l10n.backupConfirmSaved),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: confirmed && !isSubmitting ? onContinue : null,
              child: isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.commonContinue),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: isSubmitting ? null : onSkip,
              child: Text(l10n.skipBackupForNow),
            ),
          ],
        ),
      ),
    );
  }
}
