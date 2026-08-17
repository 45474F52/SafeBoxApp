import 'package:flutter/material.dart';
import 'package:safebox/shared/custom_controls/blockable_scaffold.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/services/recover/mnemonics_service.dart';
import 'package:safebox/services/passwords/strength/password_security_checker.dart';
import 'package:safebox/core/security/legacy/secure_key_manager.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _mnemonicController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _isMnemonicValid = false;
  String? _mnemonicError;
  String? _passwordError;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);

    return BlockableScaffold(
      blocked: _isLoading,
      title: strings.resetPassword,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),

            // Иконка
            Icon(Icons.lock_reset, size: 64, color: Colors.red[400]),
            const SizedBox(height: 16),

            // Описание
            Text(
              strings.enterRecoveryCode,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 32),

            // Поле для мнемоники
            TextField(
              controller: _mnemonicController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: strings.recoveryPhrase,
                hintText: strings.recoveryPhraseHint,
                border: const OutlineInputBorder(),
                errorText: _mnemonicError,
              ),
              onChanged: (_) => _validateMnemonic(strings),
            ),
            const SizedBox(height: 16),

            // Новый пароль
            TextField(
              controller: _newPasswordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: strings.newMasterPassword,
                border: const OutlineInputBorder(),
                errorText: _passwordError,
              ),
            ),
            const SizedBox(height: 16),

            // Подтверждение пароля
            TextField(
              controller: _confirmPasswordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: strings.confirmNewPassword,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => _validatePasswords(strings),
            ),
            const SizedBox(height: 24),

            // Кнопка сброса
            ElevatedButton.icon(
              onPressed: _isLoading || !_isMnemonicValid
                  ? null
                  : () => _resetPassword(strings),
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle),
              label: Text(
                _isLoading
                    ? strings.resetBtnResettingState
                    : strings.resetPassword,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }

  void _validateMnemonic(AppLocalizations strings) {
    final mnemonic = _mnemonicController.text.trim();
    final isValid = MnemonicsService.validateMnemonic(mnemonic);
    setState(() {
      _isMnemonicValid = isValid;
      _mnemonicError = isValid ? null : strings.invalidRecoveryPhrase;
    });
  }

  void _validatePasswords(AppLocalizations strings) {
    final newPass = _newPasswordController.text;
    final confirmPass = _confirmPasswordController.text;

    if (newPass.isEmpty) {
      setState(() => _passwordError = null);
      return;
    }

    final minPasswordLength = PasswordSecurityChecker.minLength;
    if (newPass.length < minPasswordLength) {
      setState(() => _passwordError = strings.passwordAtLeastLength(minPasswordLength));
    } else if (newPass != confirmPass) {
      setState(() => _passwordError = strings.passwordsNotMatch);
    } else {
      setState(() => _passwordError = null);
    }
  }

  Future<void> _resetPassword(AppLocalizations strings) async {
    final canUse = await SecureKeyManager.canUseMnemonicBackup();
    if (!canUse && mounted) {
      SnackBarProvider.showError(context, strings.recoveryPhraseUsedOrInvalid);
      return;
    }

    final mnemonic = _mnemonicController.text.trim();
    final newPassword = _newPasswordController.text.trim();

    if (newPassword != _confirmPasswordController.text.trim()) {
      setState(() => _passwordError = strings.passwordsNotMatch);
      return;
    }

    final minPasswordLength = PasswordSecurityChecker.minLength;
    if (newPassword.length < minPasswordLength) {
      setState(() => _passwordError = strings.passwordAtLeastLength(minPasswordLength));
      return;
    }

    setState(() {
      _isLoading = true;
      _mnemonicError = null;
    });

    final success = await SecureKeyManager.resetMasterPasswordWithMnemonic(
      mnemonic,
      newPassword,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      SnackBarProvider.showSuccess(context, strings.successPasswordResetting);
      Navigator.pop(context);
    } else {
      setState(() {
        _mnemonicError = strings.resettingPasswordError;
      });
      SnackBarProvider.showError(context, strings.invalidPhraseError);
    }
  }

  @override
  void dispose() {
    _mnemonicController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
