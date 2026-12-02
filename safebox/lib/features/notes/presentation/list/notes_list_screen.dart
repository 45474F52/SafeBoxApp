import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/notes/application/notes_list_controller.dart';
import 'package:safebox/features/notes/application/notes_list_state.dart';
import 'package:safebox/shared/widgets/app_empty_state.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';

import 'notes_filter_bar.dart';
import 'notes_list_item.dart';
import 'notes_search_bar.dart';

enum _NotesMenu { add, deleteAll }

class NotesListScreen extends ConsumerWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(notesListControllerProvider);
    final controller = ref.read(notesListControllerProvider.notifier);
    final strings = AppLocalizations.of(context);

    final value = asyncState.value;
    final data = value is NotesListLoaded ? value : null;

    final selection = data?.isSelectionMode ?? false;
    final selectedCount = data?.selectedIds.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        leading: selection
            ? IconButton(
                icon: const Icon(Icons.close),
                tooltip: strings.close,
                onPressed: controller.toggleSelectionMode,
              )
            : null,
        title: selection ? Text(strings.selectedCount(selectedCount)) : null,
        actions: selection
            ? [
                IconButton(
                  icon: const Icon(Icons.select_all),
                  tooltip: strings.checkAll,
                  onPressed: (data?.isAllSelected ?? false)
                      ? null
                      : controller.selectAll,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: Theme.of(context).colorScheme.error,
                  tooltip: strings.notesDelete,
                  onPressed: selectedCount == 0
                      ? null
                      : controller.deleteSelected,
                ),
              ]
            : [
                PopupMenuButton<_NotesMenu>(
                  onSelected: (action) {
                    switch (action) {
                      case _NotesMenu.add:
                        context.push('/vault/notes/edit');
                      case _NotesMenu.deleteAll:
                        _confirmDeleteAll(
                          context,
                          controller,
                          data?.items.length ?? 0,
                        );
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _NotesMenu.add,
                      child: Text(strings.notesAdd),
                    ),
                    PopupMenuItem(
                      value: _NotesMenu.deleteAll,
                      enabled: data?.items.isNotEmpty ?? false,
                      child: Text(strings.notesDelete),
                    ),
                  ],
                ),
              ],
      ),
      body: asyncState.when(
        loading: () => const AppSkeletonList(
          itemCount: 5,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        error: (error, stackTrace) => AppErrorRetry(
          message: strings.notesLoadError,
          retryLabel: strings.commonRetry,
          onRetry: controller.retry,
        ),
        data: (viewState) => switch (viewState) {
          NotesListLoading() => const AppSkeletonList(
            itemCount: 5,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          NotesListError(messageKey: _) => AppErrorRetry(
            message: strings.notesLoadError,
            retryLabel: strings.commonRetry,
            onRetry: controller.retry,
          ),
          NotesListLoaded() => _NotesBody(data: viewState),
        },
      ),
    );
  }

  Future<void> _confirmDeleteAll(
    BuildContext context,
    NotesListController controller,
    int count,
  ) async {
    final strings = AppLocalizations.of(context);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.notesDeleteAllConfirmTitle),
        content: Text(strings.notesDeleteAllConfirmMessage(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(strings.notesDelete),
          ),
        ],
      ),
    );

    if (!context.mounted || ok != true) return;

    controller.deleteAll();
  }
}

class _NotesBody extends ConsumerWidget {
  const _NotesBody({required this.data});

  final NotesListLoaded data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(notesListControllerProvider.notifier);
    final strings = AppLocalizations.of(context);

    final filtered = data.hasActiveFilters;

    ref.listen(
      notesListControllerProvider.select(
        (s) => s.value is NotesListLoaded
            ? (s.value as NotesListLoaded).refreshErrorKey
            : null,
      ),
      (_, next) {
        if (next == null) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.notesRefreshFailed)),
        );
      },
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: NotesSearchBar(
            initialValue: data.filters.query,
            onChanged: controller.setQuery,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: NotesFilterBar(
            filters: data.filters,
            availableTags: data.availableTags,
            onTagChanged: controller.setTag,
            onFavoritesToggle: controller.toggleFavoritesOnly,
            onSortChanged: controller.setSort,
          ),
        ),
        Expanded(
          child: data.items.isEmpty
              ? AppEmptyState(
                  icon: filtered ? Icons.search_off : Icons.description,
                  title: filtered
                      ? strings.notesSearchEmptyTitle
                      : strings.notesEmptyTitle,
                  description: filtered
                      ? strings.notesSearchEmptyDescription
                      : strings.notesEmptyDescription,
                  ctaLabel: filtered
                      ? strings.notesResetFilters
                      : strings.notesAdd,
                  onCtaPressed: filtered
                      ? controller.resetFilters
                      : () => context.push('/vault/notes/edit'),
                )
              : _NotesListView(data: data),
        ),
      ],
    );
  }
}

class _NotesListView extends ConsumerWidget {
  const _NotesListView({required this.data});

  final NotesListLoaded data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(notesListControllerProvider.notifier);

    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: Stack(
        children: [
          ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            itemExtent: kNoteRowExtent,
            itemCount: data.items.length,
            itemBuilder: (context, index) {
              final item = data.items[index];

              return RepaintBoundary(
                child: NotesListItem(
                  key: ValueKey(item.id),
                  item: item,
                  isSelectionMode: data.isSelectionMode,
                  isSelected: data.selectedIds.contains(item.id),
                  onTap: () => data.isSelectionMode
                      ? controller.toggleSelection(item.id)
                      : context.push('/vault/notes/edit?id=${item.id}'),
                  onLongPress: () => controller.toggleSelection(item.id),
                  onDelete: () => controller.delete(item),
                ),
              );
            },
          ),
          if (data.isRefreshing)
            const Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: LinearProgressIndicator(minHeight: 2),
            ),
        ],
      ),
    );
  }
}