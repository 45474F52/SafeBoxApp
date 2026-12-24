import 'package:material_ui/material_ui.dart';

/// Dumb-скелетон формы/панели: label + поле ×N + кнопка.
/// Статичный, без shimmer: первая загрузка формы короткая.
class AppFormSkeleton extends StatelessWidget {
  const AppFormSkeleton({
    super.key,
    this.fieldCount = 5,
    this.maxWidth = 600,
    this.padding = const EdgeInsets.all(16),
  });

  final int fieldCount;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;

    Widget bar({required double height, double? width}) => Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(12),
      ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SingleChildScrollView(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < fieldCount; i++) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: bar(height: 12, width: 120),
                ),
                const SizedBox(height: 8),
                bar(height: 56),
                const SizedBox(height: 16),
              ],
              const SizedBox(height: 8),
              bar(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}
