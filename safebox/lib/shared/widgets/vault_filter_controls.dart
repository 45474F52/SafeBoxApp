import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/theme/app_spacing.dart';

/// Один вариант фильтра: значение + уже локализованная подпись.
final class VaultFilterOption<T> {
  const VaultFilterOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Подписанная группа фильтров внутри нижней панели.
class VaultFilterSection extends StatelessWidget {
  const VaultFilterSection({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

/// Одиночный выбор чипом. Перенос строк здесь уместен — панель скроллится.
class VaultFilterChoice<T> extends StatelessWidget {
  const VaultFilterChoice({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<VaultFilterOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final option in options)
          ChoiceChip(
            label: Text(option.label),
            selected: option.value == value,
            onSelected: (_) => onChanged(option.value),
          ),
      ],
    );
  }
}

/// Переключатель-фильтр без лишних отступов.
class VaultFilterToggle extends StatelessWidget {
  const VaultFilterToggle({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.icon,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      secondary: icon == null ? null : Icon(icon),
      title: Text(label),
      value: value,
      onChanged: onChanged,
    );
  }
}
