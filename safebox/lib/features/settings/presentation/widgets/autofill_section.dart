import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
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
    final crossDevice = _crossDeviceTiles(context, ref);

    // Mobile: только cross-device fallback, без desktop-обвязки.
    if (!PlatformExtensions.isDesktop) {
      return SettingsSection(
        title: context.l10n.autofillSection,
        children: crossDevice,
      );
    }

    final status = ref.watch(autofillControllerProvider);
    final String statusText;
    switch (status) {
      case AutofillStatus.running:
        statusText = context.l10n.autofillStatusRunning;
      case AutofillStatus.error:
        statusText = context.l10n.autofillStatusError;
      case AutofillStatus.stopped:
        statusText = context.l10n.autofillStatusLocked;
      case AutofillStatus.disabled:
        statusText = context.l10n.autofillStatusDisabled;
    }

    return SettingsSection(
      title: context.l10n.autofillSection,
      children: [
        ListTile(
          leading: const Icon(Icons.password_outlined),
          title: Text(context.l10n.autofillEnable),
          subtitle: Text(context.l10n.autofillEnableHint),
          trailing: Switch(
            value: settings.autofillEnabled,
            onChanged: (v) => ref
                .read(settingsControllerProvider.notifier)
                .setAutofillEnabled(v),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.rocket_launch_outlined),
          title: Text(context.l10n.autostartEnable),
          subtitle: Text(context.l10n.autostartEnableHint),
          trailing: Switch(
            value: settings.autostartEnabled,
            onChanged: (v) => ref
                .read(settingsControllerProvider.notifier)
                .setAutostartEnabled(v),
          ),
        ),
        ...crossDevice,
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: Text(context.l10n.autofillStatusTitle),
          subtitle: Text(statusText),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            context.l10n.autofillInstructions,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        ListTile(
          leading: const Icon(Icons.folder_open_outlined),
          title: Text(context.l10n.autofillOpenFolder),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openFolder(context),
        ),
        ListTile(
          leading: const Icon(Icons.terminal_outlined),
          title: Text(context.l10n.autofillCopyCommand),
          trailing: const Icon(Icons.copy_outlined),
          onTap: () => _copyCommand(context),
        ),
      ],
    );
  }

  List<Widget> _crossDeviceTiles(BuildContext context, WidgetRef ref) {
    final enabled = settings.crossDeviceAutofillEnabled;
    final controller = ref.read(settingsControllerProvider.notifier);
    return [
      ListTile(
        leading: const Icon(Icons.devices_other_outlined),
        title: Text(context.l10n.crossDeviceAutofillEnable),
        subtitle: Text(context.l10n.crossDeviceAutofillEnableHint),
        trailing: Switch(
          value: enabled,
          onChanged: controller.setCrossDeviceAutofillEnabled,
        ),
      ),
      ListTile(
        leading: const Icon(Icons.verified_user_outlined),
        title: Text(context.l10n.crossDeviceAutofillRequireConfirmation),
        subtitle: Text(context.l10n.crossDeviceAutofillRequireConfirmationHint),
        trailing: Switch(
          value: settings.crossDeviceAutofillRequireConfirmation,
          onChanged: enabled
              ? controller.setCrossDeviceAutofillRequireConfirmation
              : null,
        ),
      ),
      ListTile(
        leading: const Icon(Icons.timer_outlined),
        title: Text(context.l10n.crossDeviceAutofillTimeoutLabel),
        subtitle: Text(context.l10n.crossDeviceAutofillTimeoutHint),
      ),
    ];
  }

  Future<void> _openFolder(BuildContext context) async {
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
        showSettingsMessage(context, context.l10n.autofillFolderError);
      }
    }
  }

  Future<void> _copyCommand(BuildContext context) async {
    final cmd = Platform.isWindows
        ? r'.\register_host.ps1 -ExtensionId <EXTENSION_ID>'
        : './register_host.sh <EXTENSION_ID>';
    await Clipboard.setData(ClipboardData(text: cmd));
    if (context.mounted) {
      showSettingsMessage(context, context.l10n.autofillCommandCopied);
    }
  }
}
