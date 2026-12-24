import 'package:material_ui/material_ui.dart' hide FilterChip;
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/passwords/application/passwords_list_state.dart';
import 'package:safebox/shared/utils/date_format.dart';
import 'package:safebox/shared/widgets/app_filter_chip.dart';

class PasswordsActiveChips extends StatelessWidget {
  const PasswordsActiveChips({
    super.key,
    required this.filters,
    required this.onClearDateRange,
    required this.onClearHasTotp,
    required this.onClearStrength,
  });
  final PasswordsListFilters filters;
  final VoidCallback onClearDateRange;
  final VoidCallback onClearHasTotp;
  final VoidCallback onClearStrength;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];
    if (filters.dateRange != null) {
      final r = filters.dateRange!;
      final label =
          '${shortDate(context, r.start)} — ${shortDate(context, r.end)} '
          '(${filters.dateField == PasswordsDateField.createdAt ? context.l10n.passwordsFilterCreated : context.l10n.passwordsFilterUpdated})';
      chips.add(AppFilterChip(label: label, onDeleted: onClearDateRange));
    }
    if (filters.hasTotp == true) {
      chips.add(
        AppFilterChip(
          label: context.l10n.passwordsFilterHasTotp,
          onDeleted: onClearHasTotp,
        ),
      );
    }
    if (filters.strengthFilter != PasswordsStrengthFilter.all) {
      final label = switch (filters.strengthFilter) {
        PasswordsStrengthFilter.weak =>
          context.l10n.passwordsFilterStrengthWeak,
        PasswordsStrengthFilter.medium =>
          context.l10n.passwordsFilterStrengthMedium,
        PasswordsStrengthFilter.strong =>
          context.l10n.passwordsFilterStrengthStrong,
        PasswordsStrengthFilter.all => '',
      };
      chips.add(AppFilterChip(label: label, onDeleted: onClearStrength));
    }
    if (chips.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: chips),
      ),
    );
  }
}
