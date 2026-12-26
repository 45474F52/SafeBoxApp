import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/entities/clipboard_clear_mode.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';

class ClipboardSection extends ConsumerWidget {
  const ClipboardSection({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(settingsControllerProvider.notifier);
    final wayland = Platform.isLinux && _isWayland();
    return SettingsSection(
      title: context.l10n.settingsClipboardSection,
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.cleaning_services_outlined),
          title: Text(context.l10n.clipboardClearEnabled),
          subtitle: Text(context.l10n.clipboardClearEnabledHint),
          value: settings.clipboardClearEnabled,
          onChanged: (v) => saveSetting(
            context,
            () => controller.setClipboardClearEnabled(v),
          ),
        ),
        ListTile(
          enabled: settings.clipboardClearEnabled,
          title: Text(context.l10n.clipboardClearSeconds),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Slider(
                min: 10,
                max: 120,
                divisions: 22,
                value: settings.clipboardClearSeconds.toDouble(),
                label: context.l10n.clipboardSecondsFmt(
                  settings.clipboardClearSeconds,
                ),
                onChanged: settings.clipboardClearEnabled
                    ? (v) => controller.setClipboardClearSeconds(v.round())
                    : null,
              ),
              Text(
                context.l10n.clipboardSecondsFmt(
                  settings.clipboardClearSeconds,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        ListTile(
          enabled: settings.clipboardClearEnabled,
          title: Text(context.l10n.clipboardClearMode),
          subtitle: Text(
            settings.clipboardClearMode == ClipboardClearMode.aggressive
                ? context.l10n.clipboardModeAggressiveDesc
                : context.l10n.clipboardModeSafeDesc,
          ),
        ),
        if (settings.clipboardClearEnabled)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<ClipboardClearMode>(
              segments: [
                ButtonSegment(
                  value: ClipboardClearMode.safe,
                  label: Text(context.l10n.clipboardModeSafe),
                ),
                ButtonSegment(
                  value: ClipboardClearMode.aggressive,
                  label: Text(context.l10n.clipboardModeAggressive),
                ),
              ],
              selected: {settings.clipboardClearMode},
              onSelectionChanged: (v) =>
                  controller.setClipboardClearMode(v.first),
            ),
          ),
        if (wayland && settings.clipboardClearEnabled)
          ListTile(
            leading: Icon(
              Icons.info_outline,
              color: Theme.of(context).colorScheme.secondary,
            ),
            title: Text(context.l10n.clipboardWaylandWarning),
            subtitle: Text(context.l10n.clipboardWaylandWarningHint),
            dense: true,
          ),
      ],
    );
  }

  static bool _isWayland() {
    if (!Platform.isLinux) return false;
    return Platform.environment['XDG_SESSION_TYPE'] == 'wayland' ||
        Platform.environment['WAYLAND_DISPLAY'] != null;
  }
}
