import 'package:flutter/material.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/shared/custom_controls/blockable_scaffold.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/services/recover/mnemonics_service.dart';
import 'package:safebox/services/passwords/strength/password_security_checker.dart';
import 'package:safebox/core/security/secure_key_manager.dart';
import 'package:safebox/presentation/theme/design_tokens.dart';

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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: 80.0,
              height: 80.0,
              margin: const EdgeInsets.only(bottom: AppSpacing.lg),
              decoration: BoxDecoration(
                color: context.colors.warningContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.lock_reset,
                size: AppIconSize.xl * 1.5,
                color: context.colors.warning,
              ),
            ),
            Text(
              strings.resetPassword,
              style: AppTextStyles.heading1.copyWith(
                color: context.colors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              strings.enterRecoveryCode,
              textAlign: TextAlign.center,
              style: AppTextStyles.label.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            _buildSectionHeader(
              '1',
              strings.recoveryPhrase,
              strings.recoveryPhraseHint,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _mnemonicController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: strings.recoveryPhraseHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                errorText: _mnemonicError,
                filled: true,
                fillColor: context.colors.inputBackground,
              ),
              onChanged: (_) => _validateMnemonic(strings),
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildSectionHeader('2', strings.newMasterPassword, null),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _newPasswordController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: strings.newMasterPassword,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                errorText: _passwordError,
                filled: true,
                fillColor: context.colors.inputBackground,
              ),
              onChanged: (_) => _validatePasswords(strings),
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildSectionHeader('3', strings.confirmNewPassword, null),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _confirmPasswordController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: strings.confirmNewPassword,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                filled: true,
                fillColor: context.colors.inputBackground,
              ),
              onChanged: (_) => _validatePasswords(strings),
            ),
            const SizedBox(height: AppSpacing.xxl),
            SizedBox(
              height: 56.0,
              child: ElevatedButton.icon(
                onPressed: _isLoading || !_isMnemonicValid
                    ? null
                    : () => _resetPassword(strings),
                icon: _isLoading
                    ? const SizedBox(
                        width: AppIconSize.lg,
                        height: AppIconSize.lg,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Icon(Icons.check_circle, size: AppIconSize.lg),
                label: Text(
                  _isLoading
                      ? strings.resetBtnResettingState
                      : strings.resetPassword,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.warningContainer,
                  foregroundColor: context.colors.textOnErrorContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  elevation: 2.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String number, String title, String? subtitle) {
    return Row(
      children: [
        Container(
          width: 28.0,
          height: 28.0,
          decoration: BoxDecoration(
            color: context.colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.bold,
                color: context.colors.textOnPrimaryContainer,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: AppTextStyles.caption.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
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
      setState(
        () => _passwordError = strings.passwordAtLeastLength(minPasswordLength),
      );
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
      setState(
        () => _passwordError = strings.passwordAtLeastLength(minPasswordLength),
      );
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
