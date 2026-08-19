import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/features/screen/passwords/passphrase_generator_screen.dart';
import 'package:safebox/services/passwords/password_generator.dart';

class PasswordGeneratorTab extends StatefulWidget {
  const PasswordGeneratorTab({super.key});

  @override
  State<PasswordGeneratorTab> createState() => _PasswordGeneratorTabState();
}

class _PasswordGeneratorTabState extends State<PasswordGeneratorTab> {
  late final _strings = Strings.of(context);
  final _passGen = PasswordGenerator();
  String _generatedPassword = '';

  void _generatePassword() {
    try {
      final password = _passGen.generate();
      setState(() {
        _generatedPassword = password;
      });
    } on ArgumentError {
      SnackBarProvider.showWarning(context, _strings.selectLeastOneCharError);
    }
  }

  Future<void> _copyToClipboard() async {
    if (_generatedPassword.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: _generatedPassword));
      if (mounted) {
        SnackBarProvider.showSuccess(context, _strings.passwordCopied);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16.0),

          // Заголовок с иконкой
          Icon(Icons.vpn_key, size: 64.0, color: primary),
          const SizedBox(height: 16.0),
          Text(
            _strings.generatorTabTitle,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32.0),

          // Настройки длины
          _buildSectionTitle(_strings.passwordLength),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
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
                    'Длина: ${_passGen.length} символов', // TODO: translate
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24.0),

          // Опции генерации
          _buildSectionTitle('Параметры'), // TODO: translate
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Wrap(
                spacing: 16.0,
                runSpacing: 12.0,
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
          const SizedBox(height: 24.0),

          // Кнопка генерации
          SizedBox(
            height: 56.0,
            child: ElevatedButton.icon(
              onPressed: _generatePassword,
              icon: const Icon(Icons.autorenew, size: 24.0),
              label: Text(
                _strings.generate,
                style: const TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16.0),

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
              icon: const Icon(Icons.text_snippet, size: 20.0),
              label: Text(_strings.passphraseGenTitle),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ),
          ),

          const SizedBox(height: 32.0),

          // Результат
          if (_generatedPassword.isNotEmpty) ...[
            _buildSectionTitle(_strings.generatedPassword),
            const SizedBox(height: 8.0),
            Container(
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color: context.colors.primaryContainer.withAlpha(77),
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: context.colors.borderLight),
              ),
              child: SelectableText(
                _generatedPassword,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 18.0,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16.0),
            SizedBox(
              height: 48.0,
              child: OutlinedButton.icon(
                onPressed: _copyToClipboard,
                icon: const Icon(Icons.copy, size: 20.0),
                label: Text(_strings.copy),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 16.0),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.0)),
        ),
        Text(label, style: const TextStyle(fontSize: 14.0)),
      ],
    );
  }
}
