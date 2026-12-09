import 'package:material_ui/material_ui.dart';

/// Dumb: иконка + заголовок + описание + опциональный CTA.
/// Адаптируется к доступному пространству: на маленьких экранах уменьшается.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.ctaLabel,
    this.onCtaPressed,
  });

  final IconData icon;
  final String title;
  final String? description;
  final String? ctaLabel;
  final VoidCallback? onCtaPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Адаптивные размеры в зависимости от доступной высоты
        final availableHeight = constraints.maxHeight;
        final isCompact = availableHeight < 300;

        final iconSize = isCompact ? 48.0 : 64.0;
        final iconBottomPadding = isCompact ? 8.0 : 16.0;
        final titleBottomPadding = description != null
            ? (isCompact ? 4.0 : 8.0)
            : 0.0;
        final ctaTopPadding = isCompact ? 16.0 : 24.0;

        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: iconSize,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
                ),
                SizedBox(height: iconBottomPadding),
                Text(
                  title,
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                if (description != null) ...[
                  SizedBox(height: titleBottomPadding),
                  Text(
                    description!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                if (ctaLabel != null && onCtaPressed != null) ...[
                  SizedBox(height: ctaTopPadding),
                  FilledButton.tonal(
                    onPressed: onCtaPressed,
                    child: Text(ctaLabel!),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
