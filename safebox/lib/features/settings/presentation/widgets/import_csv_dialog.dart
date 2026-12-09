import 'package:desktop_drop/desktop_drop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/usecases/import_passwords.dart';
import 'package:safebox/features/settings/application/passwords_import_controller.dart';

/// Диалог импорта: выбор файла → прогресс (не закрывается) → отчёт.
class ImportCsvDialog extends ConsumerWidget {
  const ImportCsvDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(passwordsImportControllerProvider);
    final controller = ref.read(passwordsImportControllerProvider.notifier);
    final busy = async.isLoading;
    final state = async.value;

    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        scrollable: true,
        title: Text(l10n.import_title),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: DropTarget(
            onDragDone: (details) {
              if (!PlatformExtensions.isDesktop) return;
              if (details.files.isEmpty || busy) return;
              controller.dragAndDropImport(details.files.first);
            },
            child: busy
                ? const _ImportProgress()
                : switch (state) {
                    ImportSuccess(:final result) => _ImportReport(
                      result: result,
                    ),
                    ImportFailure(:final messageKey) => _ImportFailureText(
                      messageKey: messageKey,
                    ),
                    _ => const _ImportPickView(),
                  },
          ),
        ),
        actions: switch (state) {
          ImportSuccess() => [
            TextButton(
              onPressed: controller.pickAndImport,
              child: Text(l10n.import_more),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.import_done),
            ),
          ],
          ImportFailure() => [
            TextButton(
              onPressed: busy ? null : () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: busy ? null : controller.pickAndImport,
              child: Text(l10n.import_retry),
            ),
          ],
          _ => [
            TextButton(
              onPressed: busy ? null : () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: busy ? null : controller.pickAndImport,
              child: Text(l10n.import_pick_file),
            ),
          ],
        },
      ),
    );
  }
}

class _ImportProgress extends StatelessWidget {
  const _ImportProgress();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(l10n.import_parsing)),
      ],
    );
  }
}

class _ImportPickView extends StatelessWidget {
  const _ImportPickView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.upload_file_outlined, size: 48, color: scheme.primary),
          const SizedBox(height: 16),
          Text(
            PlatformExtensions.isDesktop
                ? l10n.import_drag_drop
                : l10n.import_pick_hint,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ImportFailureText extends StatelessWidget {
  const _ImportFailureText({required this.messageKey});

  final String messageKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final message = switch (messageKey) {
      'import_empty' => l10n.import_empty,
      _ => l10n.import_failed,
    };
    return Row(
      children: [
        Icon(Icons.error_outline, color: scheme.error),
        const SizedBox(width: 12),
        Expanded(child: Text(message)),
      ],
    );
  }
}

class _ImportReport extends StatelessWidget {
  const _ImportReport({required this.result});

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
