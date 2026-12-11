import 'package:material_ui/material_ui.dart' hide FilterChip;
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/identities/application/identities_list_state.dart';
import 'package:safebox/shared/widgets/filter_chip.dart';

class IdentitiesActiveChips extends StatelessWidget {
  const IdentitiesActiveChips({
    super.key,
    required this.filters,
    required this.onClearEmail,
    required this.onClearPhone,
  });

  final IdentitiesListFilters filters;
  final VoidCallback onClearEmail;
  final VoidCallback onClearPhone;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final chips = <Widget>[];
    if (filters.hasEmail == true) {
      chips.add(
        FilterChip(label: s.identitiesFilterHasEmail, onDeleted: onClearEmail),
      );
    }

    if (filters.hasPhone == true) {
      chips.add(
        FilterChip(label: s.identitiesFilterHasPhone, onDeleted: onClearPhone),
      );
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
