import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/services/clipboard_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    final s = AppLocalizations.of(context);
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
                tooltip: s.generatorRegenerate,
                icon: const Icon(Icons.refresh),
                onPressed: onRegenerate,
              ),
              IconButton(
                tooltip: s.generatorCopy,
                icon: const Icon(Icons.copy),
                onPressed: value.isEmpty
                    ? null
                    : () async {
                        final cb = ref.read(clipboardServiceProvider);
                        await cb.copy(
                          value,
                          autoClear: const Duration(seconds: 30),
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.passwordsCopied)),
                        );
                      },
              ),
              const Spacer(),
              if (onUse != null)
                FilledButton(
                  onPressed: value.isEmpty ? null : onUse,
                  child: Text(s.generatorUse),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
