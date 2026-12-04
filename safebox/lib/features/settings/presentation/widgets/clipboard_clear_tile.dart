import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/shared/widgets/app_dropdown.dart';

enum ClipboardClearOption {
  never,
  tenSeconds,
  thirtySeconds,
  oneMinute,
  twoMinutes,
}

extension ClipboardClearOptionX on ClipboardClearOption {
  int get seconds => switch (this) {
    ClipboardClearOption.never => 0,
    ClipboardClearOption.tenSeconds => 10,
    ClipboardClearOption.thirtySeconds => 30,
    ClipboardClearOption.oneMinute => 60,
    ClipboardClearOption.twoMinutes => 120,
  };

  static ClipboardClearOption fromSeconds(int value) {
    for (final option in ClipboardClearOption.values) {
      if (option.seconds == value) return option;
    }
    return ClipboardClearOption.thirtySeconds;
  }

  String label(AppLocalizations s) => switch (this) {
    ClipboardClearOption.never => s.clipboardClearNever,
    ClipboardClearOption.tenSeconds => s.clipboardClear10Sec,
    ClipboardClearOption.thirtySeconds => s.clipboardClear30Sec,
    ClipboardClearOption.oneMinute => s.clipboardClear1Min,
    ClipboardClearOption.twoMinutes => s.clipboardClear2Min,
  };
}

class ClipboardClearTile extends StatelessWidget {
  const ClipboardClearTile({
    super.key,
    required this.seconds,
    required this.onChanged,
  });

  final int seconds;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return ListTile(
      leading: const Icon(Icons.content_paste_off_outlined),
      title: Text(s.settingsClipboardClear),
      trailing: AppDropdown<ClipboardClearOption>(
        value: ClipboardClearOptionX.fromSeconds(seconds),
        options: [
          for (final option in ClipboardClearOption.values)
            AppDropdownOption(value: option, label: option.label(s)),
        ],
        onChanged: (value) => onChanged(value.seconds),
      ),
    );
  }
}
