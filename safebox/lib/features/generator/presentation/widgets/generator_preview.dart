import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/core/utils/sensitive.dart';

class GeneratorPreview extends ConsumerWidget {
  const GeneratorPreview({
    super.key,
    required this.value,
    required this.onRegenerate,
    this.onUse,
  });

  final String value;
  final VoidCallback onRegenerate;
  final VoidCallback? onUse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectableText(
            value.isEmpty ? '—' : value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontFamily: 'monospace',
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton(
                tooltip: context.l10n.generatorRegenerate,
                icon: const Icon(Icons.refresh),
                onPressed: onRegenerate,
              ),
              IconButton(
                tooltip: context.l10n.generatorCopy,
                icon: const Icon(Icons.copy),
                onPressed: value.isEmpty
                    ? null
                    : () async {
                        await ref
                            .read(clipboardServiceProvider)
                            .copySensitive(Sensitive(value));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(context.l10n.passwordsCopied)),
                        );
                      },
              ),
              const Spacer(),
              if (onUse != null)
                FilledButton(
                  onPressed: value.isEmpty ? null : onUse,
                  child: Text(context.l10n.generatorUse),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
