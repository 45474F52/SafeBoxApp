import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/debug/presentation/log_screen.dart';
import 'package:safebox/features/sync/application/sync_controller.dart';

class SyncAppBarActions extends ConsumerWidget {
  const SyncAppBarActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(syncControllerProvider.select((s) => s.busy));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (kDebugMode)
          IconButton(
            icon: const Icon(Icons.article_outlined),
            tooltip: context.l10n.syncLogs,
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const LogsScreen())),
          ),
        IconButton(
          icon: const Icon(Icons.restart_alt),
          tooltip: context.l10n.syncRestart,
          onPressed: busy
              ? null
              : () => ref.read(syncControllerProvider.notifier).restart(),
        ),
      ],
    );
  }
}
