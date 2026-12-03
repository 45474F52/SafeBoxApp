import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/services/clipboard_service.dart';
import 'package:safebox/core/utils/clipboard_policy.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/shared/widgets/app_card.dart';
import 'package:share_plus/share_plus.dart';

class SharesScreen extends ConsumerWidget {
  const SharesScreen({
    super.key,
    required this.shares,
    required this.threshold,
  });
  final List<Sensitive<String>> shares;
  final int threshold;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.sharesTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: l10n.sharesShareAll,
            onPressed: () => _shareAll(l10n),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: shares.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: AppCard(
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(l10n.sharesWarning(threshold, shares.length)),
                    ),
                  ],
                ),
              ),
            );
          }
          final i = index - 1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              child: Row(
                children: [
                  CircleAvatar(child: Text('${i + 1}')),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      shares[i].value,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy_outlined),
                    tooltip: l10n.copy,
                    onPressed: () => _copy(ref, l10n, shares[i].value),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _copy(WidgetRef ref, AppLocalizations l10n, String value) async {
    await ref
        .read(clipboardServiceProvider)
        .copy(value, autoClear: ClipboardPolicy.secretTtl);
  }

  Future<void> _shareAll(AppLocalizations l10n) async {
    await SharePlus.instance.share(
      ShareParams(text: l10n.sharesShareAllText(shares.length, threshold)),
    );
  }
}
