import 'package:flutter/material.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/screen/passwords/passphrase_generator_screen.dart';
import 'package:safebox/services/clipboard_service.dart';
import 'package:safebox/services/passwords/password_generator.dart';
import 'package:safebox/presentation/theme/design_tokens.dart';

class PasswordGeneratorTab extends StatefulWidget {
  const PasswordGeneratorTab({super.key});

  @override
  State<PasswordGeneratorTab> createState() => _PasswordGeneratorTabState();
}

class _PasswordGeneratorTabState extends State<PasswordGeneratorTab> {
  late final _strings = AppLocalizations.of(context);
  final _passGen = PasswordGenerator();
  String _generatedPassword = '';

  void _generatePassword() {
    try {
      setState(() => _generatedPassword = _passGen.generate());
    } on ArgumentError {
      SnackBarProvider.showWarning(context, _strings.selectLeastOneCharError);
    }
  }

  Future<void> _copyToClipboard() async {
    if (_generatedPassword.isNotEmpty) {
      await ClipboardService.instance.copy(_generatedPassword);
      if (mounted) {
        SnackBarProvider.showSuccess(context, _strings.passwordCopied);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.lg),
          Icon(
            Icons.vpn_key,
            size: AppIconSize.xl * 2,
            color: context.colors.iconPrimary,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            _strings.generatorTabTitle,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xxl),
          _buildSectionTitle(_strings.passwordLength),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  Slider(
                    value: _passGen.length.toDouble(),
                    min: PasswordGenerator.minLength.toDouble(),
                    max: PasswordGenerator.maxLength.toDouble(),
                    divisions: 24,
                    label: _passGen.length.toString(),
                    onChanged: (value) =>
                        setState(() => _passGen.length = value.round()),
                  ),
                  Text(
                    strings.genPasLength(_passGen.length),
                    style: AppTextStyles.body,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildSectionTitle(strings.parameters),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.md,
                children: [
                  _buildCheckbox(
                    _strings.uppercase,
                    _passGen.includeUppercase,
                    (v) =>
                        setState(() => _passGen.includeUppercase = v ?? true),
                  ),
                  _buildCheckbox(
                    _strings.lowercase,
                    _passGen.includeLowercase,
                    (v) =>
                        setState(() => _passGen.includeLowercase = v ?? true),
                  ),
                  _buildCheckbox(
                    _strings.numbers,
                    _passGen.includeNumbers,
                    (v) => setState(() => _passGen.includeNumbers = v ?? true),
                  ),
                  _buildCheckbox(
                    _strings.symbols,
                    _passGen.includeSymbols,
                    (v) => setState(() => _passGen.includeSymbols = v ?? true),
                  ),
                  _buildCheckbox(
                    _strings.excludeAmbigious,
                    _passGen.excludeAmbiguous,
                    (v) =>
                        setState(() => _passGen.excludeAmbiguous = v ?? false),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            height: 56.0,
            child: ElevatedButton.icon(
              onPressed: _generatePassword,
              icon: const Icon(Icons.autorenew, size: AppIconSize.xl),
              label: Text(
                _strings.generate,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PassphraseGeneratorScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.text_snippet, size: AppIconSize.md),
              label: Text(_strings.passphraseGenTitle),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          if (_generatedPassword.isNotEmpty) ...[
            _buildSectionTitle(_strings.generatedPassword),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: context.colors.primaryContainer.withAlpha(77),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: context.colors.borderLight),
              ),
              child: SelectableText(
                _generatedPassword,
                style: AppTextStyles.body.copyWith(
                  fontFamily: 'monospace',
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 48.0,
              child: OutlinedButton.icon(
                onPressed: _copyToClipboard,
                icon: const Icon(Icons.copy, size: AppIconSize.md),
                label: Text(_strings.copy),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: context.colors.primary,
        ),
      ),
    );
  }

  Widget _buildCheckbox(
    String label,
    bool value,
    ValueChanged<bool?> onChanged,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Checkbox(
          value: value,
          onChanged: onChanged,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}
