import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/cards/application/cards_list_controller.dart';
import 'package:safebox/features/cards/application/cards_list_state.dart';
import 'package:safebox/features/cards/presentation/edit/cards_edit_controller.dart';
import 'package:safebox/features/cards/presentation/list/cards_active_chips.dart';
import 'package:safebox/features/cards/presentation/list/cards_detail_pane.dart';
import 'package:safebox/shared/hotkeys/new_entry_request.dart';
import 'package:safebox/shared/layout/breakpoints.dart';
import 'package:safebox/shared/layout/master_detail_scaffold.dart';
import 'package:safebox/shared/widgets/app_empty_state.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';
import 'package:safebox/shared/widgets/unsaved_changes_dialog.dart';
import 'package:safebox/shared/widgets/vault_fab.dart';
import 'cards_filter_bar.dart';
import 'cards_list_item.dart';
import 'cards_search_bar.dart';

class CardsListScreen extends ConsumerStatefulWidget {
  const CardsListScreen({super.key});

  @override
  ConsumerState<CardsListScreen> createState() => _CardsListScreenState();
}

class _CardsListScreenState extends ConsumerState<CardsListScreen> {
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
        if (!path.startsWith('/vault/cards')) return;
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
    final state = ref.read(cardsEditControllerProvider(param));
    if (!state.isDirty || state.isSaved || state.isDeleted) {
      apply();
      return;
    }
    final s = AppLocalizations.of(context);
    final choice = await showUnsavedChangesDialog(
      context,
      title: s.cardsUnsavedTitle,
      message: s.cardsUnsavedMessage,
      saveLabel: s.cardsUnsavedSave,
      discardLabel: s.cardsUnsavedDiscard,
      cancelLabel: s.cardsUnsavedCancel,
    );
    if (!mounted) return;
    switch (choice) {
      case UnsavedChoice.save:
        await ref.read(cardsEditControllerProvider(param).notifier).save();
        if (!mounted) return;
        if (ref.read(cardsEditControllerProvider(param)).errors.isEmpty) {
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
      context.push('/vault/cards/edit?id=$id');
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
      context.push('/vault/cards/edit');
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
        final asyncState = ref.watch(cardsListControllerProvider);
        final controller = ref.read(cardsListControllerProvider.notifier);
        final strings = AppLocalizations.of(context);
        final value = asyncState.value;
        final data = value is CardsListLoaded ? value : null;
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
                      tooltip: strings.cardsDelete,
                      onPressed: selectedCount == 0
                          ? null
                          : controller.deleteSelected,
                    ),
                  ]
                : [
                    IconButton(
                      icon: const Icon(Icons.delete_forever),
                      color: Theme.of(context).colorScheme.error,
                      tooltip: strings.cardsDelete,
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
            detailBuilder: (_) => CardsDetailPane(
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
                message: strings.cardsLoadError,
                retryLabel: strings.commonRetry,
                onRetry: controller.retry,
              ),
              data: (viewState) => switch (viewState) {
                CardsListLoading() => const AppSkeletonList(
                  itemCount: 5,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                CardsListError(messageKey: _) => AppErrorRetry(
                  message: strings.cardsLoadError,
                  retryLabel: strings.commonRetry,
                  onRetry: controller.retry,
                ),
                CardsListLoaded() => _CardsBody(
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
    CardsListController controller,
    int count,
  ) async {
    final strings = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.cardsDeleteAllConfirmTitle),
        content: Text(strings.cardsDeleteAllConfirmMessage(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(strings.cardsDelete),
          ),
        ],
      ),
    );
    if (!context.mounted || ok != true) return;
    controller.deleteAll();
  }
}

class _CardsBody extends ConsumerWidget {
  const _CardsBody({
    required this.data,
    required this.onOpen,
    required this.onCreate,
  });

  final CardsListLoaded data;
  final ValueChanged<String> onOpen;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(cardsListControllerProvider.notifier);
    final strings = AppLocalizations.of(context);
    final filtered = data.hasActiveFilters;
    ref.listen(
      cardsListControllerProvider.select(
        (s) => s.value is CardsListLoaded
            ? (s.value as CardsListLoaded).refreshErrorKey
            : null,
      ),
      (_, next) {
        if (next == null) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(strings.cardsRefreshFailed)));
      },
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: CardsSearchBar(
            initialValue: data.filters.query,
            onChanged: controller.setQuery,
          ),
        ),
        CardsActiveChips(
          filters: data.filters,
          onClearBank: () => controller.setBank(null),
          onClearExpiring: controller.toggleExpiringOnly,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: CardsFilterBar(
            filters: data.filters,
            availableTags: data.availableTags,
            availableBanks: data.availableBanks,
            onTagChanged: controller.setTag,
            onFavoritesToggle: controller.toggleFavoritesOnly,
            onSortChanged: controller.setSort,
            onBankChanged: controller.setBank,
            onExpiringToggle: controller.toggleExpiringOnly,
          ),
        ),
        Expanded(
          child: data.items.isEmpty
              ? AppEmptyState(
                  icon: filtered ? Icons.search_off : Icons.credit_card,
                  title: filtered
                      ? strings.cardsSearchEmptyTitle
                      : strings.cardsEmptyTitle,
                  description: filtered
                      ? strings.cardsSearchEmptyDescription
                      : strings.cardsEmptyDescription,
                  ctaLabel: filtered
                      ? strings.cardsResetFilters
                      : strings.cardsAdd,
                  onCtaPressed: filtered ? controller.resetFilters : onCreate,
                )
              : _CardsListView(data: data, onOpen: onOpen),
        ),
      ],
    );
  }
}

class _CardsListView extends ConsumerWidget {
  const _CardsListView({required this.data, required this.onOpen});

  final CardsListLoaded data;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(cardsListControllerProvider.notifier);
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
                itemExtent: medium ? kCardRowExtent * 1.1 : kCardRowExtent,
                itemCount: data.items.length,
                itemBuilder: (context, index) {
                  final item = data.items[index];
                  return RepaintBoundary(
                    child: CardsListItem(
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
