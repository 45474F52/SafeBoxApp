import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/generator_defaults.dart';

class GeneratorOptions extends StatelessWidget {
  const GeneratorOptions({
    super.key,
    required this.settings,
    required this.onLengthChanged,
    required this.onLowercaseChanged,
    required this.onUppercaseChanged,
    required this.onDigitsChanged,
    required this.onSymbolsChanged,
    required this.onExcludeSimilarChanged,
    required this.onExcludeAmbiguousChanged,
  });

  final GeneratorDefaults settings;
  final ValueChanged<int> onLengthChanged;
  final ValueChanged<bool> onLowercaseChanged;
  final ValueChanged<bool> onUppercaseChanged;
  final ValueChanged<bool> onDigitsChanged;
  final ValueChanged<bool> onSymbolsChanged;
  final ValueChanged<bool> onExcludeSimilarChanged;
  final ValueChanged<bool> onExcludeAmbiguousChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(context.l10n.generatorLength),
            const Spacer(),
            Text('${settings.length}'),
          ],
        ),
        Slider(
          value: settings.length.toDouble(),
          min: 4,
          max: 128,
          divisions: 124,
          onChanged: (v) => onLengthChanged(v.round()),
        ),
        CheckboxListTile(
          value: settings.lowercase,
          onChanged: (v) => onLowercaseChanged(v ?? false),
          title: Text(context.l10n.generatorLowercase),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
        ),
        CheckboxListTile(
          value: settings.uppercase,
          onChanged: (v) => onUppercaseChanged(v ?? false),
          title: Text(context.l10n.generatorUppercase),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
        ),
        CheckboxListTile(
          value: settings.digits,
          onChanged: (v) => onDigitsChanged(v ?? false),
          title: Text(context.l10n.generatorDigits),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
        ),
        CheckboxListTile(
          value: settings.symbols,
          onChanged: (v) => onSymbolsChanged(v ?? false),
          title: Text(context.l10n.generatorSymbols),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
        ),
        const Divider(),
        CheckboxListTile(
          value: settings.excludeSimilar,
          onChanged: (v) => onExcludeSimilarChanged(v ?? false),
          title: Text(context.l10n.generatorExcludeSimilar),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
        ),
        CheckboxListTile(
          value: settings.excludeAmbiguous,
          onChanged: (v) => onExcludeAmbiguousChanged(v ?? false),
          title: Text(context.l10n.generatorExcludeAmbiguous),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
        ),
      ],
    );
  }
}
