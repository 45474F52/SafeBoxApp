import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/features/otp/application/otp_list_state.dart';
import 'package:safebox/shared/widgets/app_menu_chip.dart';

class OtpFilterBar extends StatelessWidget {
  const OtpFilterBar({
    super.key,
    required this.filters,
    required this.availableTags,
    required this.availableIssuers,
    required this.onTagChanged,
    required this.onFavoritesToggle,
    required this.onSortChanged,
    required this.onIssuerChanged,
    required this.onAlgorithmChanged,
  });

  final OtpListFilters filters;
  final List<String> availableTags;
  final List<String> availableIssuers;
  final ValueChanged<String?> onTagChanged;
  final VoidCallback onFavoritesToggle;
  final ValueChanged<OtpSortBy> onSortChanged;
  final ValueChanged<String?> onIssuerChanged;
  final ValueChanged<OtpAlgorithm?> onAlgorithmChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: Text(context.l10n.otpFilterFavorites),
            selected: filters.favoritesOnly,
            onSelected: (_) => onFavoritesToggle(),
          ),
          const SizedBox(width: 8),
          AppMenuChip<String>(
            selected: filters.selectedIssuer,
            currentLabel:
                filters.selectedIssuer ?? context.l10n.otpFilterAllIssuers,
            onSelected: onIssuerChanged,
            options: [
              AppMenuChipOption(
                value: null,
                label: context.l10n.otpFilterAllIssuers,
              ),
              for (final i in availableIssuers)
                AppMenuChipOption(value: i, label: i),
            ],
          ),
          const SizedBox(width: 8),
          AppMenuChip<OtpAlgorithm>(
            selected: filters.algorithm,
            currentLabel: _algorithmLabel(context, filters.algorithm),
            onSelected: onAlgorithmChanged,
            options: [
              AppMenuChipOption(
                value: null,
                label: context.l10n.otpFilterAlgorithmAll,
              ),
              AppMenuChipOption(
                value: OtpAlgorithm.sha1,
                label: context.l10n.otpAlgorithmSha1,
              ),
              AppMenuChipOption(
                value: OtpAlgorithm.sha256,
                label: context.l10n.otpAlgorithmSha256,
              ),
              AppMenuChipOption(
                value: OtpAlgorithm.sha512,
                label: context.l10n.otpAlgorithmSha512,
              ),
            ],
          ),
          const SizedBox(width: 8),
          AppMenuChip<String>(
            selected: filters.selectedTag,
            currentLabel: filters.selectedTag ?? context.l10n.otpFilterAllTags,
            onSelected: onTagChanged,
            options: [
              AppMenuChipOption(
                value: null,
                label: context.l10n.otpFilterAllTags,
              ),
              for (final t in availableTags)
                AppMenuChipOption(value: t, label: t),
            ],
          ),
          const SizedBox(width: 8),
          AppMenuChip<OtpSortBy>(
            selected: null,
            highlightWhenSelected: false,
            currentLabel: _sortLabel(context, filters.sortBy),
            onSelected: (v) {
              if (v != null) onSortChanged(v);
            },
            options: [
              AppMenuChipOption(
                value: OtpSortBy.issuerAsc,
                label: context.l10n.otpSortIssuer,
              ),
              AppMenuChipOption(
                value: OtpSortBy.accountAsc,
                label: context.l10n.otpSortAccount,
              ),
              AppMenuChipOption(
                value: OtpSortBy.updatedAtDesc,
                label: context.l10n.otpSortUpdated,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _algorithmLabel(BuildContext context, OtpAlgorithm? a) => switch (a) {
    null => context.l10n.otpFilterAlgorithmAll,
    OtpAlgorithm.sha1 => context.l10n.otpAlgorithmSha1,
    OtpAlgorithm.sha256 => context.l10n.otpAlgorithmSha256,
    OtpAlgorithm.sha512 => context.l10n.otpAlgorithmSha512,
  };

  String _sortLabel(BuildContext context, OtpSortBy sort) => switch (sort) {
    OtpSortBy.issuerAsc => context.l10n.otpSortIssuer,
    OtpSortBy.accountAsc => context.l10n.otpSortAccount,
    OtpSortBy.updatedAtDesc => context.l10n.otpSortUpdated,
  };
}
