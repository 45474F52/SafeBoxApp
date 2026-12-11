import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/features/otp/application/otp_list_controller.dart';
import 'package:safebox/features/otp/application/otp_list_state.dart';
import 'package:safebox/features/otp/application/otp_scan_controller.dart';
import 'package:safebox/features/otp/presentation/edit/otp_edit_controller.dart';
import 'package:safebox/features/otp/presentation/list/otp_active_chips.dart';
import 'package:safebox/features/otp/presentation/list/otp_detail_pane.dart';
import 'package:safebox/features/otp/presentation/scan/otp_scan_flow.dart';
import 'package:safebox/features/otp/presentation/scan/otp_scan_messages.dart';
import 'package:safebox/features/otp/presentation/scan/widgets/otp_qr_confirm_dialog.dart';
import 'package:safebox/shared/hotkeys/new_entry_request.dart';
import 'package:safebox/shared/layout/breakpoints.dart';
import 'package:safebox/shared/layout/master_detail_scaffold.dart';
import 'package:safebox/shared/widgets/app_empty_state.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';
import 'package:safebox/shared/widgets/unsaved_changes_dialog.dart';
import 'package:safebox/shared/widgets/vault_fab.dart';
import 'otp_filter_bar.dart';
import 'otp_list_item.dart';
import 'otp_search_bar.dart';

class OtpListScreen extends ConsumerStatefulWidget {
  const OtpListScreen({super.key});

  @override
  ConsumerState<OtpListScreen> createState() => _OtpListScreenState();
}

class _OtpListScreenState extends ConsumerState<OtpListScreen> {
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
        if (!path.startsWith('/vault/otp')) return;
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
    final state = ref.read(otpEditControllerProvider(param));
    if (!state.isDirty || state.isSaved || state.isDeleted) {
      apply();
      return;
    }
    final s = AppLocalizations.of(context);
    final choice = await showUnsavedChangesDialog(
      context,
      title: s.otpUnsavedTitle,
      message: s.otpUnsavedMessage,
      saveLabel: s.otpUnsavedSave,
      discardLabel: s.otpUnsavedDiscard,
      cancelLabel: s.otpUnsavedCancel,
    );
    if (!mounted) return;
    switch (choice) {
      case UnsavedChoice.save:
        await ref.read(otpEditControllerProvider(param).notifier).save();
        if (!mounted) return;
        if (ref.read(otpEditControllerProvider(param)).errors.isEmpty) {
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
      context.push('/vault/otp/edit?id=$id');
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
      context.push('/vault/otp/edit');
      return;
    }
    _guardSwitch(
      () => setState(() {
        _selectedId = null;
        _creating = true;
      }),
    );
  }

  Future<void> _scanQr() async {
    final strings = AppLocalizations.of(context);
    final params = await scanOtpQr(context, ref);
    if (!mounted || params == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => OtpQrConfirmDialog(
        issuer: params.issuer,
        account: params.account,
        algorithmLabel: otpAlgorithmLabel(strings, params.algorithm),
        digits: params.digits,
        periodSeconds: params.periodSeconds,
      ),
    );
    if (!mounted || confirmed != true) return;
    final errorKey = await ref
        .read(otpScanControllerProvider.notifier)
        .save(params);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          errorKey == null
              ? strings.otpQrAdded
              : otpScanErrorMessage(strings, errorKey),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = Breakpoints.isWide(constraints.maxWidth);
        final asyncState = ref.watch(otpListControllerProvider);
        final controller = ref.read(otpListControllerProvider.notifier);
        final strings = AppLocalizations.of(context);
        final value = asyncState.value;
        final data = value is OtpListLoaded ? value : null;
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
                      tooltip: strings.otpDelete,
                      onPressed: selectedCount == 0
                          ? null
                          : controller.deleteSelected,
                    ),
                  ]
                : [
                    if (PlatformExtensions.isMobile)
                      IconButton(
                        icon: const Icon(Icons.qr_code_scanner),
                        tooltip: strings.otpScanQr,
                        onPressed: _scanQr,
                      ),
                    IconButton(
                      icon: const Icon(Icons.delete_forever),
                      color: Theme.of(context).colorScheme.error,
                      tooltip: strings.otpDelete,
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
            detailBuilder: (_) => OtpDetailPane(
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
                message: strings.otpLoadError,
                retryLabel: strings.commonRetry,
                onRetry: controller.retry,
              ),
              data: (viewState) => switch (viewState) {
                OtpListLoading() => const AppSkeletonList(
                  itemCount: 5,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                OtpListError(messageKey: _) => AppErrorRetry(
                  message: strings.otpLoadError,
                  retryLabel: strings.commonRetry,
                  onRetry: controller.retry,
                ),
                OtpListLoaded() => _OtpBody(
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
    OtpListController controller,
    int count,
  ) async {
    final strings = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.otpDeleteAllConfirmTitle),
        content: Text(strings.otpDeleteAllConfirmMessage(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(strings.otpDelete),
          ),
        ],
      ),
    );
    if (!context.mounted || ok != true) return;
    controller.deleteAll();
  }
}

class _OtpBody extends ConsumerWidget {
  const _OtpBody({
    required this.data,
    required this.onOpen,
    required this.onCreate,
  });

  final OtpListLoaded data;
  final ValueChanged<String> onOpen;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(otpListControllerProvider.notifier);
    final strings = AppLocalizations.of(context);
    final filtered = data.hasActiveFilters;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: OtpSearchBar(
            initialValue: data.filters.query,
            onChanged: controller.setQuery,
          ),
        ),
        OtpActiveChips(
          filters: data.filters,
          onClearIssuer: () => controller.setIssuer(null),
          onClearAlgorithm: () => controller.setAlgorithm(null),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: OtpFilterBar(
            filters: data.filters,
            availableTags: data.availableTags,
            availableIssuers: data.availableIssuers,
            onTagChanged: controller.setTag,
            onFavoritesToggle: controller.toggleFavoritesOnly,
            onSortChanged: controller.setSort,
            onIssuerChanged: controller.setIssuer,
            onAlgorithmChanged: controller.setAlgorithm,
          ),
        ),
        Expanded(
          child: data.items.isEmpty
              ? AppEmptyState(
                  icon: filtered ? Icons.search_off : Icons.security,
                  title: filtered
                      ? strings.otpSearchEmptyTitle
                      : strings.otpEmptyTitle,
                  description: filtered
                      ? strings.otpSearchEmptyDescription
                      : strings.otpEmptyDescription,
                  ctaLabel: filtered ? strings.otpResetFilters : strings.otpAdd,
                  onCtaPressed: filtered ? controller.resetFilters : onCreate,
                )
              : _OtpListView(data: data, onOpen: onOpen),
        ),
      ],
    );
  }
}

class _OtpListView extends ConsumerWidget {
  const _OtpListView({required this.data, required this.onOpen});

  final OtpListLoaded data;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(otpListControllerProvider.notifier);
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
                itemExtent: medium ? kOtpRowExtent * 1.1 : kOtpRowExtent,
                itemCount: data.items.length,
                itemBuilder: (context, index) {
                  final item = data.items[index];
                  return RepaintBoundary(
                    child: OtpListItem(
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
