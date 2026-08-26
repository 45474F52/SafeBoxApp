import 'dart:math';
import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/services/clipboard_service.dart';

class PassphraseGeneratorScreen extends StatefulWidget {
  const PassphraseGeneratorScreen({super.key});

  @override
  State<StatefulWidget> createState() => _PassphraseGeneratorScreenState();
}

class _PassphraseGeneratorScreenState extends State<PassphraseGeneratorScreen> {
  static const _maxLength = 64;
  late final _strings = Strings.of(context);
  int _wordCount = 4;
  String _generatedPhrase = '';
  List<String> _customWords = [];
  String _delimiter = '-';

  final _wordController = TextEditingController();
  final List<String> _defaultWordList = [
    'apple', 'banana', 'cherry', 'date', 'elderberry', 'fig', 'grape',
    'honeydew', 'kiwi', 'lemon', 'mango', 'nectarine', 'orange', 'papaya',
    'quince', 'raspberry', 'strawberry', 'tangerine', 'ugli', 'vanilla',
    'watermelon', 'xigua', 'yam', 'zucchini',
  ];

  void _generatePassphrase() {
    if (_customWords.isEmpty) {
      _customWords = _defaultWordList;
    }
    final random = Random();
    String passphrase = List.generate(
      _wordCount,
      (index) => _customWords[random.nextInt(_customWords.length)],
    ).join(_delimiter);
    if (passphrase.length >= _maxLength) {
      passphrase = passphrase.substring(0, _maxLength);
      if (passphrase.endsWith(_delimiter)) {
        passphrase = passphrase.substring(0, passphrase.length);
      }
    }
    setState(() {
      _generatedPhrase = passphrase;
    });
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
        if (mounted) {
          SnackBarProvider.showError(context, e);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_strings.passphraseGenTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Количество слов
            _buildSectionTitle(_strings.wordsCount),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Slider(
                      value: _wordCount.toDouble(),
                      min: 2.0,
                      max: 8.0,
                      divisions: 6,
                      label: _wordCount.toString(),
                      onChanged: (value) => setState(() => _wordCount = value.round()),
                    ),
                    Text(
                      strings.countOfWords(_wordCount),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24.0),

            // Добавление своих слов
            _buildSectionTitle(_strings.addYourWord),
            TextField(
              controller: _wordController,
              decoration: InputDecoration(
                hintText: strings.enterWord,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                suffixIcon: IconButton(
                  onPressed: _addCustomWord,
                  icon: const Icon(Icons.add_circle),
                ),
              ),
              onSubmitted: (_) => _addCustomWord(),
            ),
            const SizedBox(height: 16.0),

            // Разделитель
            _buildSectionTitle(_strings.passphraseDelimiter),
            TextField(
              maxLength: 1,
              decoration: InputDecoration(
                hintText: '-',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              onSubmitted: (value) => setState(() => _delimiter = value),
            ),
            const SizedBox(height: 24.0),

            // Список слов
            if (_customWords.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionTitle(_strings.yourWords),
                  TextButton.icon(
                    onPressed: () => setState(() => _customWords.clear()),
                    icon: const Icon(Icons.delete_sweep, size: 18.0),
                    label: Text(_strings.clear),
                  ),
                ],
              ),
              Container(
                constraints: const BoxConstraints(maxHeight: 200.0),
                decoration: BoxDecoration(
                  color: context.colors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _customWords.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(_customWords[index]),
                      trailing: IconButton(
                        onPressed: () => setState(() => _customWords.removeAt(index)),
                        icon: const Icon(Icons.close, size: 18.0),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24.0),
            ],

            // Кнопка генерации
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _generatePassphrase,
                icon: const Icon(Icons.autorenew, size: 24.0),
                label: Text(
                  _strings.generate,
                  style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32.0),

            // Результат
            if (_generatedPhrase.isNotEmpty) ...[
              _buildSectionTitle(_strings.generatedPassphrase),
              const SizedBox(height: 8.0),
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: context.colors.primaryContainer.withAlpha(77),
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(color: context.colors.borderLight),
                ),
                child: SelectableText(
                  _generatedPhrase,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 18.0,
                    letterSpacing: 1.2,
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

  @override
  void dispose() {
    _wordController.dispose();
    super.dispose();
  }
}