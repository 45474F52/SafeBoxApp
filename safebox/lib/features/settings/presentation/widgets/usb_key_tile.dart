import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/platform/usb_key_service.dart';
import 'package:safebox/domain/entities/usb_key_info.dart';
import 'package:safebox/features/auth/application/usb_key_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/usb_key_create_dialog.dart';

/// Секция «USB-ключ» внутри SecuritySection.
/// Desktop (Windows/Linux) — полная работа; остальные платформы — «в разработке».
class UsbKeyTile extends ConsumerStatefulWidget {
  const UsbKeyTile({super.key});

  @override
  ConsumerState<UsbKeyTile> createState() => _UsbKeyTileState();
}

class _UsbKeyTileState extends ConsumerState<UsbKeyTile> {
  bool _busy = false;

  Future<void> _create({UsbKeyLocation? existing}) async {
    final created = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => UsbKeyCreateDialog(existing: existing),
    );
    if (!mounted || created != true) return;
    ref.invalidate(usbKeyScanProvider);
    showSettingsMessage(
      context,
      existing == null
          ? context.l10n.usbKeyCreatedMsg
          : context.l10n.usbKeyRewrittenMsg,
    );
  }

  Future<void> _delete(UsbKeyLocation loc) async {
    final label = loc.info.label.isEmpty
        ? context.l10n.usbKeyUnnamed
        : loc.info.label;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.l10n.usbKeyDeleteConfirmTitle),
        content: Text(context.l10n.usbKeyDeleteConfirm(label)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.usbKeyDelete),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    setState(() => _busy = true);
    try {
      await ref.read(usbKeyServiceProvider).deleteUsbKey(loc.drivePath);
      if (!mounted) return;
      ref.invalidate(usbKeyScanProvider);
      showSettingsMessage(context, context.l10n.usbKeyDeletedMsg);
    } catch (e) {
      AppLogger.error('UsbKey delete failed (${e.runtimeType})');
      if (mounted) {
        showSettingsMessage(context, context.l10n.usbKeyDeleteFailed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final supported = UsbKeyService.isSupported;
    final vaultBusy = ref.watch(vaultBusyProvider);
    final scan = supported ? ref.watch(usbKeyScanProvider) : null;
    final locations = scan?.value ?? const <UsbKeyLocation>[];
    final scanning = (scan?.isLoading ?? false) && locations.isEmpty;
    final busy = _busy || vaultBusy;
    final dateFmt = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const Icon(Icons.usb),
          title: Text(context.l10n.usbKeyTitle),
          subtitle: Text(
            supported ? context.l10n.usbKeyHint : context.l10n.usbKeyInProgress,
          ),
          trailing: supported
              ? (scanning
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: busy
                            ? null
                            : () => ref.invalidate(usbKeyScanProvider),
                      ))
              : null,
        ),
        if (supported) ...[
          for (final loc in locations)
            ListTile(
              leading: const Icon(Icons.vpn_key_outlined),
              title: Text(
                loc.info.label.isEmpty
                    ? context.l10n.usbKeyUnnamed
                    : loc.info.label,
              ),
              subtitle: Text(
                '${context.l10n.usbKeyCreatedAt(dateFmt.format(loc.info.createdAt.toLocal()))}'
                ' • ${loc.drive.displayName}',
              ),
              trailing: PopupMenuButton<String>(
                enabled: !busy,
                onSelected: (value) {
                  if (value == 'rewrite') {
                    _create(existing: loc);
                  } else if (value == 'delete') {
                    _delete(loc);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'rewrite',
                    child: Text(context.l10n.usbKeyRewrite),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(context.l10n.usbKeyDelete),
                  ),
                ],
              ),
            ),
          if (locations.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 18,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.l10n.usbKeyRotationWarning,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(context.l10n.usbKeyCreate),
            onTap: busy ? null : () => _create(),
          ),
        ],
      ],
    );
  }
}
