import 'package:material_ui/material_ui.dart';

final class AppDropdownOption<T> {
  const AppDropdownOption({required this.value, required this.label});

  final T value;
  final String label;
}

class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.enabled = true,
  });

  final T value;
  final List<AppDropdownOption<T>> options;
  final ValueChanged<T>? onChanged;
  final bool enabled;

  static const _highlightPadding = EdgeInsets.symmetric(horizontal: 12);
  static const _highlightRadius = BorderRadius.all(Radius.circular(8));
  static const _menuMaxHeight = 320.0;

  @override
  Widget build(BuildContext context) {
    return DropdownButton<T>(
      value: value,
      padding: _highlightPadding,
      borderRadius: _highlightRadius,
      underline: const SizedBox.shrink(),
      menuMaxHeight: _menuMaxHeight,
      onChanged: enabled
          ? (next) {
              if (next != null) onChanged?.call(next);
            }
          : null,
      items: [
        for (final option in options)
          DropdownMenuItem<T>(value: option.value, child: Text(option.label)),
      ],
    );
  }
}
