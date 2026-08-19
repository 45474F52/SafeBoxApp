import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/shared/custom_controls/blockable_scaffold.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/services/recover/mnemonics_service.dart';
import 'package:safebox/core/security/legacy/secure_key_manager.dart';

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
      await Clipboard.setData(ClipboardData(text: _mnemonic!));
      setState(() => _copied = true);
      SnackBarProvider.showSuccess(context, 'Скопировано в буфер обмена');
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
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16.0),

            // Иконка и заголовок
            Container(
              width: 80.0,
              height: 80.0,
              margin: const EdgeInsets.only(bottom: 16.0),
              decoration: BoxDecoration(
                color: context.colors.successContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.backup,
                size: 48.0,
                color: context.colors.success,
              ),
            ),

            Text(
              strings.backupTitle,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8.0),

            Text(
              strings.writeDownDescription,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.0,
                color: context.colors.textSecondary,
              ),
            ),

            const SizedBox(height: 24.0),

            // Предупреждение
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: context.colors.errorContainer,
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: context.colors.error),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber, color: context.colors.textOnErrorContainer, size: 24.0),
                  const SizedBox(width: 12.0),
                  Expanded(
                    // TODO: translate
                    child: Text(
                      'Сохраните эту фразу в надежном месте. Без неё вы не сможете восстановить доступ к своим данным.',
                      style: TextStyle(
                        fontSize: 13.0,
                        color: context.colors.textOnErrorContainer,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24.0),

            // Мнемоника в виде сетки слов
            if (_mnemonic != null)
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: context.colors.cardBackground,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(color: context.colors.borderLight),
                ),
                child: Column(
                  children: [
                    // Сетка слов
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: _mnemonic!.split(' ').map((word) {
                        final index = _mnemonic!.split(' ').indexOf(word) + 1;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 8.0,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.surface,
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(color: context.colors.borderLight),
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
                                style: TextStyle(
                                  fontSize: 11.0,
                                  color: context.colors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 4.0),
                              Text(
                                word,
                                style: TextStyle(
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'monospace',
                                  color: context.colors.textPrimary
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 16.0),

                    // Кнопка копирования
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _copyToClipboard,
                        icon: Icon(
                          _copied ? Icons.check : Icons.copy,
                          size: 18.0,
                        ),
                        label: Text(
                          _copied ? 'Скопировано' : 'Копировать фразу',
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 32.0),

            // Кнопка сохранения
            if (!_saved)
              SizedBox(
                height: 56.0,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : () => _saveBackup(strings),
                  icon: _isLoading
                      ? const SizedBox(
                          width: 24.0,
                          height: 24.0,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.check_circle, size: 24.0),
                  label: Text(
                    _isLoading ? strings.loadingMsg : strings.backupOkButton,
                    style: const TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                ),
              ),

            // Успешное сохранение
            if (_saved)
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: context.colors.successContainer,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(color: context.colors.success),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: context.colors.success,
                      size: 64.0,
                    ),
                    const SizedBox(height: 16.0),
                    Text(
                      'Резервная копия создана', // TODO: translate
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: context.colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text( // TODO: translate
                      'Теперь вы можете восстановить доступ к своим данным в случае необходимости',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.0,
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16.0),
          ],
        ),
      ),
    );
  }
}