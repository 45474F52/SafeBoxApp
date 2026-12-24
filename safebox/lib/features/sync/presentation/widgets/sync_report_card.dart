import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/sync_report.dart';
import 'package:safebox/shared/theme/app_typography.dart';

class SyncReportCard extends StatelessWidget {
  const SyncReportCard({super.key, required this.report, this.onDismiss});
  final SyncReport report;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.syncReportTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (onDismiss != null)
                  IconButton(
                    icon: const Icon(Icons.close),
                    visualDensity: VisualDensity.compact,
                    onPressed: onDismiss,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (report.pushed > 0)
              Text(context.l10n.syncReportPushed(report.pushed)),
            if (report.imported > 0)
              Text(context.l10n.syncReportImported(report.imported)),
            if (report.updated > 0)
              Text(context.l10n.syncReportUpdated(report.updated)),
            if (report.deleted > 0)
              Text(context.l10n.syncReportDeleted(report.deleted)),
            if (report.skippedSelf > 0)
              Text(context.l10n.syncReportSkippedSelf(report.skippedSelf)),
            if (report.skippedDuplicate > 0)
              Text(
                context.l10n.syncReportSkippedDuplicate(
                  report.skippedDuplicate,
                ),
              ),
            if (report.conflicts.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '${context.l10n.syncReportConflicts}: ${report.conflicts.length}',
              ),
              for (final conflict in report.conflicts)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '• ${conflict.title} → '
                    '${conflict.winnerNodeId.substring(0, 8)}',
                    style: AppTypography.mono(context),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
