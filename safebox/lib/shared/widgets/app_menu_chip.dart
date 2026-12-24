import 'package:material_ui/material_ui.dart';

class AppMenuChipOption<T> {
  const AppMenuChipOption({required this.value, required this.label});
  final T? value;
  final String label;
}

/// Generic chip-меню: теги (с «все»), сортировка, банк, эмитент, алгоритм.
class AppMenuChip<T> extends StatelessWidget {
  const AppMenuChip({
    super.key,
    required this.selected,
    required this.options,
    required this.currentLabel,
    required this.onSelected,
    this.highlightWhenSelected = true,
  });

  final T? selected;
  final List<AppMenuChipOption<T>> options;
  final String currentLabel;
  final ValueChanged<T?> onSelected;
  final bool highlightWhenSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T?>(
      child: FilterChip(
        label: Text(currentLabel),
        selected: highlightWhenSelected && selected != null,
        onSelected: (_) {},
      ),
      itemBuilder: (context) => [
        for (final o in options)
          PopupMenuItem<T?>(
            value: o.value,
            onTap: () => onSelected(o.value),
            child: Text(o.label),
          ),
      ],
    );
  }
}
