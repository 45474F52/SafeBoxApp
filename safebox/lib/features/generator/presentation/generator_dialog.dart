import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/generator/application/generator_controller.dart';
import 'package:safebox/features/generator/presentation/widgets/generator_options.dart';
import 'package:safebox/features/generator/presentation/widgets/generator_preview.dart';

/// Диалог-генератор, вызывается из формы edit.
/// Возвращает сгенерированный пароль или null (отмена).
Future<String?> showGeneratorDialog(
  BuildContext context, {
  String? initialFromState,
}) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => const _GeneratorDialog(),
  );
}

class _GeneratorDialog extends ConsumerStatefulWidget {
  const _GeneratorDialog();

  @override
  ConsumerState<_GeneratorDialog> createState() => _GeneratorDialogState();
}

class _GeneratorDialogState extends ConsumerState<_GeneratorDialog> {
  late final GeneratorController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(generatorControllerProvider.notifier);
  }

  @override
  void dispose() {
    _controller.persistSettings();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(generatorControllerProvider);
    final ctl = _controller;
    final s = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(s.generatorTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GeneratorPreview(
                value: state.preview,
                onRegenerate: ctl.regenerate,
              ),
              const SizedBox(height: 16),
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
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: state.hasError || state.preview.isEmpty
              ? null
              : () => Navigator.of(context).pop(state.preview),
          child: Text(s.generatorUse),
        ),
      ],
    );
  }
}
