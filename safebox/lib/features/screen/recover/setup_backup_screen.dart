import 'dart:async';

import 'package:flutter/material.dart';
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
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(strings.writeDownDescription, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            if (_mnemonic != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SelectableText(
                    _mnemonic!,
                    style: const TextStyle(
                      fontSize: 18,
                      fontFamily: 'monospace',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            const SizedBox(height: 24),
            if (!_saved)
              ElevatedButton.icon(
                onPressed: _isLoading ? null : () => _saveBackup(strings),
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(_isLoading ? strings.loadingMsg : strings.backupOkButton),
              ),
            if (_saved)
              const Icon(Icons.check_circle, color: Colors.green, size: 48),
          ],
        ),
      ),
    );
  }
}