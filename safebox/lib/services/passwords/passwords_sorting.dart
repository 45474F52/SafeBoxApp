import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/models/passwords_filtering.dart';
import 'package:safebox/core/utils/uri_helper.dart';
import 'package:safebox/services/passwords/strength/password_security_checker.dart';

abstract final class PasswordsSortService {
  static List<PasswordItem> sort(
    Iterable<PasswordItem> items,
    PasswordsSortType sortType, {
    bool ascending = true,
  }) {
    final sorted = List<PasswordItem>.from(items);

    switch (sortType) {
      case PasswordsSortType.groupByDomain:
        return sorted..sort((a, b) {
          final domainA = UriHelper.extractDomain(a.url) ?? '';
          final domainB = UriHelper.extractDomain(b.url) ?? '';
          final domainComparison = domainA.compareTo(domainB);

          if (domainComparison != 0) {
            return domainComparison;
          }

          if (a.favorite != b.favorite) {
            return a.favorite ? -1 : 1;
          }

          return 0;
        });
      case PasswordsSortType.byName:
        sorted.sort((a, b) {
          final aVal = UriHelper.extractDomain(a.url) ?? a.url;
          final bVal = UriHelper.extractDomain(b.url) ?? b.url;
          return ascending ? aVal.compareTo(bVal) : bVal.compareTo(aVal);
        });
        return _applyPinnedFirst(sorted);
      case PasswordsSortType.lastEdited:
        sorted.sort((a, b) {
          final aTime = a.updatedAt;
          final bTime = b.updatedAt;
          final result = aTime.compareTo(bTime);
          return ascending ? result : -result;
        });
        return _applyPinnedFirst(sorted);
      case PasswordsSortType.byStrength:
        sorted.sort((a, b) {
          final aStrength = PasswordSecurityChecker.check(
            a.password.value,
          ).score;
          final bStrength = PasswordSecurityChecker.check(
            b.password.value,
          ).score;
          return ascending
              ? aStrength.compareTo(bStrength)
              : bStrength.compareTo(aStrength);
        });
        return _applyPinnedFirst(sorted);
    }
  }

  static List<PasswordItem> _applyPinnedFirst(List<PasswordItem> sorted) {
    sorted.sort((a, b) {
      if (a.favorite != b.favorite) {
        return a.favorite ? -1 : 1;
      }
      return 0;
    });
    return sorted;
  }
}

abstract final class PasswordsFilterService {
  static List<PasswordItem> filter(
    Iterable<PasswordItem> items,
    String searchQuery,
    PasswordsFilterMode filterMode,
  ) {
    var filtered = List<PasswordItem>.from(items);

    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((item) {
        return item.url.contains(searchQuery) ||
            item.login.contains(searchQuery);
      }).toList();
    }

    switch (filterMode) {
      case PasswordsFilterMode.showPinnedOnly:
        filtered = filtered.where((item) => item.favorite).toList();
        break;
      case PasswordsFilterMode.showWeakOnly:
        filtered = filtered
            .where(
              (item) => PasswordSecurityChecker.isWeak(item.password.value),
            )
            .toList();
        break;
      case PasswordsFilterMode.showDuplicates:
        filtered = _findDuplicates(filtered);
        break;
      case PasswordsFilterMode.showAll:
        break;
    }

    return filtered;
  }

  static List<PasswordItem> _findDuplicates(List<PasswordItem> filtered) {
    final seen = <String, PasswordItem>{};
    final duplicates = <PasswordItem>[];

    for (final item in filtered) {
      final key = '${item.url} ${item.login}';
      if (seen.containsKey(key)) {
        duplicates.add(item);
      } else {
        seen[key] = item;
      }
    }

    return duplicates;
  }
}
