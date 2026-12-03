import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

enum AutoLockOption { never, oneMinute, fiveMinutes, fifteenMinutes, oneHour }

extension AutoLockOptionX on AutoLockOption {
  Duration? get timeout => switch (this) {
    AutoLockOption.never => null,
    AutoLockOption.oneMinute => const Duration(minutes: 1),
    AutoLockOption.fiveMinutes => const Duration(minutes: 5),
    AutoLockOption.fifteenMinutes => const Duration(minutes: 15),
    AutoLockOption.oneHour => const Duration(hours: 1),
  };

  static AutoLockOption fromTimeout(Duration? timeout) {
    if (timeout == null) return AutoLockOption.never;
    for (final option in AutoLockOption.values) {
      if (option.timeout == timeout) return option;
    }
    return AutoLockOption.never;
  }

  String label(AppLocalizations s) => switch (this) {
    AutoLockOption.never => s.autoLockNever,
    AutoLockOption.oneMinute => s.autoLock1Min,
    AutoLockOption.fiveMinutes => s.autoLock5Min,
    AutoLockOption.fifteenMinutes => s.autoLock15Min,
    AutoLockOption.oneHour => s.autoLock1Hour,
  };
}

class AutoLockTile extends StatelessWidget {
  const AutoLockTile({
    super.key,
    required this.timeout,
    required this.onChanged,
  });

  final Duration? timeout;
  final ValueChanged<Duration?> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final selected = AutoLockOptionX.fromTimeout(timeout);
    return ListTile(
      leading: const Icon(Icons.timer_outlined),
      title: Text(s.settingsAutoLock),
      trailing: DropdownButton<AutoLockOption>(
        value: selected,
        underline: const SizedBox.shrink(),
        onChanged: (value) {
          if (value != null) onChanged(value.timeout);
        },
        items: [
          for (final option in AutoLockOption.values)
            DropdownMenuItem(value: option, child: Text(option.label(s))),
        ],
      ),
    );
  }
}
