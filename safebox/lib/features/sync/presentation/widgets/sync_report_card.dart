import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/sync_report.dart';

class SyncReportCard extends StatelessWidget {
  const SyncReportCard({super.key, required this.report, this.onDismiss});

  final SyncReport report;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                    l10n.syncReportTitle,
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
            Text('${l10n.syncReportApplied}: ${report.applied}'),
            Text('${l10n.syncReportSkipped}: ${report.skipped}'),
            Text('${l10n.syncReportPurged}: ${report.purged}'),
            Text('${l10n.syncReportConflicts}: ${report.conflicts.length}'),
            for (final conflict in report.conflicts)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '• ${conflict.title} → '
                  '${conflict.winnerNodeId.substring(0, 8)}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
