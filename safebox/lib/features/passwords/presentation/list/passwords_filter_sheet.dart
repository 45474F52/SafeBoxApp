import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/passwords/application/passwords_list_state.dart';

class PasswordsFilterSheet extends StatefulWidget {
  const PasswordsFilterSheet({
    super.key,
    required this.filters,
    required this.onApply,
    required this.onReset,
  });

  final PasswordsListFilters filters;
  final void Function(PasswordsListFilters) onApply;
  final VoidCallback onReset;

  @override
  State<PasswordsFilterSheet> createState() => _PasswordsFilterSheetState();
}

class _PasswordsFilterSheetState extends State<PasswordsFilterSheet> {
  late DateTimeRange? _dateRange;
  late PasswordsDateField _dateField;
  late bool? _hasTotp;
  late PasswordsStrengthFilter _strength;

  @override
  void initState() {
    super.initState();
    _dateRange = widget.filters.dateRange;
    _dateField = widget.filters.dateField;
    _hasTotp = widget.filters.hasTotp;
    _strength = widget.filters.strengthFilter;
  }

  @override
  Widget build(BuildContext context) {
    // Скролл обязателен: landscape и низкие окна иначе переполняют Column.
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.passwordsFilterAdvanced,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 24),
          // Date range
          InkWell(
            onTap: () async {
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
                initialDateRange: _dateRange,
              );
              if (picked != null) {
                setState(() => _dateRange = picked);
              }
            },
            child: Row(
              children: [
                const Icon(Icons.date_range),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _dateRange == null
                        ? context.l10n.passwordsFilterDateRange
                        : '${_formatDate(_dateRange!.start)} — ${_formatDate(_dateRange!.end)}',
                  ),
                ),
                if (_dateRange != null)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => setState(() => _dateRange = null),
                  ),
              ],
            ),
          ),
          if (_dateRange != null) ...[
            const SizedBox(height: 8),
            SegmentedButton<PasswordsDateField>(
              segments: [
                ButtonSegment(
                  value: PasswordsDateField.createdAt,
                  label: Text(context.l10n.passwordsFilterCreated),
                ),
                ButtonSegment(
                  value: PasswordsDateField.updatedAt,
                  label: Text(context.l10n.passwordsFilterUpdated),
                ),
              ],
              selected: {_dateField},
              onSelectionChanged: (v) => setState(() => _dateField = v.first),
            ),
          ],
          const SizedBox(height: 24),
          // TOTP checkbox
          CheckboxListTile(
            title: Text(context.l10n.passwordsFilterHasTotp),
            value: _hasTotp ?? false,
            onChanged: (v) =>
                setState(() => _hasTotp = v == true ? true : null),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 16),
          // Strength: Wrap + ChoiceChip — 4 сегмента не влезали на ≤360dp.
          Text(
            context.l10n.passwordsFilterStrength,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final filter in PasswordsStrengthFilter.values)
                ChoiceChip(
                  label: Text(_strengthLabel(filter)),
                  selected: _strength == filter,
                  onSelected: (_) => setState(() => _strength = filter),
                ),
            ],
          ),
          const SizedBox(height: 24),
          // Wrap вместо Row: на узких экранах кнопки переносятся.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(
                onPressed: () {
                  widget.onReset();
                  Navigator.of(context).pop();
                },
                child: Text(context.l10n.passwordsResetFilters),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                onPressed: () {
                  widget.onApply(
                    widget.filters.copyWith(
                      dateRange: _dateRange,
                      dateField: _dateField,
                      hasTotp: _hasTotp,
                      strengthFilter: _strength,
                    ),
                  );
                  Navigator.of(context).pop();
                },
                child: Text(context.l10n.apply),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _strengthLabel(PasswordsStrengthFilter f) => switch (f) {
    PasswordsStrengthFilter.all => context.l10n.passwordsFilterStrengthAll,
    PasswordsStrengthFilter.weak => context.l10n.passwordsFilterStrengthWeak,
    PasswordsStrengthFilter.medium =>
      context.l10n.passwordsFilterStrengthMedium,
    PasswordsStrengthFilter.strong =>
      context.l10n.passwordsFilterStrengthStrong,
  };

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
}
