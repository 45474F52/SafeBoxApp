import 'package:flutter/material.dart';
import 'package:safebox/shared/custom_controls/settings/iterable_setting.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/models/passwords_filtering.dart';

final class PasswordSortBottomsheet extends StatelessWidget {
  final PasswordsSortType currentSort;
  final PasswordsFilterMode currentFilter;
  final bool ascending;
  final void Function(PasswordsSortType, bool) onSortChanged;
  final void Function(PasswordsFilterMode) onFilterChanged;

  const PasswordSortBottomsheet({
    super.key,
    required this.onSortChanged,
    required this.onFilterChanged,
    this.currentSort = PasswordsSortType.groupByDomain,
    this.currentFilter = PasswordsFilterMode.showAll,
    this.ascending = true,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return BottomSheet(
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...PasswordsSortType.values.map((type) {
              return ListTile(
                leading: Icon(_getIcon(type)),
                title: Text(strings.passwordsSortType(type.name)),
                trailing: Icon(_getTrailing(type)),
                onTap: () {
                  _getOnTap(type).call();
                  Navigator.pop(context);
                },
              );
            }),
            const Divider(),
            IterableSetting<PasswordsFilterMode>(
              title: strings.filters,
              onInteract: (value) {
                onFilterChanged(value!);
                Navigator.pop(context);
              },
              identifier: PasswordsFilterMode.values.first.name,
              initialValue: currentFilter,
              getItemAlias: (item) => strings.passwordsFilterMode(item.name),
              padding: const EdgeInsets.all(0.0),
              items: PasswordsFilterMode.values,
            ),
          ],
        );
      },
      onClosing: () {},
    );
  }

  IconData _getIcon(PasswordsSortType type) {
    return switch (type) {
      PasswordsSortType.groupByDomain => Icons.folder,
      PasswordsSortType.byName => Icons.sort_by_alpha,
      PasswordsSortType.lastEdited => Icons.edit,
      PasswordsSortType.byStrength => Icons.security,
    };
  }

  IconData? _getTrailing(PasswordsSortType type) {
    return switch (type) {
      PasswordsSortType.groupByDomain =>
        currentSort == type ? Icons.check : null,
      PasswordsSortType.byName ||
      PasswordsSortType.lastEdited ||
      PasswordsSortType.byStrength =>
        currentSort == type
            ? (ascending ? Icons.arrow_upward : Icons.arrow_downward)
            : null,
    };
  }

  VoidCallback _getOnTap(PasswordsSortType type) {
    return switch (type) {
      PasswordsSortType.groupByDomain => () => onSortChanged(type, true),
      PasswordsSortType.byName => () {
        if (currentSort == type) {
          onSortChanged(type, !ascending);
        } else {
          onSortChanged(type, true);
        }
      },
      PasswordsSortType.lastEdited => () {
        if (currentSort == type) {
          onSortChanged(type, !ascending);
        } else {
          onSortChanged(type, false);
        }
      },
      PasswordsSortType.byStrength => () {
        if (currentSort == type) {
          onSortChanged(type, !ascending);
        } else {
          onSortChanged(type, true);
        }
      },
    };
  }
}
