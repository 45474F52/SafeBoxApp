import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/theme/app_spacing.dart';

/// Каркас нижней панели фильтров: шапка со сбросом, прокручиваемое тело,
/// закреплённая кнопка применения. Содержимое задаёт фича.
class VaultFilterSheet extends StatelessWidget {
  const VaultFilterSheet({
    super.key,
    required this.title,
    required this.applyLabel,
    required this.resetLabel,
    required this.onApply,
    required this.onReset,
    required this.child,
  });

  static const _maxHeightFactor = 0.86;
  static const _handleWidth = 32.0;
  static const _handleHeight = 4.0;

  final String title;
  final String applyLabel;
  final String resetLabel;
  final VoidCallback onApply;
  final VoidCallback onReset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxHeight = MediaQuery.sizeOf(context).height * _maxHeightFactor;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: _handleWidth,
              height: _handleHeight,
              decoration: BoxDecoration(
                color: scheme.outlineVariant,
                borderRadius: BorderRadius.circular(_handleHeight),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleLarge),
                  ),
                  TextButton(onPressed: onReset, child: Text(resetLabel)),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: child,
              ),
            ),
            const Divider(height: 1),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onApply,
                    child: Text(applyLabel),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Единый показ панели фильтров для всех списков.
Future<void> showVaultFilterSheet(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: builder,
  );
}
