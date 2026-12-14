import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/features/autofill/application/autofill_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';

class AutofillSection extends ConsumerWidget {
  const AutofillSection({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!PlatformExtensions.isDesktop) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(autofillControllerProvider);

    final String statusText;
    switch (status) {
      case AutofillStatus.running:
        statusText = l10n.autofillStatusRunning;
      case AutofillStatus.error:
        statusText = l10n.autofillStatusError;
      case AutofillStatus.stopped:
        statusText = l10n.autofillStatusLocked;
      case AutofillStatus.disabled:
        statusText = l10n.autofillStatusDisabled;
    }

    return SettingsSection(
      title: l10n.autofillSection,
      children: [
        ListTile(
          leading: const Icon(Icons.password_outlined),
          title: Text(l10n.autofillEnable),
          subtitle: Text(l10n.autofillEnableHint),
          trailing: Switch(
            value: settings.autofillEnabled,
            onChanged: (v) => ref
                .read(settingsControllerProvider.notifier)
                .setAutofillEnabled(v),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.rocket_launch_outlined),
          title: Text(l10n.autostartEnable),
          subtitle: Text(l10n.autostartEnableHint),
          trailing: Switch(
            value: settings.autostartEnabled,
            onChanged: (v) => ref
                .read(settingsControllerProvider.notifier)
                .setAutostartEnabled(v),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: Text(l10n.autofillStatusTitle),
          subtitle: Text(statusText),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            l10n.autofillInstructions,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        ListTile(
          leading: const Icon(Icons.folder_open_outlined),
          title: Text(l10n.autofillOpenFolder),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openFolder(context),
        ),
        ListTile(
          leading: const Icon(Icons.terminal_outlined),
          title: Text(l10n.autofillCopyCommand),
          trailing: const Icon(Icons.copy_outlined),
          onTap: () => _copyCommand(context),
        ),
      ],
    );
  }

  Future<void> _openFolder(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final dir = File(Platform.resolvedExecutable).parent.path;
    try {
      if (Platform.isWindows) {
        await Process.start('explorer', [dir], mode: ProcessStartMode.detached);
      } else if (Platform.isMacOS) {
        await Process.start('open', [dir], mode: ProcessStartMode.detached);
      } else {
        await Process.start('xdg-open', [dir], mode: ProcessStartMode.detached);
      }
    } catch (_) {
      if (context.mounted) {
        showSettingsMessage(context, l10n.autofillFolderError);
      }
    }
  }

  Future<void> _copyCommand(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cmd = Platform.isWindows
        ? r'.\register_host.ps1 -ExtensionId <EXTENSION_ID>'
        : './register_host.sh <EXTENSION_ID>';
    await Clipboard.setData(ClipboardData(text: cmd));
    if (context.mounted) {
      showSettingsMessage(context, l10n.autofillCommandCopied);
    }
  }
}
