import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/passphrase_defaults.dart';
import 'package:safebox/features/generator/domain/passphrase_generator.dart';

/// Опции режима «Парольная фраза».
class PassphraseOptions extends StatelessWidget {
  const PassphraseOptions({
    super.key,
    required this.settings,
    required this.onWordCountChanged,
    required this.onSeparatorChanged,
    required this.onCapitalizeChanged,
    required this.onAddNumberChanged,
  });

  final PassphraseDefaults settings;
  final ValueChanged<int> onWordCountChanged;
  final ValueChanged<String> onSeparatorChanged;
  final ValueChanged<bool> onCapitalizeChanged;
  final ValueChanged<bool> onAddNumberChanged;

  static const _separators = ['-', ' ', '.', ','];

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final separator = _separators.contains(settings.separator)
        ? settings.separator
        : '-';
    final bits = PassphraseGenerator.entropyBits(
      wordCount: settings.wordCount,
      addNumber: settings.addNumber,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.passphraseWordCount(settings.wordCount),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Slider(
          value: settings.wordCount.toDouble(),
          min: PassphraseGenerator.minWords.toDouble(),
          max: PassphraseGenerator.maxWords.toDouble(),
          divisions:
              PassphraseGenerator.maxWords - PassphraseGenerator.minWords,
          label: '${settings.wordCount}',
          onChanged: (v) => onWordCountChanged(v.round()),
        ),
        Text(
          s.passphraseEntropy(bits.round()),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: separator,
          decoration: InputDecoration(labelText: s.passphraseSeparator),
          items: [
            DropdownMenuItem(
              value: '-',
              child: Text(s.passphraseSeparatorDash),
            ),
            DropdownMenuItem(
              value: ' ',
              child: Text(s.passphraseSeparatorSpace),
            ),
            DropdownMenuItem(value: '.', child: Text(s.passphraseSeparatorDot)),
            DropdownMenuItem(
              value: ',',
              child: Text(s.passphraseSeparatorComma),
            ),
          ],
          onChanged: (v) {
            if (v != null) onSeparatorChanged(v);
          },
        ),
        CheckboxListTile(
          value: settings.capitalize,
          onChanged: (v) => onCapitalizeChanged(v ?? false),
          title: Text(s.passphraseCapitalize),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        CheckboxListTile(
          value: settings.addNumber,
          onChanged: (v) => onAddNumberChanged(v ?? false),
          title: Text(s.passphraseAddNumber),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }
}
