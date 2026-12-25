import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/cards/application/cards_list_state.dart';
import 'package:safebox/shared/widgets/vault_filter_controls.dart';
import 'package:safebox/shared/widgets/vault_filter_sheet.dart';

/// Нижняя панель фильтров карт. Черновик локальный, применяется одной кнопкой.
class CardsFilterSheet extends StatefulWidget {
  const CardsFilterSheet({
    super.key,
    required this.filters,
    required this.availableTags,
    required this.availableBanks,
    required this.onApply,
    required this.onReset,
  });

  final CardsListFilters filters;
  final List<String> availableTags;
  final List<String> availableBanks;
  final ValueChanged<CardsListFilters> onApply;
  final VoidCallback onReset;

  @override
  State<CardsFilterSheet> createState() => _CardsFilterSheetState();
}

class _CardsFilterSheetState extends State<CardsFilterSheet> {
  late CardsListFilters _draft = widget.filters;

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
            child: VaultFilterChoice<CardsSortBy>(
              value: _draft.sortBy,
              options: [
                for (final sort in CardsSortBy.values)
                  VaultFilterOption(
                    value: sort,
                    label: cardsSortLabel(sort, l10n),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _draft = _draft.copyWith(sortBy: value)),
            ),
          ),
          if (widget.availableBanks.isNotEmpty)
            VaultFilterSection(
              title: l10n.vaultFilterBank,
              child: VaultFilterChoice<String?>(
                value: _draft.selectedBank,
                options: [
                  VaultFilterOption(
                    value: null,
                    label: l10n.cardsFilterAllBanks,
                  ),
                  for (final bank in widget.availableBanks)
                    VaultFilterOption(value: bank, label: bank),
                ],
                onChanged: (value) => setState(
                  () => _draft = _draft.copyWith(selectedBank: value),
                ),
              ),
            ),
          if (widget.availableTags.isNotEmpty)
            VaultFilterSection(
              title: l10n.vaultFilterTags,
              child: VaultFilterChoice<String?>(
                value: _draft.selectedTag,
                options: [
                  VaultFilterOption(
                    value: null,
                    label: l10n.cardsFilterAllTags,
                  ),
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
            child: Column(
              children: [
                VaultFilterToggle(
                  label: l10n.cardsFilterFavorites,
                  icon: Icons.star_outline,
                  value: _draft.favoritesOnly,
                  onChanged: (value) => setState(
                    () => _draft = _draft.copyWith(favoritesOnly: value),
                  ),
                ),
                VaultFilterToggle(
                  label: l10n.cardsFilterExpiring,
                  icon: Icons.event_busy_outlined,
                  value: _draft.expiringOnly,
                  onChanged: (value) => setState(
                    () => _draft = _draft.copyWith(expiringOnly: value),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String cardsSortLabel(CardsSortBy sort, AppLocalizations s) => switch (sort) {
  CardsSortBy.nameAsc => s.cardsSortName,
  CardsSortBy.updatedAtDesc => s.cardsSortUpdated,
};
