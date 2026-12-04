import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/features/otp/application/otp_list_controller.dart';
import 'package:safebox/features/otp/application/otp_list_state.dart';
import 'package:safebox/features/otp/application/otp_scan_controller.dart';
import 'package:safebox/features/otp/presentation/scan/otp_scan_flow.dart';
import 'package:safebox/features/otp/presentation/scan/otp_scan_messages.dart';
import 'package:safebox/features/otp/presentation/scan/widgets/otp_qr_confirm_dialog.dart';
import 'package:safebox/shared/widgets/app_empty_state.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';

import 'otp_filter_bar.dart';
import 'otp_list_item.dart';
import 'otp_search_bar.dart';

enum _OtpMenu { add, deleteAll }

class OtpListScreen extends ConsumerWidget {
  const OtpListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                    onPressed: () => _scanQr(context, ref),
                  ),
                PopupMenuButton<_OtpMenu>(
                  onSelected: (action) {
                    switch (action) {
                      case _OtpMenu.add:
                        context.push('/vault/otp/edit');
                      case _OtpMenu.deleteAll:
                        _confirmDeleteAll(
                          context,
                          controller,
                          data?.items.length ?? 0,
                        );
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _OtpMenu.add,
                      child: Text(strings.otpAdd),
                    ),
                    PopupMenuItem(
                      value: _OtpMenu.deleteAll,
                      enabled: data?.items.isNotEmpty ?? false,
                      child: Text(strings.otpDelete),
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
          OtpListLoaded() => _OtpBody(data: viewState),
        },
      ),
    );
  }

  Future<void> _scanQr(BuildContext context, WidgetRef ref) async {
    final strings = AppLocalizations.of(context);
    final params = await scanOtpQr(context, ref);
    if (!context.mounted || params == null) return;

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
    if (!context.mounted || confirmed != true) return;

    final errorKey = await ref
        .read(otpScanControllerProvider.notifier)
        .save(params);
    if (!context.mounted) return;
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
  const _OtpBody({required this.data});

  final OtpListLoaded data;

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
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: OtpFilterBar(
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
                  icon: filtered ? Icons.search_off : Icons.security,
                  title: filtered
                      ? strings.otpSearchEmptyTitle
                      : strings.otpEmptyTitle,
                  description: filtered
                      ? strings.otpSearchEmptyDescription
                      : strings.otpEmptyDescription,
                  ctaLabel: filtered ? strings.otpResetFilters : strings.otpAdd,
                  onCtaPressed: filtered
                      ? controller.resetFilters
                      : () => context.push('/vault/otp/edit'),
                )
              : _OtpListView(data: data),
        ),
      ],
    );
  }
}

class _OtpListView extends ConsumerWidget {
  const _OtpListView({required this.data});

  final OtpListLoaded data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(otpListControllerProvider.notifier);
    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: Stack(
        children: [
          ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            itemExtent: kOtpRowExtent,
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
                      : context.push('/vault/otp/edit?id=${item.id}'),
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
