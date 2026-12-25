import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/vault/integrity_report.dart';
import 'package:safebox/features/settings/application/integrity_check_controller.dart';
import 'package:safebox/shared/layout/breakpoints.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';

abstract final class _Tokens {
  static const listPadding = EdgeInsets.fromLTRB(8, 8, 8, 24);
  static const barPadding = EdgeInsets.symmetric(vertical: 16, horizontal: 32);
}

class IntegrityCheckScreen extends ConsumerWidget {
  const IntegrityCheckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(integrityCheckControllerProvider);
    final busy = async.isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.integrityCheckTitle)),
      body: async.when(
        loading: () => const AppSkeletonList(
          itemCount: 6,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        error: (_, _) => AppErrorRetry(
          message: context.l10n.integrityLoadError,
          retryLabel: context.l10n.commonRetry,
          onRetry: () =>
              ref.read(integrityCheckControllerProvider.notifier).rerun(),
        ),
        data: (report) => _ReportView(report: report),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: _Tokens.barPadding,
          child: FilledButton.icon(
            onPressed: busy
                ? null
                : () => ref
                      .read(integrityCheckControllerProvider.notifier)
                      .rerun(),
            icon: busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            label: Text(context.l10n.integrityRerun),
          ),
        ),
      ),
    );
  }
}

class _ReportView extends StatelessWidget {
  const _ReportView({required this.report});

  final IntegrityReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return CenteredFormLayout(
      maxWidth: Breakpoints.wide,
      child: ListView(
        padding: _Tokens.listPadding,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                Icon(
                  report.hasFailures
                      ? Icons.error_outline
                      : Icons.verified_outlined,
                  color: report.hasFailures ? scheme.error : scheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.integritySummary(report.ok, report.total),
                        style: theme.textTheme.titleMedium,
                      ),
                      if (report.hasFailures)
                        Text(
                          context.l10n.integrityFailedCount(
                            report.failed.length,
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.error,
                          ),
                        ),
                      if (report.warnings > 0)
                        Text(
                          context.l10n.integrityWarningCount(report.warnings),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (final item in report.items) _IntegrityTile(item: item),
        ],
      ),
    );
  }
}

class _IntegrityTile extends StatelessWidget {
  const _IntegrityTile({required this.item});

  final IntegrityItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final (IconData icon, Color color, String label) = switch (item.status) {
      IntegrityStatus.ok => (
        Icons.check_circle_outline,
        scheme.primary,
        context.l10n.integrityStatusOk,
      ),
      IntegrityStatus.warning => (
        Icons.warning_amber_rounded,
        scheme.tertiary,
        context.l10n.integrityStatusWarning,
      ),
      IntegrityStatus.failed => (
        Icons.error_outline,
        scheme.error,
        context.l10n.integrityStatusFailed,
      ),
      IntegrityStatus.skipped => (
        Icons.remove_circle_outline,
        scheme.onSurfaceVariant,
        context.l10n.integrityStatusSkipped,
      ),
    };

    return ListTile(
      dense: true,
      leading: Icon(icon, color: color),
      title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(_message(context.l10n, item.messageKey)),
      trailing: Text(label, style: Theme.of(context).textTheme.labelSmall),
    );
  }

  String _message(AppLocalizations s, String key) => switch (key) {
    'integrityReasonLocked' => s.integrityReasonLocked,
    'integrityReasonMissing' => s.integrityReasonMissing,
    'integrityReasonUnused' => s.integrityReasonUnused,
    'integrityReasonEmpty' => s.integrityReasonEmpty,
    'integrityReasonReadFailed' => s.integrityReasonReadFailed,
    'integrityReasonDecryptFailed' => s.integrityReasonDecryptFailed,
    'integrityReasonJsonInvalid' => s.integrityReasonJsonInvalid,
    'integrityReasonBackupUsed' => s.integrityReasonBackupUsed,
    'integrityReasonMetaInvalid' => s.integrityReasonMetaInvalid,
    'integrityReasonMacInvalid' => s.integrityReasonMacInvalid,
    'integrityReasonKeystoreUnavailable' =>
      s.integrityReasonKeystoreUnavailable,
    'integrityReasonNotInitialized' => s.integrityReasonNotInitialized,
    'integrityReasonTampered' => s.integrityReasonTampered,
    'integrityReasonOrphanTemp' => s.integrityReasonOrphanTemp,
    'integrityReasonBackupPresent' => s.integrityReasonBackupPresent,
    _ => s.integrityStatusOk,
  };
}
