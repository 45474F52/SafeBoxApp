import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/features/otp/application/otp_list_state.dart';
import 'package:safebox/shared/widgets/vault_filter_controls.dart';
import 'package:safebox/shared/widgets/vault_filter_sheet.dart';

class OtpFilterSheet extends StatefulWidget {
  const OtpFilterSheet({
    super.key,
    required this.filters,
    required this.availableTags,
    required this.availableIssuers,
    required this.onApply,
    required this.onReset,
  });

  final OtpListFilters filters;
  final List<String> availableTags;
  final List<String> availableIssuers;
  final ValueChanged<OtpListFilters> onApply;
  final VoidCallback onReset;

  @override
  State<OtpFilterSheet> createState() => _OtpFilterSheetState();
}

class _OtpFilterSheetState extends State<OtpFilterSheet> {
  late OtpListFilters _draft = widget.filters;

  void _apply() {
    widget.onApply(_draft);
    Navigator.of(context).pop();
  }

  void _reset() {
    widget.onReset();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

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
            child: VaultFilterChoice<OtpSortBy>(
              value: _draft.sortBy,
              options: [
                for (final sort in OtpSortBy.values)
                  VaultFilterOption(
                    value: sort,
                    label: otpSortLabel(sort, l10n),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _draft = _draft.copyWith(sortBy: value)),
            ),
          ),
          if (widget.availableIssuers.isNotEmpty)
            VaultFilterSection(
              title: l10n.vaultFilterIssuer,
              child: VaultFilterChoice<String?>(
                value: _draft.selectedIssuer,
                options: [
                  VaultFilterOption(
                    value: null,
                    label: l10n.otpFilterAllIssuers,
                  ),
                  for (final issuer in widget.availableIssuers)
                    VaultFilterOption(value: issuer, label: issuer),
                ],
                onChanged: (value) => setState(
                  () => _draft = _draft.copyWith(selectedIssuer: value),
                ),
              ),
            ),
          VaultFilterSection(
            title: l10n.vaultFilterAlgorithm,
            child: VaultFilterChoice<OtpAlgorithm?>(
              value: _draft.algorithm,
              options: [
                VaultFilterOption(
                  value: null,
                  label: l10n.otpFilterAlgorithmAll,
                ),
                for (final algorithm in OtpAlgorithm.values)
                  VaultFilterOption(
                    value: algorithm,
                    label: otpAlgorithmLabel(algorithm, l10n),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _draft = _draft.copyWith(algorithm: value)),
            ),
          ),
          if (widget.availableTags.isNotEmpty)
            VaultFilterSection(
              title: l10n.vaultFilterTags,
              child: VaultFilterChoice<String?>(
                value: _draft.selectedTag,
                options: [
                  VaultFilterOption(value: null, label: l10n.otpFilterAllTags),
                  for (final tag in widget.availableTags)
                    VaultFilterOption(value: tag, label: tag),
                ],
                onChanged: (value) => setState(
                  () => _draft = _draft.copyWith(selectedTag: value),
                ),
              ),
            ),
          VaultFilterSection(
            title: l10n.vaultFilterOptions,
            child: VaultFilterToggle(
              label: l10n.otpFilterFavorites,
              icon: Icons.star_outline,
              value: _draft.favoritesOnly,
              onChanged: (value) => setState(
                () => _draft = _draft.copyWith(favoritesOnly: value),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String otpSortLabel(OtpSortBy sort, AppLocalizations s) => switch (sort) {
  OtpSortBy.issuerAsc => s.otpSortIssuer,
  OtpSortBy.accountAsc => s.otpSortAccount,
  OtpSortBy.updatedAtDesc => s.otpSortUpdated,
};

String otpAlgorithmLabel(OtpAlgorithm? algorithm, AppLocalizations s) =>
    switch (algorithm) {
      null => s.otpFilterAlgorithmAll,
      OtpAlgorithm.sha1 => s.otpAlgorithmSha1,
      OtpAlgorithm.sha256 => s.otpAlgorithmSha256,
      OtpAlgorithm.sha512 => s.otpAlgorithmSha512,
    };
