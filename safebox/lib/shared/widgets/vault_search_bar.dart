import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/theme/app_radius.dart';
import 'package:safebox/app/theme/app_spacing.dart';

/// Поисковая строка списка записей: слева лупа, справа очистка и кнопка
/// нижней панели фильтров с бейджем активных фильтров.
///
/// Dumb-виджет: примитивы и callbacks, о сущностях и провайдерах не знает.
class VaultSearchBar extends StatefulWidget {
  const VaultSearchBar({
    super.key,
    required this.initialValue,
    required this.onChanged,
    required this.hint,
    this.onOpenFilters,
    this.activeFilterCount = 0,
    this.filterTooltip,
    this.clearTooltip,
    this.autofocus = false,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;
  final String hint;

  /// null — кнопка фильтров не показывается.
  final VoidCallback? onOpenFilters;
  final int activeFilterCount;
  final String? filterTooltip;
  final String? clearTooltip;
  final bool autofocus;

  @override
  State<VaultSearchBar> createState() => _VaultSearchBarState();
}

class _VaultSearchBarState extends State<VaultSearchBar> {
  static const _borderWidth = 1.5;
  static const _clearIconSize = 18.0;

  late final TextEditingController _controller;
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _focus.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant VaultSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Внешний сброс поиска: синхронизируем текст. При собственном вводе
    // значения равны — no-op, курсор не дёргаем.
    if (widget.initialValue == _controller.text) return;
    _controller.value = TextEditingValue(
      text: widget.initialValue,
      selection: TextSelection.collapsed(offset: widget.initialValue.length),
    );
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChanged);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.only(left: AppSpacing.sm, right: AppSpacing.xs),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: AppRadius.all_md,
        border: Border.all(
          color: _focus.hasFocus ? scheme.primary : Colors.transparent,
          width: _borderWidth,
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.xs),
          Icon(Icons.search, color: scheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              autofocus: widget.autofocus,
              textInputAction: TextInputAction.search,
              style: theme.textTheme.bodyLarge,
              onChanged: (value) {
                setState(() {});
                widget.onChanged(value);
              },
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: widget.hint,
                hintStyle: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.sm,
                ),
              ),
            ),
          ),
          if (_controller.text.isNotEmpty)
            IconButton(
              onPressed: _clear,
              tooltip: widget.clearTooltip,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close, size: _clearIconSize),
              color: scheme.onSurfaceVariant,
            ),
          if (widget.onOpenFilters != null)
            _FilterButton(
              count: widget.activeFilterCount,
              tooltip: widget.filterTooltip,
              onPressed: widget.onOpenFilters!,
            ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.count,
    required this.tooltip,
    required this.onPressed,
  });

  static const _badgeMinSize = 16.0;
  static const _badgeOffset = 2.0;
  static const _badgeAnim = Duration(milliseconds: 160);

  final int count;
  final String? tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final active = count > 0;

    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            onPressed: onPressed,
            tooltip: tooltip,
            isSelected: active,
            icon: const Icon(Icons.tune),
            color: scheme.onSurfaceVariant,
            focusColor: scheme.onPrimaryContainer,
            style: IconButton.styleFrom(
              backgroundColor: active ? scheme.primaryContainer : null,
            ),
          ),
          Positioned(
            right: _badgeOffset,
            top: _badgeOffset,
            child: IgnorePointer(
              child: AnimatedScale(
                scale: active ? 1 : 0,
                duration: _badgeAnim,
                curve: Curves.easeOutBack,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: _badgeMinSize,
                    minHeight: _badgeMinSize,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.surface, width: 1),
                  ),
                  child: Text(
                    '$count',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
