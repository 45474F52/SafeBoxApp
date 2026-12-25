import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/theme/app_spacing.dart';

/// Тайл «иконка + подпись + контрол» для секций настроек.
///
/// ListTile.trailing отдаёт контролу столько места, сколько тот попросит:
/// длинная метка dropdown сжимает заголовок до ширины меньше слова, и текст
/// начинает рваться по буквам. Здесь на узкой ширине контрол уходит на
/// отдельную строку, а заголовок всегда переносится по словам.
class SettingsValueTile extends StatelessWidget {
  const SettingsValueTile({
    super.key,
    required this.icon,
    required this.title,
    required this.control,
    this.subtitle,
    this.enabled = true,
  });

  /// Ниже этой ширины контентной области контрол уходит на вторую строку.
  static const double stackBreakpoint = 420;

  static const double _iconSize = 24;
  static const double _controlShare = 0.45;
  static const SizedBox _textGap = SizedBox(height: 2);

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget control;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: IgnorePointer(
        ignoring: !enabled,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final stacked = width < stackBreakpoint;
              final gap = SizedBox(width: AppSpacing.lg);

              final leading = Icon(
                icon,
                size: _iconSize,
                color: scheme.onSurfaceVariant,
              );

              final texts = Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge,
                  ),
                  if (subtitle != null) ...[
                    _textGap,
                    Text(
                      subtitle!,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              );

              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        leading,
                        gap,
                        Expanded(child: texts),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Padding(
                      padding: const EdgeInsets.only(
                        left: _iconSize + AppSpacing.lg,
                      ),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: control,
                      ),
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  leading,
                  gap,
                  Expanded(child: texts),
                  gap,
                  // Контрол не может отобрать у заголовка больше 45% ширины.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: width * _controlShare,
                    ),
                    child: control,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
