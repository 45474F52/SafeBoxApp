import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/l10n/usb_key_messages.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/error/storage_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/usb_key_info.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/auth/application/usb_key_controller.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';

/// Создание USB-ключа. [existing] != null — режим перезаписи.
/// pop(true) = ключ записан.
class UsbKeyCreateDialog extends ConsumerStatefulWidget {
  const UsbKeyCreateDialog({super.key, this.existing});

  final UsbKeyLocation? existing;

  @override
  ConsumerState<UsbKeyCreateDialog> createState() => _UsbKeyCreateDialogState();
}

class _UsbKeyCreateDialogState extends ConsumerState<UsbKeyCreateDialog> {
  final _pin = TextEditingController();
  final _repeat = TextEditingController();
  final _label = TextEditingController();

  List<UsbDrive> _drives = [];
  UsbDrive? _selected;
  bool _loadingDrives = true;
  bool _submitting = false;
  String? _errorKey;

  @override
  void initState() {
    super.initState();
    _label.text = widget.existing?.info.label ?? '';
    _loadDrives();
  }

  @override
  void dispose() {
    _pin.dispose();
    _repeat.dispose();
    _label.dispose();
    super.dispose();
  }

  Future<void> _loadDrives() async {
    final drives = await ref.read(usbKeyServiceProvider).findUsbDrives();
    if (!mounted) return;
    setState(() {
      _drives = drives;
      _loadingDrives = false;
      final existingPath = widget.existing?.drivePath;
      if (existingPath != null) {
        UsbDrive? match;
        for (final d in drives) {
          if (d.path == existingPath) {
            match = d;
            break;
          }
        }
        _selected = match ?? widget.existing!.drive;
        if (match == null) _drives = [_selected!, ..._drives];
      } else {
        _selected = drives.isEmpty ? null : drives.first;
      }
    });
  }

  Future<void> _pickFolder() async {
    UsbDrive? drive;
    if (Platform.isAndroid) {
      drive = await ref.read(usbKeyStorageProvider).grantDrive();
    } else {
      final path = await FilePickerPlatform.instance.getDirectoryPath(
        dialogTitle: context.l10n.usbKeyPickFolder,
      );
      if (path != null) {
        final segments = path
            .split(Platform.pathSeparator)
            .where((s) => s.isNotEmpty);
        drive = UsbDrive(
          path: path,
          displayName: segments.isEmpty ? path : segments.last,
        );
      }
    }
    if (drive == null || !mounted) return;
    setState(() {
      _drives = [drive!, ..._drives.where((d) => d.path != drive!.path)];
      _selected = drive;
    });
  }

  Future<void> _submit() async {
    final drive = _selected;
    if (drive == null) {
      setState(() => _errorKey = 'usbKeyNoDrives');
      return;
    }
    final pin = _pin.text;
    if (!RegExp(r'^\d{6,64}$').hasMatch(pin)) {
      setState(() => _errorKey = 'usbPinInvalid');
      return;
    }
    if (pin != _repeat.text) {
      setState(() => _errorKey = 'usbPinsDoNotMatch');
      return;
    }
    final session = ref.read(sessionControllerProvider);
    if (session is! SessionUnlocked) {
      setState(() => _errorKey = 'usbKeySessionLocked');
      return;
    }

    setState(() {
      _submitting = true;
      _errorKey = null;
    });
    try {
      await ref
          .read(usbKeyServiceProvider)
          .createUsbKey(
            drivePath: drive.path,
            key: session.key, // ключ сессии, сервис его НЕ обнуляет
            pin: pin,
            label: _label.text,
          );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorKey = e.message == AuthErrorCode.usbPinInvalid
            ? 'usbPinInvalid'
            : 'usbKeyWriteFailed';
      });
    } on StorageException {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorKey = 'usbKeyWriteFailed';
      });
    } catch (e) {
      AppLogger.error('UsbKey create failed (${e.runtimeType})');
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorKey = 'usbKeyWriteFailed';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final rewrite = widget.existing != null;
    final errorText = _errorKey == null
        ? null
        : usbKeyMessage(context.l10n, _errorKey!);

    return PopScope(
      canPop: !_submitting,
      child: AlertDialog(
        scrollable: true,
        title: Text(
          rewrite
              ? context.l10n.usbKeyRewriteTitle
              : context.l10n.usbKeyCreateTitle,
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 420, maxWidth: 640),
          child: AbsorbPointer(
            absorbing: _submitting,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (rewrite)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      context.l10n.usbKeyRewriteWarning,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                if (_loadingDrives)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                else if (_drives.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(context.l10n.usbKeyNoDrives),
                  )
                else
                  DropdownButtonFormField<UsbDrive>(
                    initialValue: _selected,
                    items: [
                      for (final d in _drives)
                        DropdownMenuItem(value: d, child: Text(d.displayName)),
                    ],
                    onChanged: _submitting
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() => _selected = value);
                            }
                          },
                    decoration: InputDecoration(
                      labelText: context.l10n.usbKeySelectDrive,
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _submitting ? null : _pickFolder,
                    icon: const Icon(Icons.folder_open),
                    label: Text(
                      Platform.isAndroid
                          ? context.l10n.usbKeyGrantDrive
                          : context.l10n.usbKeyPickFolder,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _label,
                  maxLength: 64,
                  decoration: InputDecoration(
                    labelText: context.l10n.usbKeyLabelLabel,
                  ),
                ),
                const SizedBox(height: 12),
                AppSecureField(
                  controller: _pin,
                  label: context.l10n.usbPinLabel,
                  onChanged: (_) {
                    if (_errorKey != null) setState(() => _errorKey = null);
                  },
                  errorText: errorText,
                  textInputAction: TextInputAction.next,
                  enabled: !_submitting,
                ),
                const SizedBox(height: 12),
                AppSecureField(
                  controller: _repeat,
                  label: context.l10n.usbPinRepeatLabel,
                  onChanged: (_) {
                    if (_errorKey != null) setState(() => _errorKey = null);
                  },
                  onFieldSubmitted: (_) => _submit(),
                  textInputAction: TextInputAction.done,
                  enabled: !_submitting,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12),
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
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_submitting)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _submitting ? null : () => Navigator.of(context).pop(),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: Text(
              rewrite
                  ? context.l10n.usbKeyRewrite
                  : context.l10n.usbKeyCreateAction,
            ),
          ),
        ],
      ),
    );
  }
}
