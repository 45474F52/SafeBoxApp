import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/usecases/import_passwords.dart';

import 'package:safebox/features/import_export/application/import_controller.dart';
import 'package:safebox/features/import_export/application/import_state.dart';

// Подставь свои theme-токены (AppSpacing/AppRadius), когда будут под рукой.
const _screenPadding = EdgeInsets.all(24);
const _zonePadding = EdgeInsets.all(32);
const _zoneRadius = BorderRadius.all(Radius.circular(16));
const _errorPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 4);
const _gap = SizedBox(height: 16);
const _smallGap = SizedBox(height: 8);
const _iconSize = 48.0;

class ImportScreen extends ConsumerWidget {
  const ImportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(importControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.import_title)),
      body: DropTarget(
        onDragDone: (details) {
          if (details.files.isEmpty) return;
          ref
              .read(importControllerProvider.notifier)
              .dragAndDropImport(details.files.first);
        },
        child: Padding(
          padding: _screenPadding,
          child: state.when(
            loading: () => const _ParsingView(),
            error: (err, _) =>
                _FailureView(message: l10n.importResultError(err.toString())),
            data: (s) => switch (s) {
              ImportIdle() => const _DropZone(),
              ImportSuccess(:final result) => _ImportReport(result: result),
              ImportFailure(:final messageKey) => _FailureView(
                message: _failureMessage(l10n, messageKey),
              ),
            },
          ),
        ),
      ),
    );
  }
}

String _failureMessage(AppLocalizations l10n, String key) => switch (key) {
  'import_empty' => l10n.import_empty,
  _ => l10n.import_failed,
};

class _ParsingView extends StatelessWidget {
  const _ParsingView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          _gap,
          Text(l10n.import_parsing),
        ],
      ),
    );
  }
}

class _DropZone extends ConsumerWidget {
  const _DropZone();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Container(
        width: double.infinity,
        padding: _zonePadding,
        decoration: BoxDecoration(
          border: Border.all(color: scheme.outlineVariant),
          borderRadius: _zoneRadius,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.upload_file_outlined,
              size: _iconSize,
              color: scheme.primary,
            ),
            _gap,
            Text(l10n.import_drag_drop, textAlign: TextAlign.center),
            _gap,
            FilledButton.icon(
              onPressed: () =>
                  ref.read(importControllerProvider.notifier).pickAndImport(),
              icon: const Icon(Icons.file_open_outlined),
              label: Text(l10n.import_pick_file),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImportReport extends ConsumerWidget {
  const _ImportReport({required this.result});

  final ImportResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      children: [
        Center(
          child: Icon(
            Icons.check_circle_outline,
            size: _iconSize,
            color: theme.colorScheme.primary,
          ),
        ),
        _gap,
        Text(
          l10n.import_success(result.imported),
          style: theme.textTheme.titleMedium,
        ),
        _smallGap,
        Text(l10n.import_skipped(result.skipped)),
        if (result.errors.isNotEmpty) ...[
          _gap,
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(l10n.import_errors_count(result.errors.length)),
            children: [
              for (final error in result.errors)
                Padding(
                  padding: _errorPadding,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(error, style: theme.textTheme.bodySmall),
                  ),
                ),
            ],
          ),
        ],
        _gap,
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: () =>
                ref.read(importControllerProvider.notifier).pickAndImport(),
            icon: const Icon(Icons.file_open_outlined),
            label: Text(l10n.import_pick_file),
          ),
        ),
      ],
    );
  }
}

class _FailureView extends ConsumerWidget {
  const _FailureView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: _iconSize,
            color: Theme.of(context).colorScheme.error,
          ),
          _gap,
          Text(message, textAlign: TextAlign.center),
          _gap,
          FilledButton(
            onPressed: () =>
                ref.read(importControllerProvider.notifier).pickAndImport(),
            child: Text(l10n.import_retry),
          ),
        ],
      ),
    );
  }
}
