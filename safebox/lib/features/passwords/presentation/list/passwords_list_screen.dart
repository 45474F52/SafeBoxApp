import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/passwords/application/passwords_list_controller.dart';
import 'package:safebox/features/passwords/application/passwords_list_state.dart';
import 'package:safebox/features/passwords/presentation/edit/passwords_edit_controller.dart';
import 'package:safebox/features/passwords/presentation/list/passwords_active_chips.dart';
import 'package:safebox/features/passwords/presentation/list/passwords_detail_pane.dart';
import 'package:safebox/features/passwords/presentation/list/passwords_filter_sheet.dart';
import 'package:safebox/shared/hotkeys/new_entry_request.dart';
import 'package:safebox/shared/layout/breakpoints.dart';
import 'package:safebox/shared/layout/master_detail_scaffold.dart';
import 'package:safebox/shared/widgets/app_empty_state.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';
import 'package:safebox/shared/widgets/unsaved_changes_dialog.dart';
import 'package:safebox/shared/widgets/vault_fab.dart';
import 'passwords_filter_bar.dart';
import 'passwords_list_item.dart';
import 'passwords_search_bar.dart';

enum _PasswordsMenu { analysis, deleteAll }

class PasswordsListScreen extends ConsumerStatefulWidget {
  const PasswordsListScreen({super.key});

  @override
  ConsumerState<PasswordsListScreen> createState() =>
      _PasswordsListScreenState();
}

class _PasswordsListScreenState extends ConsumerState<PasswordsListScreen> {
  String? _selectedId;
  bool _creating = false;

