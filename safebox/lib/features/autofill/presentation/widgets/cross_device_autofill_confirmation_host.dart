import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/autofill/application/cross_device_autofill_confirmation_controller.dart';

/// Глобальный хост подтверждения cross-device autofill (по образцу
/// PairingDialogHost). Оборачивает корень разблокированного приложения.
class CrossDeviceAutofillConfirmationHost extends ConsumerStatefulWidget {
  const CrossDeviceAutofillConfirmationHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<CrossDeviceAutofillConfirmationHost> createState() =>
      _CrossDeviceAutofillConfirmationHostState();
}

class _CrossDeviceAutofillConfirmationHostState
    extends ConsumerState<CrossDeviceAutofillConfirmationHost> {
  String? _dialogId;

  @override
  Widget build(BuildContext context) {
    ref.listen(crossDeviceAutofillConfirmationProvider, (_, next) {
      if (next == null) return;
      if (_dialogId != null) {
        ref
            .read(crossDeviceAutofillConfirmationProvider.notifier)
            .deny(next.id);
        return;
      }
      _show(next);
    });
    return widget.child;
  }

  void _show(CrossDeviceAutofillConfirmationRequest request) {
    _dialogId = request.id;
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CrossDeviceAutofillConfirmationDialog(request: request),
    ).then((approved) {
      _dialogId = null;
      if (!mounted) return;
      final controller = ref.read(
        crossDeviceAutofillConfirmationProvider.notifier,
      );
      if (approved == true) {
        controller.allow(request.id);
      } else {
        controller.deny(request.id);
      }
    });
  }
}

class _CrossDeviceAutofillConfirmationDialog extends StatefulWidget {
  const _CrossDeviceAutofillConfirmationDialog({required this.request});

  final CrossDeviceAutofillConfirmationRequest request;

  @override
  State<_CrossDeviceAutofillConfirmationDialog> createState() =>
      _CrossDeviceAutofillConfirmationDialogState();
}

class _CrossDeviceAutofillConfirmationDialogState
    extends State<_CrossDeviceAutofillConfirmationDialog> {
  Timer? _timer;
  late int _remaining = _secondsLeft();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _remaining = _secondsLeft());
      if (_remaining <= 0) {
        _timer?.cancel();
        Navigator.of(context).pop(false);
      }
    });
  }

  int _secondsLeft() =>
      widget.request.expiresAt.difference(DateTime.now()).inSeconds;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final theme = Theme.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(context.l10n.crossDeviceAutofillConfirmationTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.crossDeviceAutofillConfirmationMessage(
              request.peerAlias,
              request.host,
            ),
          ),
          const SizedBox(height: 12),
          Text(request.host, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Text(
            context.l10n.crossDeviceAutofillConfirmationTimeLeft(
              _remaining < 0 ? 0 : _remaining,
            ),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.crossDeviceAutofillConfirmationDeny),
        ),
        FilledButton(
          onPressed: _remaining > 0
              ? () => Navigator.of(context).pop(true)
              : null,
          child: Text(context.l10n.crossDeviceAutofillConfirmationAllow),
        ),
      ],
    );
  }
}
