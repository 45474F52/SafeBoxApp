import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/platform/system_settings.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/autofill/autofill_remote_result.dart';
import 'package:safebox/domain/autofill/cross_device_autofill_status.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/features/autofill/application/autofill_controller.dart';
import 'package:safebox/features/autofill/application/cross_device_autofill_status_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';

class AutofillSection extends ConsumerWidget {
  const AutofillSection({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crossDevice = _crossDeviceTiles(context, ref);

    // Mobile: accessibility-fallback (Android) + cross-device.
    if (!PlatformExtensions.isDesktop) {
      return SettingsSection(
        title: context.l10n.autofillSection,
        children: [
          if (Platform.isAndroid) const _AccessibilityAutofillBlock(),
          ...crossDevice,
        ],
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
    final last = ref.watch(crossDeviceAutofillStatusProvider);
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
      if (Platform.isAndroid)
        ListTile(
          leading: const Icon(Icons.notifications_active_outlined),
          title: Text(context.l10n.crossDeviceAutofillBackgroundEnable),
          subtitle: Text(context.l10n.crossDeviceAutofillBackgroundEnableHint),
          trailing: Switch(
            value: settings.crossDeviceAutofillBackgroundEnabled,
            onChanged: enabled
                ? controller.setCrossDeviceAutofillBackgroundEnabled
                : null,
          ),
        ),
      if (PlatformExtensions.isDesktop)
        ListTile(
          leading: const Icon(Icons.desktop_windows_outlined),
          title: Text(context.l10n.crossDeviceAutofillDesktopReceiverTitle),
          subtitle: Text(context.l10n.crossDeviceAutofillDesktopReceiverHint),
        ),
      ListTile(
        leading: const Icon(Icons.timer_outlined),
        title: Text(context.l10n.crossDeviceAutofillTimeoutLabel),
        subtitle: Text(context.l10n.crossDeviceAutofillTimeoutHint),
      ),
      ListTile(
        leading: const Icon(Icons.history_outlined),
        title: Text(context.l10n.crossDeviceAutofillLastLookup),
        subtitle: Text(
          last == null
              ? context.l10n.crossDeviceAutofillNever
              : _lastLookupLine(context, last),
        ),
      ),
    ];
  }

  String _lastLookupLine(BuildContext context, CrossDeviceAutofillStatus last) {
    final time = _formatTime(last.at);
    final reason = _reasonLabel(context, last.reason);
    final peer = last.peerAlias == null ? '' : ' · ${last.peerAlias}';
    return '$time · $reason$peer · ${last.host}';
  }

  String _formatTime(DateTime utc) {
    final local = utc.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(local.day)}.${two(local.month)} '
        '${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
  }

  String _reasonLabel(BuildContext context, CrossDeviceAutofillReason reason) =>
      switch (reason) {
        CrossDeviceAutofillReason.found =>
          context.l10n.crossDeviceAutofillReasonFound,
        CrossDeviceAutofillReason.disabled =>
          context.l10n.crossDeviceAutofillReasonDisabled,
        CrossDeviceAutofillReason.locked =>
          context.l10n.crossDeviceAutofillReasonLocked,
        CrossDeviceAutofillReason.noSession =>
          context.l10n.crossDeviceAutofillReasonNoSession,
        CrossDeviceAutofillReason.notFound =>
          context.l10n.crossDeviceAutofillReasonNotFound,
        CrossDeviceAutofillReason.denied =>
          context.l10n.crossDeviceAutofillReasonDenied,
        CrossDeviceAutofillReason.timeout =>
          context.l10n.crossDeviceAutofillReasonTimeout,
        CrossDeviceAutofillReason.network =>
          context.l10n.crossDeviceAutofillReasonNetwork,
        CrossDeviceAutofillReason.protocol =>
          context.l10n.crossDeviceAutofillReasonProtocol,
        CrossDeviceAutofillReason.error =>
          context.l10n.crossDeviceAutofillReasonError,
      };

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

// --- Accessibility fallback (Android) ---

/// Флаг и системный статус живут в native — читаем через канал.
/// Screen-scoped: при возврате из системных настроек перечитываем.
final _accessibilityAutofillStatusProvider =
    FutureProvider.autoDispose<_AccessibilityStatus>((ref) async {
      final flag = await SystemSettings.accessibilityAutofillEnabled();
      final service = await SystemSettings.isAccessibilityServiceEnabled();
      return _AccessibilityStatus(flagEnabled: flag, serviceEnabled: service);
    });

final class _AccessibilityStatus {
  const _AccessibilityStatus({
    required this.flagEnabled,
    required this.serviceEnabled,
  });

  final bool flagEnabled;
  final bool serviceEnabled;
}

class _AccessibilityAutofillBlock extends ConsumerStatefulWidget {
  const _AccessibilityAutofillBlock();

  @override
  ConsumerState<_AccessibilityAutofillBlock> createState() =>
      _AccessibilityAutofillBlockState();
}

class _AccessibilityAutofillBlockState
    extends ConsumerState<_AccessibilityAutofillBlock>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Пользователь мог включить/выключить сервис в системных настройках.
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(_accessibilityAutofillStatusProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(_accessibilityAutofillStatusProvider);
    return status.when(
      loading: () => ListTile(
        leading: const Icon(Icons.accessibility_new),
        title: Text(context.l10n.accessibilityAutofillEnable),
        subtitle: const LinearProgressIndicator(minHeight: 2),
      ),
      error: (_, _) => ListTile(
        leading: const Icon(Icons.accessibility_new),
        title: Text(context.l10n.accessibilityAutofillEnable),
        subtitle: Text(context.l10n.accessibilityAutofillStatusError),
        onTap: () => ref.invalidate(_accessibilityAutofillStatusProvider),
      ),
      data: (s) => _buildTiles(context, s),
    );
  }

  Widget _buildTiles(BuildContext context, _AccessibilityStatus s) {
    final theme = Theme.of(context);
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.accessibility_new),
          title: Text(context.l10n.accessibilityAutofillEnable),
          subtitle: Text(context.l10n.accessibilityAutofillEnableHint),
          trailing: Switch(
            value: s.flagEnabled,
            onChanged: (v) => _toggle(v, s),
          ),
        ),
        ListTile(
          leading: Icon(
            s.serviceEnabled ? Icons.check_circle_outline : Icons.error_outline,
            color: s.serviceEnabled ? Colors.green : theme.colorScheme.error,
          ),
          title: Text(context.l10n.accessibilityAutofillStatusTitle),
          subtitle: Text(
            s.serviceEnabled
                ? context.l10n.accessibilityAutofillStatusEnabled
                : context.l10n.accessibilityAutofillStatusDisabled,
          ),
          onTap: s.serviceEnabled
              ? null
              : () => SystemSettings.openAccessibilitySettings(),
        ),
        ListTile(
          leading: const Icon(Icons.settings_outlined),
          title: Text(context.l10n.accessibilityAutofillOpenSettings),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => SystemSettings.openAccessibilitySettings(),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            context.l10n.accessibilityAutofillDescription,
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  Future<void> _toggle(bool value, _AccessibilityStatus current) async {
    final ok = await SystemSettings.setAccessibilityAutofillEnabled(value);
    if (!mounted) return;
    if (!ok) {
      showSettingsMessage(
        context,
        context.l10n.accessibilityAutofillToggleError,
      );
      return;
    }
    ref.invalidate(_accessibilityAutofillStatusProvider);
    // Включили флаг, но сервис ещё не разрешён системой — ведём в настройки.
    if (value && !current.serviceEnabled) {
      await SystemSettings.openAccessibilitySettings();
    }
  }
}
