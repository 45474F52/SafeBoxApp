import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_empty_state.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';
import 'package:safebox/features/history/application/history_delete_progress.dart';
import 'package:safebox/features/history/application/history_list_controller.dart';
import 'package:safebox/features/history/application/history_list_state.dart';
import 'package:safebox/features/history/application/history_restore_progress.dart';

import 'history_list_item.dart';
import 'history_restore_dialog.dart';

class HistoryListScreen extends ConsumerStatefulWidget {
  const HistoryListScreen({super.key});

  @override
  ConsumerState<HistoryListScreen> createState() => _HistoryListScreenState();
}

class _HistoryListScreenState extends ConsumerState<HistoryListScreen> {
  bool _restoreDialogOpen = false;

  @override
  Widget build(BuildContext context) {
    ref.listen<HistoryRestoreProgress?>(
      historyRestoreProgressProvider,
      _onRestoreProgress,
    );
    ref.listen<HistoryDeleteProgress?>(
      historyDeleteProgressProvider,
      _onDeleteProgress,
    );

    final asyncState = ref.watch(historyListControllerProvider);
    final controller = ref.read(historyListControllerProvider.notifier);

    return Scaffold(
      body: asyncState.when(
        loading: () => const AppSkeletonList(
          itemCount: 8,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        error: (_, _) => AppErrorRetry(
          message: context.l10n.historyLoadError,
          retryLabel: context.l10n.commonRetry,
          onRetry: controller.retry,
        ),
        data: (viewState) => switch (viewState) {
          HistoryListLoading() => const AppSkeletonList(
            itemCount: 8,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          HistoryListError() => AppErrorRetry(
            message: context.l10n.historyLoadError,
            retryLabel: context.l10n.commonRetry,
            onRetry: controller.retry,
          ),
          HistoryListLoaded() => _HistoryBody(state: viewState),
        },
      ),
    );
  }

  void _onRestoreProgress(
    HistoryRestoreProgress? prev,
    HistoryRestoreProgress? next,
  ) {
    if (!mounted || next == null) return;

    if (!next.isDone && !_restoreDialogOpen) {
      _restoreDialogOpen = true;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const HistoryRestoreDialog(),
      ).then((_) => _restoreDialogOpen = false);
    }

    if (next.isDone) {
      if (_restoreDialogOpen) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      _showRestoreResult(next);
      ref.read(historyRestoreProgressProvider.notifier).clear();
    }
  }

  /// Диалог удаления закрывает себя сам; здесь — итог и очистка провайдера.
  void _onDeleteProgress(
    HistoryDeleteProgress? prev,
    HistoryDeleteProgress? next,
  ) {
    if (!mounted || next == null || !next.isDone) return;
    _showDeleteResult(next);
    ref.read(historyDeleteProgressProvider.notifier).clear();
  }

  void _showRestoreResult(HistoryRestoreProgress result) {
    final String message;
    if (result.cancelled) {
      message = context.l10n.historyRestoreCancelled(
        result.restored,
        result.total,
      );
    } else if (result.restored > 0) {
      message = context.l10n.historyRestoredCount(result.restored);
    } else {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showDeleteResult(HistoryDeleteProgress result) {
    final String message;
    if (result.cancelled) {
      message = context.l10n.historyDeleteCancelled(
        result.deleted,
        result.total,
      );
    } else if (result.deleted > 0) {
      message = context.l10n.historyDeletedCount(result.deleted);
    } else {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _HistoryBody extends ConsumerWidget {
  const _HistoryBody({required this.state});

  final HistoryListLoaded state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(historyListControllerProvider.notifier);

    ref.listen(
      historyListControllerProvider.select(
        (s) => s.value is HistoryListLoaded
            ? (s.value as HistoryListLoaded).errorMessageKey
            : null,
      ),
      (_, next) {
        if (next == null) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_resolveError(context.l10n, next))),
        );
        controller.dismissError();
      },
    );

    ref.listen(
      historyListControllerProvider.select(
        (s) => s.value is HistoryListLoaded
            ? (s.value as HistoryListLoaded).refreshErrorKey
            : null,
      ),
      (_, next) {
        if (next == null) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.historyRefreshFailed)),
        );
      },
    );

    if (state.entries.isEmpty) {
      return AppEmptyState(
        icon: Icons.history_outlined,
        title: context.l10n.historyEmptyTitle,
        description: context.l10n.historyEmptyDescription,
      );
    }

    return CenteredFormLayout(
      maxWidth: 900,
      child: RefreshIndicator(
        onRefresh: controller.refresh,
        child: Stack(
          children: [
            ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              itemCount: state.entries.length,
              itemBuilder: (context, index) {
                final entry = state.entries[index];

                return RepaintBoundary(
                  child: HistoryListItem(
                    key: ValueKey(entry.id),
                    entry: entry,
                    isSelectionMode: state.isSelectionMode,
                    isSelected: state.selectedIds.contains(entry.id),
                    onTap: () => state.isSelectionMode
                        ? controller.toggleSelection(entry.id)
                        : null,
                    onLongPress: () => controller.toggleSelection(entry.id),
                  ),
                );
              },
            ),
            if (state.isRefreshing)
              const Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: LinearProgressIndicator(minHeight: 2),
              ),
          ],
        ),
      ),
    );
  }

  String _resolveError(AppLocalizations s, String key) {
    switch (key) {
      case 'history.rollbackFailed':
        return s.historyRollbackFailed;
      case 'history.rollbackPartial':
        return s.historyRollbackPartial;
      case 'history.deleteFailed':
        return s.historyDeleteFailed;
      default:
        return s.historyLoadError;
    }
  }
}
