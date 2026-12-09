import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/generator/application/generator_controller.dart';
import 'package:safebox/features/generator/presentation/generator_view_state.dart';
import 'package:safebox/features/generator/presentation/widgets/generator_options.dart';
import 'package:safebox/features/generator/presentation/widgets/generator_preview.dart';
import 'package:safebox/features/generator/presentation/widgets/passphrase_options.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';

class GeneratorScreen extends ConsumerStatefulWidget {
  const GeneratorScreen({super.key, this.selectionMode = false});

  final bool selectionMode;

  @override
  ConsumerState<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends ConsumerState<GeneratorScreen> {
  late final GeneratorController _ctl;

  @override
  void initState() {
    super.initState();
    _ctl = ref.read(generatorControllerProvider.notifier);
  }

  @override
  void dispose() {
    _ctl.persistSettings();
    super.dispose();
  }

  void _use() {
    final result = _ctl.buildResult();
    if (result == null) return;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(generatorControllerProvider);
    final ctl = _ctl;
    final s = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.generatorTitle)),
      body: CenteredFormLayout(
        maxWidth: 640,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<GeneratorMode>(
              segments: [
                ButtonSegment(
                  value: GeneratorMode.password,
                  label: Text(s.generatorModePassword),
                  icon: const Icon(Icons.password),
                ),
                ButtonSegment(
                  value: GeneratorMode.passphrase,
                  label: Text(s.generatorModePassphrase),
                  icon: const Icon(Icons.short_text),
                ),
              ],
              selected: {state.mode},
              showSelectedIcon: false,
              onSelectionChanged: (v) => ctl.setMode(v.first),
            ),
            const SizedBox(height: 24),
            GeneratorPreview(
              value: state.preview,
              onRegenerate: ctl.regenerate,
              onUse: widget.selectionMode ? _use : null,
            ),
            const SizedBox(height: 24),
            switch (state.mode) {
              GeneratorMode.password => GeneratorOptions(
                settings: state.settings,
                onLengthChanged: ctl.setLength,
                onLowercaseChanged: ctl.setLowercase,
                onUppercaseChanged: ctl.setUppercase,
                onDigitsChanged: ctl.setDigits,
                onSymbolsChanged: ctl.setSymbols,
                onExcludeSimilarChanged: ctl.setExcludeSimilar,
                onExcludeAmbiguousChanged: ctl.setExcludeAmbiguous,
              ),
              GeneratorMode.passphrase => PassphraseOptions(
                settings: state.passphrase,
                onWordCountChanged: ctl.setWordCount,
                onSeparatorChanged: ctl.setSeparator,
                onCapitalizeChanged: ctl.setCapitalize,
                onAddNumberChanged: ctl.setAddNumber,
              ),
            },
          ],
        ),
      ),
    );
  }
}