  bool get _paneOpen => _selectedId != null || _creating;
  String? get _paneParam => _creating ? null : _selectedId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.listenManual<int>(newEntryRequestProvider, (prev, next) {
        if (!mounted) return;
        final path = GoRouter.of(
          context,
        ).routerDelegate.currentConfiguration.uri.path;
        if (!path.startsWith('/vault/passwords')) return;
        final wide = MediaQuery.sizeOf(context).width >= Breakpoints.wide;
        _create(wide);
      });
    });
  }

  void _clearPane() => setState(() {
    _selectedId = null;
    _creating = false;
  });

  /// Переключение правой панели с защитой несохранённых изменений.
  Future<void> _guardSwitch(VoidCallback apply) async {
    if (!_paneOpen) {
      apply();
      return;
    }

    final param = _paneParam;
    final state = ref.read(passwordsEditControllerProvider(param));

    if (!state.isDirty || state.isSaved || state.isDeleted) {
      apply();
      return;
    }

    final s = AppLocalizations.of(context);
    final choice = await showUnsavedChangesDialog(
      context,
      title: s.passwordsUnsavedTitle,
      message: s.passwordsUnsavedMessage,
      saveLabel: s.passwordsUnsavedSave,
      discardLabel: s.passwordsUnsavedDiscard,
      cancelLabel: s.passwordsUnsavedCancel,
    );

    if (!mounted) return;

    switch (choice) {
      case UnsavedChoice.save:
        await ref.read(passwordsEditControllerProvider(param).notifier).save();
        if (!mounted) return;
        if (ref.read(passwordsEditControllerProvider(param)).errors.isEmpty) {
          apply();
        }
      case UnsavedChoice.discard:
        apply();
      case UnsavedChoice.cancel:
      case null:
        break;
    }
  }

  void _openItem(String id, bool wide) {
    if (!wide) {
      context.push('/vault/passwords/edit?id=$id');
      return;
    }
    _guardSwitch(
      () => setState(() {
        _selectedId = id;
        _creating = false;
      }),
    );
  }

  void _create(bool wide) {
    if (!wide) {
      context.push('/vault/passwords/edit');
      return;
    }
    _guardSwitch(
      () => setState(() {
        _selectedId = null;
        _creating = true;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = Breakpoints.isWide(constraints.maxWidth);
        final asyncState = ref.watch(passwordsListControllerProvider);
        final controller = ref.read(passwordsListControllerProvider.notifier);
        final strings = AppLocalizations.of(context);
        final value = asyncState.value;
        final data = value is PasswordsListLoaded ? value : null;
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
            title: selection
                ? Text(strings.selectedCount(selectedCount))
                : null,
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
                      tooltip: strings.passwordsDelete,
                      onPressed: selectedCount == 0
                          ? null
                          : controller.deleteSelected,
                    ),
                  ]
                : [
                    PopupMenuButton<_PasswordsMenu>(
                      onSelected: (action) {
                        switch (action) {
                          case _PasswordsMenu.analysis:
                            context.push('/vault/security');
                          case _PasswordsMenu.deleteAll:
                            _confirmDeleteAll(
                              context,
                              controller,
                              data?.items.length ?? 0,
                            );
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: _PasswordsMenu.analysis,
                          enabled: data?.items.isNotEmpty ?? false,
                          child: Text(strings.securityAnalysisTitle),
                        ),
                        PopupMenuItem(
                          value: _PasswordsMenu.deleteAll,
                          enabled: data?.items.isNotEmpty ?? false,
                          child: Text(strings.passwordsDelete),
                        ),
                      ],
                    ),
                  ],
          ),
          floatingActionButton:
              (selection || data == null || data.items.isEmpty || _paneOpen)
              ? null
              : VaultFab(
                  label: strings.vaultAddEntry,
                  onPressed: () => _create(wide),
                ),
          body: MasterDetailScaffold(
            hasDetail: wide && _paneOpen,
            detailBuilder: (_) => PasswordsDetailPane(
              id: _paneParam,
              onClose: () => _guardSwitch(_clearPane),
              onDeleted: _clearPane,
            ),
            master: asyncState.when(
              loading: () => const AppSkeletonList(
                itemCount: 5,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              error: (error, stackTrace) => AppErrorRetry(
                message: strings.passwordsLoadError,
                retryLabel: strings.commonRetry,
                onRetry: controller.retry,
              ),
              data: (viewState) => switch (viewState) {
                PasswordsListLoading() => const AppSkeletonList(
                  itemCount: 5,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                PasswordsListError(messageKey: _) => AppErrorRetry(
                  message: strings.passwordsLoadError,
                  retryLabel: strings.commonRetry,
                  onRetry: controller.retry,
                ),
                PasswordsListLoaded() => _PasswordsBody(
                  data: viewState,
                  onOpen: (id) => _openItem(id, wide),
                  onCreate: () => _create(wide),
                ),
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteAll(
    BuildContext context,
    PasswordsListController controller,
    int count,
  ) async {
    final strings = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.passwordsDeleteAllConfirmTitle),
        content: Text(strings.passwordsDeleteAllConfirmMessage(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(strings.passwordsDelete),
          ),
        ],
      ),
    );
    if (!context.mounted || ok != true) return;
    controller.deleteAll();
  }
}

class _PasswordsBody extends ConsumerWidget {
  const _PasswordsBody({
    required this.data,
    required this.onOpen,
    required this.onCreate,
  });

  final PasswordsListLoaded data;
  final ValueChanged<String> onOpen;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(passwordsListControllerProvider.notifier);
    final strings = AppLocalizations.of(context);
    final filtered = data.hasActiveFilters;

    ref.listen(
      passwordsListControllerProvider.select(
        (s) => (s.value is PasswordsListLoaded)
            ? (s.value as PasswordsListLoaded).refreshErrorKey
            : null,
      ),
      (_, next) {
        if (next == null) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(strings.passwordsRefreshFailed)));
      },
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: PasswordsSearchBar(
            initialValue: data.filters.query,
            onChanged: controller.setQuery,
          ),
        ),
        PasswordsActiveChips(
          filters: data.filters,
          onClearDateRange: () => controller.setDateRange(null),
          onClearHasTotp: () => controller.setHasTotp(null),
          onClearStrength: () =>
              controller.setStrengthFilter(PasswordsStrengthFilter.all),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: PasswordsFilterBar(
            filters: data.filters,
            availableTags: data.availableTags,
            onTagChanged: controller.setTag,
            onFavoritesToggle: controller.toggleFavoritesOnly,
            onSortChanged: controller.setSort,
            onOpenFilters: () => _openFilterSheet(context, ref, data.filters),
          ),
        ),
        Expanded(
          child: data.items.isEmpty
              ? AppEmptyState(
                  icon: filtered ? Icons.search_off : Icons.lock_outline,
                  title: filtered
                      ? strings.passwordsSearchEmptyTitle
                      : strings.passwordsEmptyTitle,
                  description: filtered
                      ? strings.passwordsSearchEmptyDescription
                      : strings.passwordsEmptyDescription,
                  ctaLabel: filtered
                      ? strings.passwordsResetFilters
                      : strings.passwordsAdd,
                  onCtaPressed: filtered ? controller.resetFilters : onCreate,
                )
              : _PasswordsListView(data: data, onOpen: onOpen),
        ),
      ],
    );
  }

  void _openFilterSheet(
    BuildContext context,
    WidgetRef ref,
    PasswordsListFilters filters,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => PasswordsFilterSheet(
        filters: filters,
        onApply: (newFilters) {
          ref
              .read(passwordsListControllerProvider.notifier)
              .setDateRange(newFilters.dateRange);
          ref
              .read(passwordsListControllerProvider.notifier)
              .setDateField(newFilters.dateField);
          ref
              .read(passwordsListControllerProvider.notifier)
              .setHasTotp(newFilters.hasTotp);
          ref
              .read(passwordsListControllerProvider.notifier)
              .setStrengthFilter(newFilters.strengthFilter);
        },
        onReset: () =>
            ref.read(passwordsListControllerProvider.notifier).resetFilters(),
      ),
    );
  }
}

class _PasswordsListView extends ConsumerWidget {
  const _PasswordsListView({required this.data, required this.onOpen});

  final PasswordsListLoaded data;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(passwordsListControllerProvider.notifier);
    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final medium = Breakpoints.isMedium(constraints.maxWidth);
          return Stack(
            children: [
              ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  medium ? 24 : 8,
                  8,
                  medium ? 24 : 8,
                  VaultFabTokens.listBottomPadding,
                ),
                itemExtent: medium
                    ? kPasswordRowExtent * 1.1
                    : kPasswordRowExtent,
                itemCount: data.items.length,
                itemBuilder: (context, index) {
                  final item = data.items[index];
                  return RepaintBoundary(
                    child: PasswordsListItem(
                      key: ValueKey(item.id),
                      item: item,
                      isSelectionMode: data.isSelectionMode,
                      isSelected: data.selectedIds.contains(item.id),
                      onTap: () => data.isSelectionMode
                          ? controller.toggleSelection(item.id)
                          : onOpen(item.id),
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
          );
        },
      ),
    );
  }
}
