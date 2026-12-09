import 'package:material_ui/material_ui.dart';

/// Визуализация strength-score (0..1). Dumb: принимает double.
class AppStrengthIndicator extends StatelessWidget {
  const AppStrengthIndicator({
    super.key,
    required this.score,
    this.width = 32,
    this.height = 4,
  }) : assert(score >= 0 && score <= 1);

  final double score;
  final double width;
  final double height;

  static const double _thresholdWeak = 0.4;
  static const double _thresholdMedium = 0.7;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = _pickColor(scheme);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }

  Color _pickColor(ColorScheme scheme) {
    if (score < _thresholdWeak) return scheme.error;
    if (score < _thresholdMedium) return scheme.tertiary;
    return scheme.primary;
  }
}
