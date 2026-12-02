import 'dart:async';

import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

final class NotificationToast extends StatefulWidget {
  final VoidCallback onTap;
  final VoidCallback onDismiss;
  final int initialSeconds;

  const NotificationToast({
    super.key,
    required this.onTap,
    required this.onDismiss,
    this.initialSeconds = 60,
  });

  @override
  State<StatefulWidget> createState() => _NotificationToastState();
}

final class _NotificationToastState extends State<NotificationToast> {
  late int _remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remaining = widget.initialSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining > 0) {
        setState(() => _remaining--);
      } else {
        _timer?.cancel();
        widget.onDismiss();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.all(12.0),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: Colors.blueAccent,
          borderRadius: BorderRadius.circular(12.0),
          boxShadow: [BoxShadow(blurRadius: 10.0, color: Colors.black26)],
        ),
        child: InkWell(
          onTap: widget.onTap,
          child: Row(
            children: [
              const Icon(Icons.sync, color: Colors.white),
              const SizedBox(width: 12.0),
              Expanded(
                child: Text(
                  strings.syncRequestNotify(_remaining),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: widget.onDismiss,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
