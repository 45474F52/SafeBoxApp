import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/notes/application/notes_list_controller.dart';
import 'package:safebox/features/notes/application/notes_list_state.dart';
import 'package:safebox/features/notes/presentation/edit/notes_edit_controller.dart';
import 'package:safebox/features/notes/presentation/list/notes_active_chips.dart';
import 'package:safebox/features/notes/presentation/list/notes_detail_pane.dart';
import 'package:safebox/shared/hotkeys/new_entry_request.dart';
import 'package:safebox/shared/layout/breakpoints.dart';
import 'package:safebox/shared/layout/master_detail_scaffold.dart';
import 'package:safebox/shared/widgets/app_empty_state.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';
import 'package:safebox/shared/widgets/unsaved_changes_dialog.dart';
import 'package:safebox/shared/widgets/vault_fab.dart';
import 'notes_filter_bar.dart';
import 'notes_list_item.dart';
import 'notes_search_bar.dart';

class NotesListScreen extends ConsumerStatefulWidget {
  const NotesListScreen({super.key});

  @override
  ConsumerState<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends ConsumerState<NotesListScreen> {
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
        if (!path.startsWith('/vault/notes')) return;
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
    final state = ref.read(notesEditControllerProvider(param));
    if (!state.isDirty || state.isSaved || state.isDeleted) {
      apply();
      return;
    }
    final choice = await showUnsavedChangesDialog(
      context,
      title: context.l10n.notesUnsavedTitle,
      message: context.l10n.notesUnsavedMessage,
      saveLabel: context.l10n.notesUnsavedSave,
      discardLabel: context.l10n.notesUnsavedDiscard,
      cancelLabel: context.l10n.notesUnsavedCancel,
    );
    if (!mounted) return;
    switch (choice) {
      case UnsavedChoice.save:
        await ref.read(notesEditControllerProvider(param).notifier).save();
        if (!mounted) return;
        if (ref.read(notesEditControllerProvider(param)).errors.isEmpty) {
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
      context.push('/vault/notes/edit?id=$id');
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
      context.push('/vault/notes/edit');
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
        final asyncState = ref.watch(notesListControllerProvider);
        final controller = ref.read(notesListControllerProvider.notifier);
        final value = asyncState.value;
        final data = value is NotesListLoaded ? value : null;
        final selection = data?.isSelectionMode ?? false;
        final selectedCount = data?.selectedIds.length ?? 0;
        return Scaffold(
          appBar: AppBar(
            leading: selection
                ? IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: context.l10n.close,
                    onPressed: controller.toggleSelectionMode,
                  )
                : null,
            title: selection
                ? Text(context.l10n.selectedCount(selectedCount))
                : null,
            actions: selection
                ? [
                    IconButton(
                      icon: const Icon(Icons.select_all),
                      tooltip: context.l10n.checkAll,
                      onPressed: (data?.isAllSelected ?? false)
                          ? null
                          : controller.selectAll,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: Theme.of(context).colorScheme.error,
                      tooltip: context.l10n.notesDelete,
                      onPressed: selectedCount == 0
                          ? null
                          : controller.deleteSelected,
                    ),
                  ]
                : [
                    IconButton(
                      icon: const Icon(Icons.delete_forever),
                      color: Theme.of(context).colorScheme.error,
                      tooltip: context.l10n.notesDelete,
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
                  label: context.l10n.vaultAddEntry,
                  onPressed: () => _create(wide),
                ),
          body: MasterDetailScaffold(
            hasDetail: wide && _paneOpen,
            detailBuilder: (_) => NotesDetailPane(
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
                message: context.l10n.notesLoadError,
                retryLabel: context.l10n.commonRetry,
                onRetry: controller.retry,
              ),
              data: (viewState) => switch (viewState) {
                NotesListLoading() => const AppSkeletonList(
                  itemCount: 5,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                NotesListError(messageKey: _) => AppErrorRetry(
                  message: context.l10n.notesLoadError,
                  retryLabel: context.l10n.commonRetry,
                  onRetry: controller.retry,
                ),
                NotesListLoaded() => _NotesBody(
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
    NotesListController controller,
    int count,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.notesDeleteAllConfirmTitle),
        content: Text(context.l10n.notesDeleteAllConfirmMessage(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.notesDelete),
          ),
        ],
      ),
    );
    if (!context.mounted || ok != true) return;
    controller.deleteAll();
  }
}

class _NotesBody extends ConsumerWidget {
  const _NotesBody({
    required this.data,
    required this.onOpen,
    required this.onCreate,
  });

  final NotesListLoaded data;
  final ValueChanged<String> onOpen;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(notesListControllerProvider.notifier);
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
          SnackBar(content: Text(context.l10n.notesRefreshFailed)),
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
        NotesActiveChips(
          filters: data.filters,
          onClearNonEmpty: controller.toggleNonEmptyOnly,
          onClearLength: () =>
              controller.setLengthFilter(NotesLengthFilter.all),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: NotesFilterBar(
            filters: data.filters,
            availableTags: data.availableTags,
            onTagChanged: controller.setTag,
            onFavoritesToggle: controller.toggleFavoritesOnly,
            onSortChanged: controller.setSort,
            onNonEmptyToggle: controller.toggleNonEmptyOnly,
            onLengthChanged: controller.setLengthFilter,
          ),
        ),
        Expanded(
          child: data.items.isEmpty
              ? AppEmptyState(
                  icon: filtered ? Icons.search_off : Icons.description,
                  title: filtered
                      ? context.l10n.notesSearchEmptyTitle
                      : context.l10n.notesEmptyTitle,
                  description: filtered
                      ? context.l10n.notesSearchEmptyDescription
                      : context.l10n.notesEmptyDescription,
                  ctaLabel: filtered
                      ? context.l10n.notesResetFilters
                      : context.l10n.notesAdd,
                  onCtaPressed: filtered ? controller.resetFilters : onCreate,
                )
              : _NotesListView(data: data, onOpen: onOpen),
        ),
      ],
    );
  }
}

class _NotesListView extends ConsumerWidget {
  const _NotesListView({required this.data, required this.onOpen});

  final NotesListLoaded data;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(notesListControllerProvider.notifier);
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
                itemExtent: medium ? kNoteRowExtent * 1.1 : kNoteRowExtent,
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
