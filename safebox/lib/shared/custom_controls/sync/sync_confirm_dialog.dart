import 'dart:async';

import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/domain/sync/entities/device.dart';
import 'package:safebox/domain/sync/entities/sync_decision.dart';
import 'package:safebox/shared/custom_controls/sync/device_card.dart';

class SyncConfirmDialog extends StatefulWidget {
  final int totalTime;
  final Device? remoteDevice;
  final String sasCode;

  const SyncConfirmDialog({
    super.key,
    this.totalTime = 15,
    required this.remoteDevice,
    required this.sasCode,
  });

  @override
  State<SyncConfirmDialog> createState() => _SyncConfirmDialogState();
}

class _SyncConfirmDialogState extends State<SyncConfirmDialog> {
  late int _remainingTime;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingTime = widget.totalTime;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime > 0) {
        if (mounted) setState(() => _remainingTime--);
      } else {
        _close(SyncDecision.cancel);
      }
    });
  }

  void _close(SyncDecision decision) {
    _timer?.cancel();
    if (mounted) Navigator.pop(context, decision);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final device = widget.remoteDevice;

    return AlertDialog(
      title: Text(strings.synchronization),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (device != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    DeviceCard.getIconOfType(device.type),
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          device.toSmartString(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (device.lastIp.isNotEmpty)
                          Text(
                            device.lastIp,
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

          // SAS code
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

          Text(strings.selectSyncType),
          const SizedBox(height: 20),
          LinearProgressIndicator(value: _remainingTime / widget.totalTime),
          const SizedBox(height: 10),
          Text(strings.syncTimeLeftMessage(_remainingTime.toString())),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => _close(SyncDecision.cancel),
          child: Text(strings.syncTypeCancel),
        ),
        TextButton(
          onPressed: () => _close(SyncDecision.sendOnly),
          child: Text(strings.syncTypeSend),
        ),
        ElevatedButton(
          onPressed: () => _close(SyncDecision.fullSync),
          child: Text(strings.syncTypeTwoWay),
        ),
      ],
    );
  }
}
