import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/history/application/history_list_controller.dart';
import 'package:safebox/features/history/application/history_list_state.dart';

class HistoryAppBarActions extends ConsumerWidget {
  const HistoryAppBarActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasEntries = ref.watch(
      historyListControllerProvider.select(
        (s) =>
            s.value is HistoryListLoaded &&
            (s.value as HistoryListLoaded).entries.isNotEmpty,
      ),
    );
    if (!hasEntries) return const SizedBox.shrink();

    return IconButton(
      icon: const Icon(Icons.checklist),
      tooltip: context.l10n.historySelect,
      onPressed: () => ref
          .read(historyListControllerProvider.notifier)
          .toggleSelectionMode(),
    );
  }
}
