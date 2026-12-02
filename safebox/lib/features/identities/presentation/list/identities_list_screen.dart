import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/identities/application/identities_list_controller.dart';
import 'package:safebox/features/identities/application/identities_list_state.dart';
import 'package:safebox/shared/widgets/app_empty_state.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';

import 'identities_filter_bar.dart';
import 'identities_list_item.dart';
import 'identities_search_bar.dart';

enum _IdentitiesMenu { add, deleteAll }

class IdentitiesListScreen extends ConsumerWidget {
  const IdentitiesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(identitiesListControllerProvider);
    final controller = ref.read(identitiesListControllerProvider.notifier);
    final strings = AppLocalizations.of(context);

    final value = asyncState.value;
    final data = value is IdentitiesListLoaded ? value : null;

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
                  tooltip: strings.identitiesDelete,
                  onPressed: selectedCount == 0
                      ? null
                      : controller.deleteSelected,
                ),
              ]
            : [
                PopupMenuButton<_IdentitiesMenu>(
                  onSelected: (action) {
                    switch (action) {
                      case _IdentitiesMenu.add:
                        context.push('/vault/identities/edit');
                      case _IdentitiesMenu.deleteAll:
                        _confirmDeleteAll(
                          context,
                          controller,
                          data?.items.length ?? 0,
                        );
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _IdentitiesMenu.add,
                      child: Text(strings.identitiesAdd),
                    ),
                    PopupMenuItem(
                      value: _IdentitiesMenu.deleteAll,
                      enabled: data?.items.isNotEmpty ?? false,
                      child: Text(strings.identitiesDelete),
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
          message: strings.identitiesLoadError,
          retryLabel: strings.commonRetry,
          onRetry: controller.retry,
        ),
        data: (viewState) => switch (viewState) {
          IdentitiesListLoading() => const AppSkeletonList(
            itemCount: 5,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          IdentitiesListError(messageKey: _) => AppErrorRetry(
            message: strings.identitiesLoadError,
            retryLabel: strings.commonRetry,
            onRetry: controller.retry,
          ),
          IdentitiesListLoaded() => _IdentitiesBody(data: viewState),
        },
      ),
    );
  }

  Future<void> _confirmDeleteAll(
    BuildContext context,
    IdentitiesListController controller,
    int count,
  ) async {
    final strings = AppLocalizations.of(context);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.identitiesDeleteAllConfirmTitle),
        content: Text(strings.identitiesDeleteAllConfirmMessage(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(strings.identitiesDelete),
          ),
        ],
      ),
    );

    if (!context.mounted || ok != true) return;

    controller.deleteAll();
  }
}

class _IdentitiesBody extends ConsumerWidget {
  const _IdentitiesBody({required this.data});

  final IdentitiesListLoaded data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(identitiesListControllerProvider.notifier);
    final strings = AppLocalizations.of(context);

    final filtered = data.hasActiveFilters;

    ref.listen(
      identitiesListControllerProvider.select(
        (s) => s.value is IdentitiesListLoaded
            ? (s.value as IdentitiesListLoaded).refreshErrorKey
            : null,
      ),
      (_, next) {
        if (next == null) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.identitiesRefreshFailed)),
        );
      },
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: IdentitiesSearchBar(
            initialValue: data.filters.query,
            onChanged: controller.setQuery,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: IdentitiesFilterBar(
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
                  icon: filtered ? Icons.search_off : Icons.person_outline,
                  title: filtered
                      ? strings.identitiesSearchEmptyTitle
                      : strings.identitiesEmptyTitle,
                  description: filtered
                      ? strings.identitiesSearchEmptyDescription
                      : strings.identitiesEmptyDescription,
                  ctaLabel: filtered
                      ? strings.identitiesResetFilters
                      : strings.identitiesAdd,
                  onCtaPressed: filtered
                      ? controller.resetFilters
                      : () => context.push('/vault/identities/edit'),
                )
              : _IdentitiesListView(data: data),
        ),
      ],
    );
  }
}

class _IdentitiesListView extends ConsumerWidget {
  const _IdentitiesListView({required this.data});

  final IdentitiesListLoaded data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(identitiesListControllerProvider.notifier);

    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: Stack(
        children: [
          ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            itemExtent: kIdentityRowExtent,
            itemCount: data.items.length,
            itemBuilder: (context, index) {
              final item = data.items[index];

              return RepaintBoundary(
                child: IdentitiesListItem(
                  key: ValueKey(item.id),
                  item: item,
                  isSelectionMode: data.isSelectionMode,
                  isSelected: data.selectedIds.contains(item.id),
                  onTap: () => data.isSelectionMode
                      ? controller.toggleSelection(item.id)
                      : context.push('/vault/identities/edit?id=${item.id}'),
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