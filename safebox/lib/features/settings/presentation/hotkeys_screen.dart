import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/hotkey_config.dart';
import 'package:safebox/domain/entities/hotkey_action.dart';
import 'package:safebox/domain/entities/hotkeys_defaults.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/hotkey_labels.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/hotkey_record_dialog.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';

class HotkeysScreen extends ConsumerWidget {
  const HotkeysScreen({super.key});

  static const _compactWidth = 600.0;

  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    HotkeyAction action,
  ) async {
    final controller = ref.read(settingsControllerProvider.notifier);
    final hotkeys =
        ref.read(settingsControllerProvider).value?.hotkeys ??
        HotkeysDefaults.configs;

    // Пока пишем сочетание — хоткеи не должны срабатывать.
    await controller.suspendHotkeys();
    if (!context.mounted) {
      await controller.resumeHotkeys();
      return;
    }
    final recorded = await showDialog<HotKeyConfig>(
      context: context,
      barrierDismissible: false,
      builder: (_) => HotkeyRecordDialog(initial: hotkeys[action]),
    );
    if (!context.mounted) {
      await controller.resumeHotkeys();
      return;
    }

    String? errorKey;
    if (recorded != null) {
      final conflict = hotkeys.conflictFor(recorded, except: action);
      var apply = conflict == null;
      if (conflict != null) {
        final swap = await _confirmSwap(context, conflict);
        if (!context.mounted) {
          await controller.resumeHotkeys();
          return;
        }
        apply = swap == true;
      }
      if (apply) {
        errorKey = conflict == null
            ? await controller.setHotkey(action, recorded)
            : await controller.swapHotkey(action, recorded);
      }
    }

    final failed = await controller.resumeHotkeys();
    if (!context.mounted) return;
    if (errorKey != null) {
      _showError(context, errorKey);
    } else if (failed.isNotEmpty) {
      final names = failed
          .map((a) => hotkeyActionLabel(context.l10n, a))
          .join(', ');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.hotkeyRegisterFailed(names))),
      );
    }
  }

  Future<bool?> _confirmSwap(BuildContext context, HotkeyAction other) =>
      showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(dialogContext.l10n.hotkeyConflictTitle),
          content: Text(
            dialogContext.l10n.hotkeyConflictMessage(
              hotkeyActionLabel(dialogContext.l10n, other),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                MaterialLocalizations.of(dialogContext).cancelButtonLabel,
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(dialogContext.l10n.hotkeySwap),
            ),
          ],
        ),
      );

  void _showError(BuildContext context, String key) {
    final s = context.l10n;
    final message = switch (key) {
      'hotkeyConflict' => s.hotkeyConflictTitle,
      'hotkeyModifierRequired' => s.hotkeyModifierRequired,
      'hotkeyOsRejected' => s.hotkeyOsRejected,
      _ => s.hotkeySaveFailed,
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.hotkeyResetConfirmTitle),
        content: Text(dialogContext.l10n.hotkeyResetConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              MaterialLocalizations.of(dialogContext).cancelButtonLabel,
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.hotkeyReset),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;
    await saveSetting(
      context,
      () => ref.read(settingsControllerProvider.notifier).resetHotkeys(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(settingsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.hotkeysTitle)),
      body: async.when(
        loading: () => const AppSkeletonList(
          itemCount: 6,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        error: (_, _) => AppErrorRetry(
          message: context.l10n.settingsLoadError,
          retryLabel: context.l10n.commonRetry,
          onRetry: () => ref.invalidate(settingsControllerProvider),
        ),
        data: (settings) => CenteredFormLayout(
          maxWidth: 800,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < _compactWidth;
              return ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  for (final action in HotkeyAction.values)
                    _HotkeyTile(
                      action: action,
                      config: settings.hotkeys[action],
                      compact: compact,
                      onChange: () => _change(context, ref, action),
                    ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: OutlinedButton.icon(
                      onPressed: () => _reset(context, ref),
                      icon: const Icon(Icons.restart_alt),
                      label: Text(context.l10n.hotkeyReset),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HotkeyTile extends StatelessWidget {
  const _HotkeyTile({
    required this.action,
    required this.config,
    required this.compact,
    required this.onChange,
  });

  final HotkeyAction action;
  final HotKeyConfig? config;
  final bool compact;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final combo = config == null
        ? s.hotkeyNotAssigned
        : hotkeyComboLabel(config!);
    final title = Text(hotkeyActionLabel(s, action));

    if (compact) {
      return ListTile(
        title: title,
        subtitle: Text(combo),
        trailing: IconButton(
          icon: const Icon(Icons.edit_outlined),
          tooltip: s.hotkeyChange,
          onPressed: onChange,
        ),
        onTap: onChange,
      );
    }
    return ListTile(
      title: title,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(combo, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(width: 12),
          TextButton(onPressed: onChange, child: Text(s.hotkeyChange)),
        ],
      ),
    );
  }
}
