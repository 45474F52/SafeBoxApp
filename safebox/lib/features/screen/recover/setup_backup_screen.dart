import 'dart:async';
import 'package:flutter/material.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/services/clipboard_service.dart';
import 'package:safebox/shared/custom_controls/blockable_scaffold.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/services/recover/mnemonics_service.dart';
import 'package:safebox/core/security/secure_key_manager.dart';
import 'package:safebox/presentation/theme/design_tokens.dart';

final class SetupBackupScreen extends StatefulWidget {
  const SetupBackupScreen({super.key});
  @override
  State<StatefulWidget> createState() => _SetupBackupScreenState();
}

final class _SetupBackupScreenState extends State<SetupBackupScreen> {
  String? _mnemonic;
  bool _saved = false;
  bool _isLoading = false;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _generateMnemonic();
  }

  void _generateMnemonic() {
    setState(() {
      _mnemonic = MnemonicsService.generateMnemonic(strength: 128);
    });
  }

  Future<void> _copyToClipboard() async {
    if (_mnemonic != null) {
      await ClipboardService.instance.copy(_mnemonic!);
      setState(() => _copied = true);
      if (mounted) {
        SnackBarProvider.showSuccess(context, 'Скопировано в буфер обмена');
      }
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _copied = false);
      });
    }
  }

  Future<void> _saveBackup(AppLocalizations strings) async {
    if (_mnemonic == null) {
      return;
    }
    setState(() {
      _isLoading = true;
    });
    final result = await SecureKeyManager.createMnemonicBackup(_mnemonic!);
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      if (result) {
        setState(() {
          _saved = true;
        });
        SnackBarProvider.showSuccess(context, strings.backupSavedInfo);
      } else {
        SnackBarProvider.showError(context, AppLogger.lastLog.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return BlockableScaffold(
      title: strings.backupTitle,
      blocked: _isLoading,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: context.colors.errorContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: context.colors.error),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber,
                    color: context.colors.textOnErrorContainer,
                    size: AppIconSize.xl,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      strings.writeDownDescription,
                      style: AppTextStyles.body.copyWith(
                        color: context.colors.textOnErrorContainer,
                        fontWeight: FontWeight.w500,
                        fontSize: 13.0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (_mnemonic != null)
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: context.colors.cardBackground,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: context.colors.borderLight),
                ),
                child: Column(
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: _mnemonic!.split(' ').map((word) {
                        final index = _mnemonic!.split(' ').indexOf(word) + 1;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            border: Border.all(
                              color: context.colors.borderLight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: context.colors.shadow,
                                blurRadius: 2.0,
                                offset: const Offset(0.0, 1.0),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$index.',
                                style: AppTextStyles.body.copyWith(
                                  color: context.colors.textSecondary,
                                  fontWeight: FontWeight.w400,
                                  fontSize: 14.0,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                word,
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'monospace',
                                  color: context.colors.textPrimary,
                                  fontSize: 14.0,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _copyToClipboard,
                        icon: Icon(
                          _copied ? Icons.check : Icons.copy,
                          size: AppIconSize.md,
                        ),
                        label: Text(_copied ? strings.copied : strings.copy),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.xxl),
            if (!_saved)
              SizedBox(
                height: 56.0,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : () => _saveBackup(strings),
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
                    _isLoading ? strings.loadingMsg : strings.backupOkButton,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
            if (_saved)
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: context.colors.successContainer,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: context.colors.success),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: context.colors.success,
                      size: 64.0,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      strings.backupCreated,
                      style: AppTextStyles.heading2.copyWith(
                        color: context.colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      strings.backupSuccessInfo,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
