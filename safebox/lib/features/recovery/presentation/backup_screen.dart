import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/recovery/application/backup_controller.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_card.dart';

class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(backupControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.backupTitle)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.backupLoadError)),
        data: (s) => _Body(state: s),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.state});
  final BackupState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(backupControllerProvider.notifier);
    final words = state.mnemonic.value.split(' ');

    return CenteredScrollLayout(
      maxWidth: 640,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!state.isSaved)
            AppCard(
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.backupWarningWriteDown,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          if (!state.isSaved) const SizedBox(height: 16),

          AppCard(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < words.length; i++)
                  Chip(
                    label: Text(
                      '${i + 1}. ${words[i]}',
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: state.isCopied ? null : () => controller.copy(),
            icon: Icon(state.isCopied ? Icons.check : Icons.copy),
            label: Text(state.isCopied ? l10n.copied : l10n.copy),
          ),

          if (!state.isSaved) ...[
            const SizedBox(height: 24),
            CheckboxListTile(
              value: state.isConfirmed,
              onChanged: state.isSubmitting
                  ? null
                  : (v) => controller.setConfirmed(v ?? false),
              title: Text(l10n.backupConfirmSaved),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: state.isConfirmed && !state.isSubmitting
                  ? () => _confirm(context, controller)
                  : null,
              child: state.isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.commonContinue),
            ),
          ] else
            FilledButton(
              onPressed: () => context.pop(),
              child: Text(l10n.commonDone),
            ),
        ],
      ),
    );
  }

  Future<void> _confirm(
    BuildContext context,
    BackupController controller,
  ) async {
    final errorKey = await controller.confirm();
    if (!context.mounted) return;
    if (errorKey == null) {
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).backupSaveFailed)),
      );
    }
  }
}
