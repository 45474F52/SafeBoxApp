import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/theme/app_spacing.dart';
import 'package:safebox/shared/layout/breakpoints.dart';
import 'package:safebox/shared/widgets/vault_search_bar.dart';

/// Шапка списка записей: поиск + фильтры.
///
/// Узкая ширина: фильтры только в нижней панели (кнопка в строке поиска),
/// под ней одна строка-сводка применённого. Широкая: инлайн-панель и чипы,
/// которые передаёт фича через [wideChildren].
class VaultListHeader extends StatelessWidget {
  const VaultListHeader({
    super.key,
    required this.query,
    required this.onQueryChanged,
    required this.searchHint,
    required this.clearTooltip,
    required this.filterTooltip,
    required this.resetLabel,
    required this.activeFilterCount,
    required this.activeSummary,
    required this.onOpenFilters,
    required this.onResetFilters,
    required this.wideChildren,
  });

  final String query;
  final ValueChanged<String> onQueryChanged;
  final String searchHint;
  final String clearTooltip;
  final String filterTooltip;
  final String resetLabel;
  final int activeFilterCount;
  final String activeSummary;
  final VoidCallback onOpenFilters;
  final VoidCallback onResetFilters;
  final List<Widget> wideChildren;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < Breakpoints.rail;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              child: VaultSearchBar(
                initialValue: query,
                onChanged: onQueryChanged,
                hint: searchHint,
                clearTooltip: clearTooltip,
                filterTooltip: filterTooltip,
                activeFilterCount: activeFilterCount,
                onOpenFilters: onOpenFilters,
              ),
            ),
            if (compact)
              _ActiveFiltersLine(
                count: activeFilterCount,
                summary: activeSummary,
                resetLabel: resetLabel,
                onReset: onResetFilters,
              )
            else
              ...wideChildren,
          ],
        );
      },
    );
  }
}

class _ActiveFiltersLine extends StatelessWidget {
  const _ActiveFiltersLine({
    required this.count,
    required this.summary,
    required this.resetLabel,
    required this.onReset,
  });

  static const _iconSize = 16.0;

  final int count;
  final String summary;
  final String resetLabel;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.sm,
        0,
      ),
      child: Row(
        children: [
          Icon(
            Icons.filter_alt_outlined,
            size: _iconSize,
            color: scheme.primary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              summary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(onPressed: onReset, child: Text(resetLabel)),
        ],
      ),
    );
  }
}
