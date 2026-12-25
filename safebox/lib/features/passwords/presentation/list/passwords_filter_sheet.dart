import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/theme/app_spacing.dart';
import 'package:safebox/features/passwords/application/passwords_list_state.dart';
import 'package:safebox/shared/widgets/vault_filter_controls.dart';
import 'package:safebox/shared/widgets/vault_filter_sheet.dart';

/// Нижняя панель фильтров списка паролей: сортировка, теги, избранное,
/// надёжность, TOTP, период. Черновик локальный — применяется одной кнопкой.
class PasswordsFilterSheet extends StatefulWidget {
  const PasswordsFilterSheet({
    super.key,
    required this.filters,
    required this.availableTags,
    required this.onApply,
    required this.onReset,
  });

  final PasswordsListFilters filters;
  final List<String> availableTags;
  final ValueChanged<PasswordsListFilters> onApply;
  final VoidCallback onReset;

  @override
  State<PasswordsFilterSheet> createState() => _PasswordsFilterSheetState();
}

class _PasswordsFilterSheetState extends State<PasswordsFilterSheet> {
  static const _firstYear = 1970;

  late PasswordsListFilters _draft = widget.filters;

  void _apply() {
    widget.onApply(_draft);
    Navigator.of(context).pop();
  }

  void _reset() {
    widget.onReset();
    Navigator.of(context).pop();
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _draft.dateRange,
      firstDate: DateTime(_firstYear),
      // Конец сохранённого периода — 23:59:59 выбранного дня.
      lastDate: DateTime(
        now.year,
        now.month,
        now.day,
      ).add(const Duration(days: 1)),
      helpText: context.l10n.vaultFilterDateRangeTitle,
      saveText: context.l10n.vaultFilterDateRangeSave,
      cancelText: context.l10n.cancel,
      fieldStartHintText: context.l10n.vaultFilterDateFrom,
      fieldEndHintText: context.l10n.vaultFilterDateTo,
    );
    if (!mounted || picked == null) return;
    setState(() => _draft = _draft.copyWith(dateRange: picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final range = _draft.dateRange;

    return VaultFilterSheet(
      title: l10n.vaultFiltersTitle,
      applyLabel: l10n.vaultFiltersApply,
      resetLabel: l10n.vaultFiltersReset,
      onApply: _apply,
      onReset: _reset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VaultFilterSection(
            title: l10n.vaultFilterSort,
            child: VaultFilterChoice<PasswordsSortBy>(
              value: _draft.sortBy,
              options: [
                for (final sort in PasswordsSortBy.values)
                  VaultFilterOption(
                    value: sort,
                    label: passwordsSortLabel(sort, l10n),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _draft = _draft.copyWith(sortBy: value)),
            ),
          ),
          VaultFilterSection(
            title: l10n.vaultFilterStrength,
            child: VaultFilterChoice<PasswordsStrengthFilter>(
              value: _draft.strengthFilter,
              options: [
                for (final filter in PasswordsStrengthFilter.values)
                  VaultFilterOption(
                    value: filter,
                    label: passwordsStrengthLabel(filter, l10n),
                  ),
              ],
              onChanged: (value) => setState(
                () => _draft = _draft.copyWith(strengthFilter: value),
              ),
            ),
          ),
          VaultFilterSection(
            title: l10n.vaultFilterTotp,
            child: VaultFilterChoice<bool?>(
              value: _draft.hasTotp,
              options: [
                for (final value in const <bool?>[null, true, false])
                  VaultFilterOption(
                    value: value,
                    label: passwordsTotpLabel(value, l10n),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _draft = _draft.copyWith(hasTotp: value)),
            ),
          ),
          if (widget.availableTags.isNotEmpty)
            VaultFilterSection(
              title: l10n.vaultFilterTags,
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final tag in widget.availableTags)
                    FilterChip(
                      label: Text(tag),
                      selected: _draft.selectedTag == tag,
                      onSelected: (selected) => setState(
                        () => _draft = _draft.copyWith(
                          selectedTag: selected ? tag : null,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          VaultFilterSection(
            title: l10n.vaultFilterDate,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VaultFilterChoice<PasswordsDateField>(
                  value: _draft.dateField,
                  options: [
                    for (final field in PasswordsDateField.values)
                      VaultFilterOption(
                        value: field,
                        label: passwordsDateFieldLabel(field, l10n),
                      ),
                  ],
                  onChanged: (value) => setState(
                    () => _draft = _draft.copyWith(dateField: value),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        range == null
                            ? l10n.vaultFilterDateAny
                            : passwordsFilterDateLabel(range),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    if (range != null)
                      IconButton(
                        tooltip: l10n.vaultFilterDateClear,
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(
                          () => _draft = _draft.copyWith(dateRange: null),
                        ),
                      ),
                    TextButton(
                      onPressed: _pickRange,
                      child: Text(l10n.vaultFilterDatePick),
                    ),
                  ],
                ),
              ],
            ),
          ),
          VaultFilterToggle(
            label: l10n.vaultFilterFavorites,
            icon: Icons.star_outline,
            value: _draft.favoritesOnly,
            onChanged: (value) =>
                setState(() => _draft = _draft.copyWith(favoritesOnly: value)),
          ),
        ],
      ),
    );
  }
}

String passwordsSortLabel(PasswordsSortBy sort, AppLocalizations s) =>
    switch (sort) {
      PasswordsSortBy.nameAsc => s.vaultFilterSortName,
      PasswordsSortBy.updatedAtDesc => s.vaultFilterSortUpdated,
      PasswordsSortBy.strengthDesc => s.vaultFilterSortStrength,
    };

String passwordsStrengthLabel(
  PasswordsStrengthFilter filter,
  AppLocalizations s,
) => switch (filter) {
  PasswordsStrengthFilter.all => s.vaultFilterStrengthAll,
  PasswordsStrengthFilter.weak => s.vaultFilterStrengthWeak,
  PasswordsStrengthFilter.medium => s.vaultFilterStrengthMedium,
  PasswordsStrengthFilter.strong => s.vaultFilterStrengthStrong,
};

String passwordsDateFieldLabel(PasswordsDateField field, AppLocalizations s) =>
    switch (field) {
      PasswordsDateField.createdAt => s.vaultFilterDateCreated,
      PasswordsDateField.updatedAt => s.vaultFilterDateUpdated,
    };

String passwordsTotpLabel(bool? value, AppLocalizations s) => switch (value) {
  null => s.vaultFilterTotpAny,
  true => s.vaultFilterTotpWith,
  false => s.vaultFilterTotpWithout,
};

String passwordsFilterDateLabel(DateTimeRange range) {
  String two(int value) => value.toString().padLeft(2, '0');
  String date(DateTime d) => '${two(d.day)}.${two(d.month)}.${d.year}';
  return '${date(range.start)} — ${date(range.end)}';
}
