import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/identities/application/identities_list_controller.dart';
import 'package:safebox/features/identities/application/identities_list_state.dart';
import 'package:safebox/features/identities/presentation/edit/identities_edit_controller.dart';
import 'package:safebox/features/identities/presentation/list/identities_active_chips.dart';
import 'package:safebox/features/identities/presentation/list/identities_detail_pane.dart';
import 'package:safebox/shared/hotkeys/new_entry_request.dart';
import 'package:safebox/shared/layout/breakpoints.dart';
import 'package:safebox/shared/layout/master_detail_scaffold.dart';
import 'package:safebox/shared/widgets/app_empty_state.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';
import 'package:safebox/shared/widgets/unsaved_changes_dialog.dart';
import 'package:safebox/shared/widgets/vault_fab.dart';
import 'identities_filter_bar.dart';
import 'identities_list_item.dart';
import 'identities_search_bar.dart';

class IdentitiesListScreen extends ConsumerStatefulWidget {
  const IdentitiesListScreen({super.key});

  @override
  ConsumerState<IdentitiesListScreen> createState() =>
      _IdentitiesListScreenState();
}

class _IdentitiesListScreenState extends ConsumerState<IdentitiesListScreen> {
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
        if (!path.startsWith('/vault/identities')) return;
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
    final state = ref.read(identitiesEditControllerProvider(param));
    if (!state.isDirty || state.isSaved || state.isDeleted) {
      apply();
      return;
    }
    final s = AppLocalizations.of(context);
    final choice = await showUnsavedChangesDialog(
      context,
      title: s.identitiesUnsavedTitle,
      message: s.identitiesUnsavedMessage,
      saveLabel: s.identitiesUnsavedSave,
      discardLabel: s.identitiesUnsavedDiscard,
      cancelLabel: s.identitiesUnsavedCancel,
    );
    if (!mounted) return;
    switch (choice) {
      case UnsavedChoice.save:
        await ref.read(identitiesEditControllerProvider(param).notifier).save();
        if (!mounted) return;
        if (ref.read(identitiesEditControllerProvider(param)).errors.isEmpty) {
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
      context.push('/vault/identities/edit?id=$id');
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
      context.push('/vault/identities/edit');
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
                      tooltip: strings.identitiesDelete,
                      onPressed: selectedCount == 0
                          ? null
                          : controller.deleteSelected,
                    ),
                  ]
                : [
                    IconButton(
                      icon: const Icon(Icons.delete_forever),
                      color: Theme.of(context).colorScheme.error,
                      tooltip: strings.identitiesDelete,
                      onPressed: data?.items.isNotEmpty == true
                          ? () => _confirmDeleteAll(
                              context,
                              controller,
                              data?.items.length ?? 0,
                            )
                          : null,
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
            detailBuilder: (_) => IdentitiesDetailPane(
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
                IdentitiesListLoaded() => _IdentitiesBody(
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
  const _IdentitiesBody({
    required this.data,
    required this.onOpen,
    required this.onCreate,
  });

  final IdentitiesListLoaded data;
  final ValueChanged<String> onOpen;
  final VoidCallback onCreate;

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
        IdentitiesActiveChips(
          filters: data.filters,
          onClearEmail: () => controller.setHasEmail(null),
          onClearPhone: () => controller.setHasPhone(null),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: IdentitiesFilterBar(
            filters: data.filters,
            availableTags: data.availableTags,
            onTagChanged: controller.setTag,
            onFavoritesToggle: controller.toggleFavoritesOnly,
            onSortChanged: controller.setSort,
            onHasEmailToggle: controller.toggleHasEmail,
            onHasPhoneToggle: controller.toggleHasPhone,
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
                  onCtaPressed: filtered ? controller.resetFilters : onCreate,
                )
              : _IdentitiesListView(data: data, onOpen: onOpen),
        ),
      ],
    );
  }
}

class _IdentitiesListView extends ConsumerWidget {
  const _IdentitiesListView({required this.data, required this.onOpen});

  final IdentitiesListLoaded data;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(identitiesListControllerProvider.notifier);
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
                    ? kIdentityRowExtent * 1.1
                    : kIdentityRowExtent,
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
