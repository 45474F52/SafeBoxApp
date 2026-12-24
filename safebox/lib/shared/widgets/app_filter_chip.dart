import 'package:material_ui/material_ui.dart';

class AppFilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onDeleted;

  const AppFilterChip({
    super.key,
    required this.label,
    required this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InputChip(
        label: Text(label),
        onDeleted: onDeleted,
        deleteIcon: const Icon(Icons.close, size: 16),
      ),
    );
  }
}
