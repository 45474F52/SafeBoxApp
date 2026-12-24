import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/features/settings/application/audit_log_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';

enum AuditLogFilter { all, logins, errors, changes }

class AuditLogScreen extends ConsumerStatefulWidget {
  const AuditLogScreen({super.key});

  @override
  ConsumerState<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends ConsumerState<AuditLogScreen> {
  AuditLogFilter _filter = AuditLogFilter.all;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(auditLogControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.auditLogTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: DropdownButtonFormField<AuditLogFilter>(
                initialValue: _filter,
                decoration: InputDecoration(
                  labelText: context.l10n.auditLogFilterLabel,
                ),
                items: AuditLogFilter.values
                    .map(
                      (filter) => DropdownMenuItem<AuditLogFilter>(
                        value: filter,
                        child: Text(_filterLabel(filter)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _filter = value ?? AuditLogFilter.all;
                  });
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _clear(context, ref),
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: Text(context.l10n.auditLogClear),
                ),
              ),
            ),
            Expanded(
              child: async.when(
                loading: () => const AppSkeletonList(
                  itemCount: 8,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                error: (_, _) => AppErrorRetry(
                  message: context.l10n.auditLogLoadError,
                  retryLabel: context.l10n.commonRetry,
                  onRetry: () => ref.invalidate(auditLogControllerProvider),
                ),
                data: (data) {
                  final events = _applyFilter(data.events, _filter);

                  return Column(
                    children: [
                      Expanded(
                        child: events.isEmpty
                            ? Center(child: Text(context.l10n.auditLogEmpty))
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                itemCount: events.length,
                                itemBuilder: (context, index) {
                                  final event = events[index];
                                  final visual = _visual(
                                    event.type,
                                    Theme.of(context).colorScheme,
                                  );

                                  return ListTile(
                                    leading: Icon(
                                      visual.icon,
                                      color: visual.color,
                                    ),
                                    title: Text(visual.label),
                                    subtitle: Text(_subtitle(event)),
                                  );
                                },
                              ),
                      ),
                      if (data.errorKey != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: Text(
                            context.l10n.auditLogLoadMoreFailed,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      if (data.canLoadMore || data.errorKey != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: data.isLoadingMore
                                  ? null
                                  : () => ref
                                        .read(
                                          auditLogControllerProvider.notifier,
                                        )
                                        .loadMore(),
                              child: data.isLoadingMore
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(context.l10n.auditLogLoadMore),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.auditLogClearConfirmTitle),
        content: Text(context.l10n.auditLogClearConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.auditLogClearConfirm),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final errorKey = await ref
        .read(auditLogControllerProvider.notifier)
        .clear();

    if (!context.mounted) return;

    showSettingsMessage(
      context,
      errorKey == null
          ? context.l10n.auditLogCleared
          : context.l10n.auditLogClearFailed,
    );
  }

  List<AuditEvent> _applyFilter(
    List<AuditEvent> events,
    AuditLogFilter filter,
  ) {
    if (filter == AuditLogFilter.all) return events;

    return events.where((event) {
      return switch (filter) {
        AuditLogFilter.all => true,
        AuditLogFilter.logins => _isLoginEvent(event.type),
        AuditLogFilter.errors => _isErrorEvent(event.type),
        AuditLogFilter.changes => _isChangeEvent(event.type),
      };
    }).toList();
  }

  bool _isLoginEvent(AuditEventType type) {
    return type == AuditEventType.unlockSuccess ||
        type == AuditEventType.unlockFailure ||
        type == AuditEventType.lockoutTriggered ||
        type == AuditEventType.biometricsEnabled ||
        type == AuditEventType.biometricsDisabled ||
        type == AuditEventType.usbKeyCreated ||
        type == AuditEventType.usbKeyDeleted ||
        type == AuditEventType.usbUnlockSuccess ||
        type == AuditEventType.usbUnlockFailure ||
        type == AuditEventType.emergencyAccessActivated;
  }

  bool _isErrorEvent(AuditEventType type) {
    return type == AuditEventType.unlockFailure ||
        type == AuditEventType.lockoutTriggered ||
        type == AuditEventType.usbUnlockFailure ||
        type == AuditEventType.syncFailed;
  }

  bool _isChangeEvent(AuditEventType type) {
    return type == AuditEventType.masterPasswordCreated ||
        type == AuditEventType.masterPasswordChanged ||
        type == AuditEventType.biometricsEnabled ||
        type == AuditEventType.biometricsDisabled ||
        type == AuditEventType.usbKeyCreated ||
        type == AuditEventType.usbKeyDeleted ||
        type == AuditEventType.vaultCleared ||
        type == AuditEventType.backupCreated ||
        type == AuditEventType.backupRestored ||
        type == AuditEventType.emergencyAccessActivated ||
        type == AuditEventType.syncCompleted;
  }

  String _filterLabel(AuditLogFilter filter) {
    return switch (filter) {
      AuditLogFilter.all => context.l10n.auditLogFilterAll,
      AuditLogFilter.logins => context.l10n.auditLogFilterLogins,
      AuditLogFilter.errors => context.l10n.auditLogFilterErrors,
      AuditLogFilter.changes => context.l10n.auditLogFilterChanges,
    };
  }

  String _subtitle(AuditEvent event) {
    final time = _formatTimestamp(event.timestamp);
    final details = event.details;

    if (details == null || details.isEmpty) return time;

    return '$time • $details';
  }

  String _formatTimestamp(DateTime utc) {
    final local = utc.toLocal();

    String two(int value) => value.toString().padLeft(2, '0');

    return '${two(local.day)}.${two(local.month)}.${local.year} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  _AuditVisual _visual(AuditEventType type, ColorScheme scheme) {
    return switch (type) {
      AuditEventType.unlockSuccess => _AuditVisual(
        Icons.lock_open,
        scheme.primary,
        context.l10n.auditEventUnlockSuccess,
      ),
      AuditEventType.unlockFailure => _AuditVisual(
        Icons.lock_outline,
        scheme.error,
        context.l10n.auditEventUnlockFailure,
      ),
      AuditEventType.lockoutTriggered => _AuditVisual(
        Icons.block,
        scheme.error,
        context.l10n.auditEventLockoutTriggered,
      ),
      AuditEventType.masterPasswordCreated => _AuditVisual(
        Icons.key,
        scheme.secondary,
        context.l10n.auditEventMasterPasswordCreated,
      ),
      AuditEventType.masterPasswordChanged => _AuditVisual(
        Icons.password,
        scheme.secondary,
        context.l10n.auditEventMasterPasswordChanged,
      ),
      AuditEventType.biometricsEnabled => _AuditVisual(
        Icons.fingerprint,
        scheme.primary,
        context.l10n.auditEventBiometricsEnabled,
      ),
      AuditEventType.biometricsDisabled => _AuditVisual(
        Icons.lock,
        scheme.secondary,
        context.l10n.auditEventBiometricsDisabled,
      ),
      AuditEventType.usbKeyCreated => _AuditVisual(
        Icons.usb,
        scheme.primary,
        context.l10n.auditEventUsbKeyCreated,
      ),
      AuditEventType.usbKeyDeleted => _AuditVisual(
        Icons.usb_off,
        scheme.secondary,
        context.l10n.auditEventUsbKeyDeleted,
      ),
      AuditEventType.usbUnlockSuccess => _AuditVisual(
        Icons.lock_open,
        scheme.primary,
        context.l10n.auditEventUsbUnlockSuccess,
      ),
      AuditEventType.usbUnlockFailure => _AuditVisual(
        Icons.lock_outline,
        scheme.error,
        context.l10n.auditEventUsbUnlockFailure,
      ),
      AuditEventType.vaultCleared => _AuditVisual(
        Icons.delete_forever_outlined,
        scheme.error,
        context.l10n.auditEventVaultCleared,
      ),
      AuditEventType.backupCreated => _AuditVisual(
        Icons.save_alt_outlined,
        scheme.secondary,
        context.l10n.auditEventBackupCreated,
      ),
      AuditEventType.backupRestored => _AuditVisual(
        Icons.restore_outlined,
        scheme.secondary,
        context.l10n.auditEventBackupRestored,
      ),
      AuditEventType.emergencyAccessActivated => _AuditVisual(
        Icons.emergency_outlined,
        scheme.error,
        context.l10n.auditEventEmergencyAccessActivated,
      ),
      AuditEventType.syncCompleted => _AuditVisual(
        Icons.sync,
        scheme.primary,
        context.l10n.auditEventSyncCompleted,
      ),
      AuditEventType.syncFailed => _AuditVisual(
        Icons.sync_problem_outlined,
        scheme.error,
        context.l10n.auditEventSyncFailed,
      ),
      AuditEventType.cloudBackupCreated => _AuditVisual(
        Icons.cloud_upload_outlined,
        scheme.secondary,
        context.l10n.auditEventCloudBackupCreated,
      ),
      AuditEventType.cloudBackupRestored => _AuditVisual(
        Icons.cloud_done_outlined,
        scheme.secondary,
        context.l10n.auditEventCloudBackupRestored,
      ),
      AuditEventType.crossDeviceAutofillRequest => _AuditVisual(
        Icons.devices_other_outlined,
        scheme.secondary,
        context.l10n.auditEventCrossDeviceAutofillRequest,
      ),
      AuditEventType.crossDeviceAutofillResult => _AuditVisual(
        Icons.manage_search_outlined,
        scheme.secondary,
        context.l10n.auditEventCrossDeviceAutofillResult,
      ),
      AuditEventType.crossDeviceAutofillServed => _AuditVisual(
        Icons.share_outlined,
        scheme.tertiary,
        context.l10n.auditEventCrossDeviceAutofillServed,
      ),
    };
  }
}

class _AuditVisual {
  const _AuditVisual(this.icon, this.color, this.label);

  final IconData icon;
  final Color color;
  final String label;
}
