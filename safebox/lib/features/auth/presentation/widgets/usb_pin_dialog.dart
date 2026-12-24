import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/l10n/usb_key_messages.dart';
import 'package:safebox/domain/entities/usb_key_info.dart';
import 'package:safebox/features/auth/application/usb_key_controller.dart';
import 'package:safebox/shared/layout/dialog_tokens.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';
import 'package:safebox/shared/widgets/lockout_timer.dart';

class UsbPinDialog extends ConsumerStatefulWidget {
  const UsbPinDialog({super.key, required this.locations});
  final List<UsbKeyLocation> locations;

  @override
  ConsumerState<UsbPinDialog> createState() => _UsbPinDialogState();
}

class _UsbPinDialogState extends ConsumerState<UsbPinDialog> {
  final _pin = TextEditingController();
  late UsbKeyLocation _selected = widget.locations.first;
  String? _errorKey;
  int? _remainingAttempts;
  late final LockoutTimer _lockout = LockoutTimer(
    onTick: () {
      if (mounted) setState(() {});
    },
  );

  @override
  void dispose() {
    _lockout.dispose();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_lockout.isActive) return;
    final pin = _pin.text;
    if (!RegExp(r'^\d{6,64}$').hasMatch(pin)) {
      setState(() {
        _errorKey = 'usbPinInvalid';
        _remainingAttempts = null;
      });
      return;
    }
    setState(() => _errorKey = null);
    final failure = await ref
        .read(usbLoginControllerProvider.notifier)
        .unlock(drivePath: _selected.drivePath, pin: pin);
    _pin.clear();
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(true);
      return;
    }
    final retryAfter = failure.retryAfter;
    if (retryAfter != null) {
      setState(() {
        _remainingAttempts = null;
        _errorKey = null;
      });
      _lockout.start(retryAfter);
      return;
    }
    setState(() {
      _errorKey = failure.messageKey;
      _remainingAttempts = failure.remainingAttempts;
    });
  }

  String _locationLabel(UsbKeyLocation loc) {
    final label = loc.info.label.isEmpty
        ? context.l10n.usbKeyUnnamed
        : loc.info.label;
    return '$label — ${loc.drive.displayName}';
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(usbLoginControllerProvider);
    final locked = _lockout.isActive;
    final attemptsLeft = _remainingAttempts;

    String? errorText = _errorKey == null
        ? null
        : usbKeyMessage(context.l10n, _errorKey!);
    if (locked) {
      errorText = context.l10n.loginLockedOut(
        formatLockoutRetry(context.l10n, _lockout.remaining),
      );
    }

    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        title: Text(context.l10n.usbLoginTitle),
        content: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: 360,
            maxWidth: DialogTokens.small,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.locations.length > 1) ...[
                DropdownButtonFormField<UsbKeyLocation>(
                  initialValue: _selected,
                  items: [
                    for (final loc in widget.locations)
                      DropdownMenuItem(
                        value: loc,
                        child: Text(_locationLabel(loc)),
                      ),
                  ],
                  onChanged: busy || locked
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
                const SizedBox(height: 12),
              ] else
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(_locationLabel(_selected)),
                ),
              AppSecureField(
                controller: _pin,
                label: context.l10n.usbPinLabel,
                onChanged: (_) {
                  if (_errorKey != null) setState(() => _errorKey = null);
                },
                errorText: errorText,
                helperText: !locked && attemptsLeft != null && attemptsLeft > 0
                    ? context.l10n.loginAttemptsLeft(attemptsLeft)
                    : null,
                onFieldSubmitted: (_) => _submit(),
                textInputAction: TextInputAction.done,
                enabled: !busy && !locked,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.of(context).pop(),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: busy || locked ? null : _submit,
            child: busy
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(context.l10n.usbLoginAction),
          ),
        ],
      ),
    );
  }
}
