import 'dart:math';
import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/services/clipboard_service.dart';
import 'package:safebox/presentation/theme/design_tokens.dart';

class PassphraseGeneratorScreen extends StatefulWidget {
  const PassphraseGeneratorScreen({super.key});

  @override
  State<StatefulWidget> createState() => _PassphraseGeneratorScreenState();
}

class _PassphraseGeneratorScreenState extends State<PassphraseGeneratorScreen> {
  static const _maxLength = 64;
  late final _strings = AppLocalizations.of(context);
  int _wordCount = 4;
  String _generatedPhrase = '';
  List<String> _customWords = [];
  String _delimiter = '-';
  final _wordController = TextEditingController();
  final List<String> _defaultWordList = [
    'apple',
    'banana',
    'cherry',
    'date',
    'elderberry',
    'fig',
    'grape',
    'honeydew',
    'kiwi',
    'lemon',
    'mango',
    'nectarine',
    'orange',
    'papaya',
    'quince',
    'raspberry',
    'strawberry',
    'tangerine',
    'ugli',
    'vanilla',
    'watermelon',
    'xigua',
    'yam',
    'zucchini',
  ];

  void _generatePassphrase() {
    if (_customWords.isEmpty) _customWords = _defaultWordList;
    final random = Random();
    String passphrase = List.generate(
      _wordCount,
      (index) => _customWords[random.nextInt(_customWords.length)],
    ).join(_delimiter);

    if (passphrase.length >= _maxLength) {
      passphrase = passphrase.substring(0, _maxLength);
      if (passphrase.endsWith(_delimiter)) {
        passphrase = passphrase.substring(
          0,
          passphrase.length - _delimiter.length,
        );
      }
    }
    setState(() => _generatedPhrase = passphrase);
  }

  void _addCustomWord() {
    if (_wordController.text.isNotEmpty) {
      setState(() {
        _customWords.add(_wordController.text.toLowerCase());
        _wordController.clear();
      });
    }
  }

  Future<void> _copyToClipboard() async {
    if (_generatedPhrase.isNotEmpty) {
      try {
        await ClipboardService.instance.copy(_generatedPhrase);
        if (mounted) {
          SnackBarProvider.showSuccess(context, _strings.passphraseCopied);
        }
      } catch (e) {
        if (mounted) SnackBarProvider.showError(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_strings.passphraseGenTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSectionTitle(_strings.wordsCount),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Slider(
                      value: _wordCount.toDouble(),
                      min: 2.0,
                      max: 8.0,
                      divisions: 6,
                      label: _wordCount.toString(),
                      onChanged: (value) =>
                          setState(() => _wordCount = value.round()),
                    ),
                    Text(
                      strings.countOfWords(_wordCount),
                      style: AppTextStyles.body,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildSectionTitle(_strings.addYourWord),
            TextField(
              controller: _wordController,
              decoration: InputDecoration(
                hintText: strings.enterWord,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                suffixIcon: IconButton(
                  onPressed: _addCustomWord,
                  icon: const Icon(Icons.add_circle, size: AppIconSize.lg),
                ),
              ),
              onSubmitted: (_) => _addCustomWord(),
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildSectionTitle(_strings.passphraseDelimiter),
            TextField(
              maxLength: 1,
              decoration: InputDecoration(
                hintText: '-',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              onSubmitted: (value) => setState(() => _delimiter = value),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (_customWords.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionTitle(_strings.yourWords),
                  TextButton.icon(
                    onPressed: () => setState(() => _customWords.clear()),
                    icon: const Icon(Icons.delete_sweep, size: AppIconSize.md),
                    label: Text(_strings.clear),
                  ),
                ],
              ),
              Container(
                constraints: const BoxConstraints(maxHeight: 200.0),
                decoration: BoxDecoration(
                  color: context.colors.cardBackground,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _customWords.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(_customWords[index]),
                      trailing: IconButton(
                        onPressed: () =>
                            setState(() => _customWords.removeAt(index)),
                        icon: const Icon(Icons.close, size: AppIconSize.md),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _generatePassphrase,
                icon: const Icon(Icons.autorenew, size: AppIconSize.xl),
                label: Text(
                  _strings.generate,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            if (_generatedPhrase.isNotEmpty) ...[
              _buildSectionTitle(_strings.generatedPassphrase),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: context.colors.primaryContainer.withAlpha(77),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: context.colors.borderLight),
                ),
                child: SelectableText(
                  _generatedPhrase,
                  style: AppTextStyles.body.copyWith(
                    fontFamily: 'monospace',
                    letterSpacing: 1.2,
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
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        title,
        style: AppTextStyles.label.copyWith(
          fontWeight: FontWeight.w600,
          color: context.colors.primary,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _wordController.dispose();
    super.dispose();
  }
}
