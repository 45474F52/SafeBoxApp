import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/otp/application/otp_list_state.dart';

class OtpFilterBar extends StatelessWidget {
  const OtpFilterBar({
    super.key,
    required this.filters,
    required this.availableTags,
    required this.onTagChanged,
    required this.onFavoritesToggle,
    required this.onSortChanged,
  });

  final OtpListFilters filters;
  final List<String> availableTags;
  final ValueChanged<String?> onTagChanged;
  final VoidCallback onFavoritesToggle;
  final ValueChanged<OtpSortBy> onSortChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: Text(strings.otpFilterFavorites),
            selected: filters.favoritesOnly,
            onSelected: (_) => onFavoritesToggle(),
          ),
          const SizedBox(width: 8),
          _TagMenu(
            selected: filters.selectedTag,
            tags: availableTags,
            allLabel: strings.otpFilterAllTags,
            onSelected: onTagChanged,
          ),
          const SizedBox(width: 8),
          _SortMenu(
            selected: filters.sortBy,
            onSelected: onSortChanged,
            labels: (
              issuerAsc: strings.otpSortIssuer,
              accountAsc: strings.otpSortAccount,
              updatedAtDesc: strings.otpSortUpdated,
            ),
          ),
        ],
      ),
    );
  }
}

class _TagMenu extends StatelessWidget {
  const _TagMenu({
    required this.selected,
    required this.tags,
    required this.allLabel,
    required this.onSelected,
  });

  final String? selected;
  final List<String> tags;
  final String allLabel;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String?>(
      child: FilterChip(
        label: Text(selected ?? allLabel),
        selected: selected != null,
        onSelected: (_) {},
      ),
      itemBuilder: (context) => [
        PopupMenuItem<String?>(
          value: null,
          onTap: () => onSelected(null),
          child: Text(allLabel),
        ),
        ...tags.map(
          (t) => PopupMenuItem<String?>(
            value: t,
            onTap: () => onSelected(t),
            child: Text(t),
          ),
        ),
      ],
    );
  }
}

class _SortMenu extends StatelessWidget {
  const _SortMenu({
    required this.selected,
    required this.onSelected,
    required this.labels,
  });

  final OtpSortBy selected;
  final ValueChanged<OtpSortBy> onSelected;
  final ({String issuerAsc, String accountAsc, String updatedAtDesc}) labels;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<OtpSortBy>(
      tooltip: '',
      child: FilterChip(
        label: Text(_currentLabel()),
        selected: false,
        onSelected: (_) {},
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: OtpSortBy.issuerAsc,
          onTap: () => onSelected(OtpSortBy.issuerAsc),
          child: Text(labels.issuerAsc),
        ),
        PopupMenuItem(
          value: OtpSortBy.accountAsc,
          onTap: () => onSelected(OtpSortBy.accountAsc),
          child: Text(labels.accountAsc),
        ),
        PopupMenuItem(
          value: OtpSortBy.updatedAtDesc,
          onTap: () => onSelected(OtpSortBy.updatedAtDesc),
          child: Text(labels.updatedAtDesc),
        ),
      ],
    );
  }

  String _currentLabel() {
    switch (selected) {
      case OtpSortBy.issuerAsc:
        return labels.issuerAsc;
      case OtpSortBy.accountAsc:
        return labels.accountAsc;
      case OtpSortBy.updatedAtDesc:
        return labels.updatedAtDesc;
    }
  }
}
