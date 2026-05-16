import 'dart:async';

import 'package:flutter/material.dart';
import 'package:safebox/l10n/strings.dart';
import 'package:safebox/services/sync/sync_decision.dart';

class SyncConfirmDialog extends StatefulWidget {
  final int totalTime;
  const SyncConfirmDialog({super.key, this.totalTime = 15});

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
    return AlertDialog(
      title: Text(strings.synchronization),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
