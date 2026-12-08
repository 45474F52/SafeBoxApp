import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/generator/application/generator_controller.dart';
import 'package:safebox/features/generator/presentation/widgets/generator_options.dart';
import 'package:safebox/features/generator/presentation/widgets/generator_preview.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';

/// Отдельный экран-генератор (вход из меню/дашборда).
class GeneratorScreen extends ConsumerStatefulWidget {
  const GeneratorScreen({super.key});

  @override
  ConsumerState<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends ConsumerState<GeneratorScreen> {
  @override
  void dispose() {
    ref.read(generatorControllerProvider.notifier).persistSettings();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(generatorControllerProvider);
    final ctl = ref.read(generatorControllerProvider.notifier);
    final s = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.generatorTitle)),
      body: CenteredFormLayout(
        maxWidth: 640,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GeneratorPreview(
              value: state.preview,
              onRegenerate: ctl.regenerate,
            ),
            const SizedBox(height: 24),
            GeneratorOptions(
              settings: state.settings,
              onLengthChanged: ctl.setLength,
              onLowercaseChanged: ctl.setLowercase,
              onUppercaseChanged: ctl.setUppercase,
              onDigitsChanged: ctl.setDigits,
              onSymbolsChanged: ctl.setSymbols,
              onExcludeSimilarChanged: ctl.setExcludeSimilar,
              onExcludeAmbiguousChanged: ctl.setExcludeAmbiguous,
            ),
          ],
        ),
      ),
    );
  }
}
