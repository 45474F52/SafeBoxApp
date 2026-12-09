import 'package:material_ui/material_ui.dart';
import 'package:safebox/shared/widgets/app_strength_indicator.dart';

/// Dumb: score + строки. Используют auth (create) и settings (change).
class MasterPasswordStrengthBar extends StatelessWidget {
  const MasterPasswordStrengthBar({
    super.key,
    required this.score,
    required this.label,
    this.warning,
  });

  final double score;
  final String label;
  final String? warning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppStrengthIndicator(
                score: score,
                width: double.infinity,
                height: 6,
              ),
            ),
            const SizedBox(width: 8),
            Text(label, style: theme.textTheme.labelMedium),
          ],
        ),
        if (warning != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: scheme.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    warning!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
