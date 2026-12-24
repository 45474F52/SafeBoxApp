import 'package:material_ui/material_ui.dart';

final class AppMenuChipOption<T> {
  const AppMenuChipOption({required this.value, required this.label});
  final T? value;
  final String label;
}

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
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(currentLabel),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
        selected: highlightWhenSelected && selected != null,
        showCheckmark: false,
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
