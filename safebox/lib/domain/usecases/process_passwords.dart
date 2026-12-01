import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/models/passwords_filtering.dart';
import 'package:safebox/services/passwords/passwords_sorting.dart';
import 'package:safebox/core/utils/uri_helper.dart';

/// Параметры для обработки паролей в Isolate
class PasswordsProcessParams {
  final String searchQuery;
  final PasswordsFilterMode filterMode;
  final PasswordsSortType sortType;
  final bool sortAscending;
  final Map<String, bool> filters;
  final bool showAll;
  final String othersCategory;

  const PasswordsProcessParams({
    required this.searchQuery,
    required this.filterMode,
    required this.sortType,
    required this.sortAscending,
    required this.filters,
    required this.showAll,
    required this.othersCategory,
  });
}

/// Обработка паролей (фильтрация + сортировка) для Isolate
List<PasswordItem> processPasswordsInIsolate(
  List<PasswordItem> items,
  PasswordsProcessParams params,
) {
  // 1. Фильтрация по поисковому запросу
  var filtered = items;
  if (params.searchQuery.isNotEmpty) {
    filtered = filtered
        .where(
          (item) =>
              item.url.contains(params.searchQuery) ||
              item.login.contains(params.searchQuery),
        )
        .toList();
  }

  // 2. Фильтрация по режиму
  filtered = PasswordsFilterService.filter(
    filtered,
    params.searchQuery,
    params.filterMode,
  );

  // 3. Фильтрация по доменам
  if (!params.showAll) {
    filtered = filtered.where((item) {
      final domain = UriHelper.extractDomain(item.url) ?? params.othersCategory;
      return params.filters[domain] ?? false;
    }).toList();
  }

  // 4. Сортировка
  var sorted = PasswordsSortService.sort(
    filtered,
    params.sortType,
    ascending: params.sortAscending,
  );

  // 5. Группировка по домену (если нужно)
  if (params.sortType == PasswordsSortType.groupByDomain) {
    sorted = PasswordsSortService.sort(sorted, PasswordsSortType.groupByDomain);
  }

  // 6. Сортировка закреплённых
  sorted.sort((a, b) {
    final domainA = UriHelper.extractDomain(a.url) ?? '';
    final domainB = UriHelper.extractDomain(b.url) ?? '';
    final domainComparison = domainA.compareTo(domainB);
    if (domainComparison != 0) return domainComparison;
    if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
    return 0;
  });

  return sorted;
}
