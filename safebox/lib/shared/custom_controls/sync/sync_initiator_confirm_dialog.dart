import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/domain/sync/entities/device.dart';
import 'package:safebox/shared/custom_controls/sync/device_card.dart';

final class SyncInitiatorConfirmDialog extends StatefulWidget {
  final Device remoteDevice;
  final String sasCode;

  const SyncInitiatorConfirmDialog({
    super.key,
    required this.remoteDevice,
    required this.sasCode,
  });

  @override
  State<SyncInitiatorConfirmDialog> createState() =>
      _SyncInitiatorConfirmDialogState();
}

final class _SyncInitiatorConfirmDialogState
    extends State<SyncInitiatorConfirmDialog> {
  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);

    return AlertDialog(
      title: Text("strings.syncInitiatorConfirmTitle"), // TODO: translate
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Remote device
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  DeviceCard.getIconOfType(widget.remoteDevice.type),
                  color: Colors.blue,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.remoteDevice.toSmartString(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (widget.remoteDevice.lastIp.isNotEmpty)
                        Text(
                          widget.remoteDevice.lastIp,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // SAS
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber.shade300),
            ),
            child: Column(
              children: [
                Text(
                  "strings.sasVerifyInstruction", // TODO: translate
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.sasCode,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Text("strings.syncInitiatorConfirmBody"), // TODO: translate
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(strings.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text("strings.confirm"), // TODO: translate
        ),
      ],
    );
  }
}
