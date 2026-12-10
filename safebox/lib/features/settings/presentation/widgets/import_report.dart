import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/export_import/import_result.dart';

/// Сводка импорта: импортировано / пропущено / ошибки.
/// Используется диалогами импорта CSV и зашифрованного архива.
class ImportReport extends StatelessWidget {
  const ImportReport({super.key, required this.result});

  final ImportResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.check_circle_outline, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.import_success(result.imported),
                style: theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(l10n.import_skipped(result.skipped)),
        if (result.errors.isNotEmpty) ...[
          const SizedBox(height: 8),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(l10n.import_errors_count(result.errors.length)),
            children: [
              for (final error in result.errors)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(error, style: theme.textTheme.bodySmall),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
