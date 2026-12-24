import 'package:material_ui/material_ui.dart' hide FilterChip;
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/features/otp/application/otp_list_state.dart';
import 'package:safebox/shared/widgets/app_filter_chip.dart';

class OtpActiveChips extends StatelessWidget {
  const OtpActiveChips({
    super.key,
    required this.filters,
    required this.onClearIssuer,
    required this.onClearAlgorithm,
  });

  final OtpListFilters filters;
  final VoidCallback onClearIssuer;
  final VoidCallback onClearAlgorithm;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];
    if (filters.selectedIssuer != null) {
      chips.add(
        AppFilterChip(label: filters.selectedIssuer!, onDeleted: onClearIssuer),
      );
    }
    if (filters.algorithm != null) {
      final label = switch (filters.algorithm!) {
        OtpAlgorithm.sha1 => 'SHA-1',
        OtpAlgorithm.sha256 => 'SHA-256',
        OtpAlgorithm.sha512 => 'SHA-512',
      };
      chips.add(AppFilterChip(label: label, onDeleted: onClearAlgorithm));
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
